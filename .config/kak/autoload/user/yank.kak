provide-module config-yank %{
  map global user p ':extra-paste-system<ret>' -docstring 'paste selections from system clipboard'
  map global user y ':extra-yank-system<ret>'  -docstring 'yank to system clipboard'
  map global user Y ':extra-yank-cursor<ret>'  -docstring 'yank cursor (path,line,col)'
  map global user d ':extra-yank-system<ret>"_d' -docstring 'delete+yank system clipboard'

  define-command extra-yank-buffile -docstring 'yank the path of the current buffer' %{
    set-register p %val{buffile}
  }

  define-command extra-yank-cursor -docstring 'yank the path, line and column at the cursor' %{
    set-register '"' "%val{buffile} %val{cursor_line} %val{cursor_display_column}"
  }

  declare-option str extra_yank_system_clipboard_cmd %sh{
	echo 'wl-copy --trim-newline'
  }

  declare-option str extra_paste_system_clipboard_cmd %sh{
	echo 'wl-paste'
  }

  define-command extra-yank-system -docstring 'yank into the system clipboard' %{
    execute-keys -draft "<a-|>%opt{extra_yank_system_clipboard_cmd}<ret>"
  }

  define-command extra-paste-system -docstring 'paste from the system clipboard' %{
    execute-keys -draft "<a-!>%opt{extra_paste_system_clipboard_cmd}<ret>"
  }
}
