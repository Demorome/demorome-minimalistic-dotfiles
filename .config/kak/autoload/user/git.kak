provide-module config-git %{
  require-module git-blame
  require-module git-commit2
  require-module git-log
  require-module git-modeline
  require-module git-status

  add-highlighter global/git-diff flag-lines Default git_diff_flags

  set-option global git_diff_add_char "▏"
  set-option global git_diff_mod_char "▏"


  hook global -group git-list-branches BufSetOption filetype=git-branches %{
    map buffer user , ':enter-user-mode git-branches<ret>' -docstring 'git'
  }

  hook global -group git-main-hook BufCreate .* %{
    # Update git diff column signs
    try %{ git show-diff }
  }

  hook global -group git-main-hook FocusIn .* %{
    # Update git diff column signs
    try %{ git update-diff }
  }

  hook global -group git-main-hook BufReload .* %{
    # Update git diff column signs
    try %{ git update-diff }
  }

  hook global -group git-main-hook BufWritePost .* %{
    # Update git diff column signs
    try %{ git update-diff }
  }

  declare-user-mode user-git
  map global user     g ':enter-user-mode user-git<ret>'    -docstring 'git'
  map global user-git c ':enter-user-mode git-commit2<ret>' -docstring 'commit…'
  map global user-git g ':git-status<ret>'                  -docstring 'status'
  map global user-git l ':git-log -100<ret>'                -docstring 'log'
  map global user-git L ':git-log<ret>'                     -docstring 'log (all)'
  map global user-git p ':git prev-hunk<ret>'               -docstring 'prev hunk'
  map global user-git n ':git next-hunk<ret>'               -docstring 'next hunk'
  map global user-git k ':git apply --cached<ret>'          -docstring 'stage'
  map global user-git K ':git apply --reversed<ret>'        -docstring 'unstage'
}
