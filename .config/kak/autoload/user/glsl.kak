provide-module config-glsl %{
  hook global BufCreate .*[.]glsl %{
    set-option buffer filetype glsl
  }
}
