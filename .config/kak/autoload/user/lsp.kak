provide-module config-lsp %{
  eval %sh{ kak-lsp --kakoune -s $kak_session }

  declare-user-mode user-lsp
  map global user l ':enter-user-mode user-lsp<ret>'      -docstring 'lsp mode'
  map global user-lsp a ':lsp-code-actions<ret>'          -docstring 'code action'
  map global user-lsp c ':lsp-code-lens<ret>'             -docstring 'execute code lens'
  map global user-lsp d ':lsp-diagnostics<ret>'           -docstring 'list diagnostics'
  map global user-lsp h ':lsp-highlight-references<ret>'  -docstring 'highlight references'
  map global user-lsp I ':lsp-implementation<ret>'        -docstring 'list implementations'
  map global user-lsp i ':lsp-incoming-calls<ret>'        -docstring 'incoming calls'
  map global user-lsp K ':lsp-hover-buffer<ret>'          -docstring 'hover in a dedicated buffer'
  map global user-lsp k ':lsp-hover<ret>'                 -docstring 'hover'
  map global user-lsp l ':lsp-code-lens<ret>'             -docstring 'run a code lens'
  map global user-lsp r ':lsp-references<ret>'            -docstring 'list references'
  map global user-lsp ) ':lsp-next-function<ret>'         -docstring 'jump to the next function'
  map global user-lsp ( ':lsp-previous-function<ret>'     -docstring 'jump to the previous function'
  map global user-lsp o ':lsp-outgoing-calls<ret>'        -docstring 'outgoing calls'
  map global user-lsp p ':lsp-workspace-symbol-incr<ret>' -docstring 'pick workspace symbol'
  map global user-lsp P ':lsp-workspace-symbol<ret>'      -docstring 'list workspace symbols'
  map global user-lsp R ':lsp-rename-prompt<ret>'         -docstring 'rename'
  map global user-lsp S ':lsp-document-symbol<ret>'       -docstring 'list workspace symbols'
  map global user-lsp s ':lsp-goto-document-symbol<ret>'  -docstring 'pick document symbol'
  map global user-lsp x ':lsp-find-error<ret>'            -docstring 'jump to the prev/next error'
  map global goto     d '<esc>:lsp-definition<ret>'       -docstring 'goto definition'
  map global goto     y '<esc>:lsp-type-definition<ret>'  -docstring 'type definition'
  map global insert <c-h> '<a-;>:lsp-signature-help<ret>' -docstring 'show signature help'

  lsp-enable
  lsp-inlay-code-lenses-enable global
  lsp-inlay-diagnostics-enable global
  lsp-inlay-hints-enable global
  lsp-diagnostic-lines-disable global
  lsp-auto-signature-help-enable
  set-option global lsp_auto_show_code_actions true
  set-option global lsp_hover_anchor true

  hook global WinSetOption filetype=(haskell|rust|python|go|javascript|typescript|zig) %{
    hook window BufWritePre .* lsp-formatting-sync
  }

  # Progress report
  declare-option -hidden str lsp_modeline_progress ""
  define-command -hidden -params 6 -override lsp-handle-progress %{
    set-option global lsp_modeline_progress %sh{
      if ! "$6"; then
        echo "$2${5:+" ($5%)"}${4:+": $4"}"
      fi
    }
  }

  set-face global InlayHint black+i
  set-face global InlayCodeLens comment
  set-face global DiagnosticInfo "%opt{blue}"
  set-face global DiagnosticHint "%opt{mauve}"
  set-face global DiagnosticWarning "%opt{orange}"
  set-face global DiagnosticError "%opt{red}"
}
