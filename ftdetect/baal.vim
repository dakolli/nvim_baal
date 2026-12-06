" Detect Baal source files. build.baal is covered by *.baal too.
augroup baal_ftdetect
  autocmd!
  autocmd BufRead,BufNewFile *.baal setfiletype baal
augroup END
