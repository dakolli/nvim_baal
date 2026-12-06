-- Regenerate the keyword and builtin-type tables in syntax/baal.vim from the
-- Baal source. Only the region between the BEGIN/END GENERATED markers is
-- touched; comments, strings, numbers and operators stay hand-written.
--
-- Usage (from the plugin root):
--   nvim --headless -u NONE -l tools/sync.lua /path/to/baal
--   nvim --headless -u NONE -l tools/sync.lua --check /path/to/baal
--
-- `--check` exits 1 when syntax/baal.vim is stale, so CI can fail instead of
-- rewriting. The scheduled sync workflow runs the non-check form and opens a PR.

local argv = _G.arg or {}
local check = false
local baal_root = nil
for _, a in ipairs(argv) do
  if a == "--check" then
    check = true
  elseif a:sub(1, 2) ~= "--" then
    baal_root = baal_root or a
  end
end
baal_root = baal_root or os.getenv("BAAL_ROOT")

if not baal_root then
  io.stderr:write("usage: nvim -l tools/sync.lua [--check] /path/to/baal\n")
  os.exit(2)
end

local script = debug.getinfo(1, "S").source:gsub("^@", "")
local plugin_root = script:match("^(.*)/tools/sync%.lua$") or "."
local syntax_path = plugin_root .. "/syntax/baal.vim"

local function read(path)
  local f, err = io.open(path, "rb")
  if not f then
    error(("cannot read %s: %s"):format(path, err))
  end
  local s = f:read("*a")
  f:close()
  return s
end

local function between(src, start_marker, end_marker)
  local s = src:find(start_marker, 1, true)
  if not s then
    error(("start marker not found: %s"):format(start_marker))
  end
  local e = src:find(end_marker, s + #start_marker, true)
  if not e then
    error(("end marker not found: %s"):format(end_marker))
  end
  return src:sub(s, e + #end_marker - 1)
end

local function uniq_sorted(xs)
  local seen, out = {}, {}
  for _, x in ipairs(xs) do
    if x:match("^[%a_][%w_]*$") and not seen[x] then
      seen[x] = true
      out[#out + 1] = x
    end
  end
  table.sort(out)
  return out
end

local function without(xs, drop)
  local out = {}
  for _, x in ipairs(xs) do
    if not drop[x] then
      out[#out + 1] = x
    end
  end
  return out
end

local lexer = read(baal_root .. "/baalc/Lexer/Lexer.baal")
local types = read(baal_root .. "/baalc/Check/Types.baal")

local kw_block = between(lexer, "var List<KwText> Keywords = [", "];")
local keywords = {}
for word in kw_block:gmatch('Text%s*=%s*"([%a_][%w_]*)"') do
  keywords[#keywords + 1] = word
end

-- These are emitted as their own groups, or handled as a match so `nextgroup`
-- can colour the declared function name.
local special = { ["true"] = true, ["false"] = true, ["none"] = true, ["fn"] = true }
keywords = uniq_sorted(without(keywords, special))

local type_block = between(types, "fn<i64?> BuiltinType(str Name) {", "\n}")
local type_names = {}
for name in type_block:gmatch('"([%a_][%w_]*)"') do
  type_names[#type_names + 1] = name
end
type_names = uniq_sorted(without(type_names, { entity = true }))
type_names[#type_names + 1] = "Self"
type_names = uniq_sorted(type_names)

local generated = table.concat({
  '" BEGIN GENERATED keywords (tools/sync.lua; do not edit by hand)',
  "syn keyword baalType " .. table.concat(type_names, " "),
  "syn keyword baalBoolean true false",
  "syn keyword baalNone none",
  '" `fn` is not a keyword here: it is baalFunctionDecl (a match), so nextgroup can',
  '" colour the declared name. A keyword would win over the match and break the chain.',
  "syn keyword baalKeyword " .. table.concat(keywords, " "),
  '" END GENERATED keywords',
}, "\n")

local source = read(syntax_path)
local old_block = between(source, '" BEGIN GENERATED keywords', '" END GENERATED keywords')
local at = source:find(old_block, 1, true)
local updated = source:sub(1, at - 1) .. generated .. source:sub(at + #old_block)

if updated == source then
  print(("syntax/baal.vim is up to date (%d keywords, %d types)"):format(#keywords, #type_names))
  os.exit(0)
end

if check then
  print("syntax/baal.vim is stale; run `make sync BAAL_ROOT=...`")
  os.exit(1)
end

local f, err = io.open(syntax_path, "wb")
if not f then
  error(("cannot write %s: %s"):format(syntax_path, err))
end
f:write(updated)
f:close()
print(("updated syntax/baal.vim (%d keywords, %d types)"):format(#keywords, #type_names))
