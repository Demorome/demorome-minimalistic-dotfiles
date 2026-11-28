provide-module config-zig %{
  hook global BufSetOption filetype=zig %{
    set-option buffer indentwidth 4
  }
}
