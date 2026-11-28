provide-module config-tree-sitter %{
  evaluate-commands %sh{ kak-tree-sitter -dks --init "$kak_session" -vv }

  map global user t ':enter-user-mode tree-sitter<ret>' -docstring 'tree-sitter'

  # faces / colorschemes
  colorscheme catppuccin_macchiato

  ## inlay hints (type annotations, etc.)
  set-face global PrimaryCursor "black,%opt{mauve}"
  set-face global PrimarySelection default,bright-black
  set-face global PrimaryCursorEol "black,%opt{mauve}"

  set-face global SecondaryCursor black,white
  set-face global SecondarySelection default,black
  set-face global SecondaryCursorEol black,white

  set-face global MenuForeground "black,%opt{mauve}"
  set-face global MenuInfo "%opt{mauve},black"
  set-face global Information "%opt{mauve},default"
  set-face global StatusLine "%opt{white},%opt{black1}"
  set-face global StatusLineMode "%opt{red}+i"
  set-face global StatusLineInfo "%opt{mauve}"
  set-face global StatusLineValue "%opt{orange}"
  set-face global StatusCursor "black,%opt{mauve}"
  set-face global Prompt "%opt{mauve}"

  define-command -override tree-sitter-user-after-highlighter %{
    add-highlighter -override buffer/show-matching show-matching -previous
  }
}
