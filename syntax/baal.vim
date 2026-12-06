" Vim syntax file
" Language:    Baal
" Last Change: 2026-12-06
"
" Hand-written, regex-only highlighting for Baal (.baal). It follows the token
" rules in baalc/Lexer/Lexer.baal: true keywords, operators, comments, strings,
" byte/name literals, numbers and @attributes.
"
" Contextual words (abstract, as, at, by, each, is, where, with, without) are
" highlighted wherever they appear. Baal reserves them only in specific
" positions, so a variable that happens to use one of those names is also
" coloured. This is a stopgap until an official parser/tree-sitter grammar.

if exists("b:current_syntax")
  finish
endif

syn case match

" ----------------------------------------------------------------- strings
" A plain string may not cross a line. f"..." is interpolated; its {holes} stay
" inside the string colour. b'x' is a byte and 'Name' is an interned name.
syn region baalString  start=+"+  skip=+\\\\\|\\"+  end=+"+  contains=baalEscape,@Spell
syn region baalFString start=+f"+  skip=+\\\\\|\\"+ end=+"+  contains=baalEscape,@Spell
syn region baalByte    start=+b'+ skip=+\\\\\|\\'+ end=+'+  contains=baalEscape
syn region baalName    start=+'+  skip=+\\\\\|\\'+ end=+'+  contains=baalEscape
syn match  baalEscape  '\\.' contained

" -------------------------------------------------------------- attributes
" @order(20), @inline(Always), @cfg, @Test, @Allocs, ...
syn match baalAttribute '@\h\w*'

" ----------------------------------------------------------------- numbers
" Decimal, 0x/0X hex, 0b/0B binary, underscore separators, decimal floats.
" A following letter makes the int pattern fail, matching the lexer's rule.
syn match baalNumber '\<[0-9][0-9_]*\>'
syn match baalNumber '\<0[xX][0-9a-fA-F_]\+\>'
syn match baalNumber '\<0[bB][01_]\+\>'
syn match baalFloat  '\<[0-9][0-9_]*\.[0-9][0-9_]*\([eE][+-]\?[0-9]\+\)\?\>'

" ------------------------------------------------------- types and keywords
" BEGIN GENERATED keywords (tools/sync.lua; do not edit by hand)
syn keyword baalType Error Self bool byte f32 f64 i128 i16 i32 i64 i8 int long name str u128 u16 u32 u64 u8
syn keyword baalBoolean true false
syn keyword baalNone none
" `fn` is not a keyword here: it is baalFunctionDecl (a match), so nextgroup can
" colour the declared name. A keyword would win over the match and break the chain.
syn keyword baalKeyword async await break component const continue else entity enum fail for from guard if import in let match ptr raw return static struct system trait try var while yield
" END GENERATED keywords
syn keyword baalContextual abstract as at by each is where with without

" --------------------------------------------------------------- functions
" A call is a word before "("; a declaration is `fn`, an optional <type>, then
" the name. nextgroup colours the name without swallowing `fn` or the type.
syn match baalFunctionCall    '\<\h\w*\ze\s*('
syn match baalFunctionDecl    '\<fn\>' nextgroup=baalFunctionGeneric,baalFunctionName skipwhite
syn match baalFunctionGeneric '<\%([^<>]\|<[^<>]*>\)*>' contained nextgroup=baalFunctionName skipwhite
syn match baalFunctionName    '\h\w*' contained

" ---------------------------------------------------------------- operators
syn match baalOperator '\.\.<\|\.\.\.\|\.\.'
syn match baalOperator '[+\-*/%=<>!&|^~?]'
syn match baalDelimiter '[][(){},;:]'

" ---------------------------------------------------------------- comments
" Defined last so // and /* win over the / operator. contains=@Spell keeps all
" other syntax (including strings) out of comments.
syn match  baalLineComment  '//.*$' contains=@Spell
syn region baalBlockComment start='/\*' end='\*/' contains=@Spell

" --------------------------------------------------------------------- sync
syn sync fromstart

" -------------------------------------------------------------- highlights
hi def link baalLineComment  Comment
hi def link baalBlockComment Comment
hi def link baalString       String
hi def link baalFString      String
hi def link baalByte         Number
hi def link baalName         Constant
hi def link baalEscape       SpecialChar
hi def link baalAttribute    PreProc
hi def link baalNumber       Number
hi def link baalFloat        Float
hi def link baalType         Type
hi def link baalBoolean      Boolean
hi def link baalNone         Constant
hi def link baalKeyword        Keyword
hi def link baalContextual     Keyword
hi def link baalFunctionDecl   Keyword
hi def link baalFunctionGeneric Type
hi def link baalFunctionName   Function
hi def link baalFunctionCall   Function
hi def link baalOperator     Operator
hi def link baalDelimiter    Delimiter

let b:current_syntax = "baal"
