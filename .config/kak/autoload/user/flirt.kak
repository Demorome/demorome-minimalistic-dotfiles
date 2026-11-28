provide-module config-flirt %{
  define-command -docstring 'flirt-cd: change the current working directory through flirt' flirt-cd %{
    try %{
      cd %sh{ tmux popup -E flirt }
    }
  }

  # Interactive cd (via flirt-tmux)
  define-command icd -docstring 'interactive cd' %{
    try %{
      change-directory %sh{ flirt-tmux }
    }
  }
}
