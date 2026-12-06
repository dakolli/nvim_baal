BAAL_ROOT ?= ../baal

.PHONY: test sync check

test:
	nvim --headless -u NONE --cmd 'set rtp^=.' -c 'filetype plugin indent on' -c 'syntax on' -c 'edit test/sample.baal' -c 'luafile test/check.lua'

sync:
	nvim --headless -u NONE -l tools/sync.lua $(BAAL_ROOT)

check:
	nvim --headless -u NONE -l tools/sync.lua --check $(BAAL_ROOT)
