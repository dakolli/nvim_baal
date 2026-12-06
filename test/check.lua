-- Headless check for the Baal syntax file.
-- Run from the plugin root:
--   nvim --headless -u NONE --cmd 'set rtp^=.' \
--     -c 'filetype plugin indent on' -c 'syntax on' \
--     -c 'edit test/sample.baal' -c 'luafile test/check.lua'
--
-- It asserts the filetype, the syntax name, and a synID group for one token of
-- each kind, plus that keywords do not leak into comments or strings.

local function find(text)
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  for i, line in ipairs(lines) do
    local c = line:find(text, 1, true)
    if c then return i, c end
  end
end

local function group(text, offset)
  local l, c = find(text)
  if not l then return "<not found: " .. text .. ">" end
  return vim.fn.synIDattr(vim.fn.synID(l, c + (offset or 0), 1), "name")
end

local checks = {
  { "line comment", "// A sample", "baalLineComment" },
  { "block comment", "/* block", "baalBlockComment" },
  { "string", "std/Io", "baalString" },
  { "f-string", 'f"{I}', "baalFString" },
  { "byte", "b'a'", "baalByte" },
  { "name", "'Idle'", "baalName" },
  { "integer", "1_000_000", "baalNumber" },
  { "float", "1.5e3", "baalFloat" },
  { "attribute", "@order", "baalAttribute" },
  { "type", "i64 X", "baalType" },
  { "keyword", "component Pos", "baalKeyword" },
  { "contextual", "each var", "baalContextual" },
  { "declaration", "Main(List", "baalFunctionName" },
  { "fn keyword", "fn<List<str>>", "baalFunctionDecl" },
  { "generic name", "Names()", "baalFunctionName" },
  { "call", "Print(", "baalFunctionCall" },
  { "operator", "+= 1", "baalOperator" },
  { "boolean", "true", "baalBoolean" },
  { "none", "none", "baalNone" },
  { "comment leak", "CMT fn", "baalLineComment", 4 },
  { "string leak", "STR fn", "baalString", 4 },
}

local failures = 0

local function expect(label, got, want)
  if got ~= want then
    print(("FAIL %-14s got=%s want=%s"):format(label, got, want))
    failures = failures + 1
  else
    print(("ok   %-14s %s"):format(label, got))
  end
end

expect("filetype", vim.bo.filetype, "baal")
expect("current_syntax", vim.b.current_syntax, "baal")

for _, c in ipairs(checks) do
  expect(c[1], group(c[2], c[4]), c[3])
end

if failures > 0 then
  print(("%d failure(s)"):format(failures))
  vim.cmd("cquit 1")
else
  print("ALL OK")
  vim.cmd("qall!")
end
