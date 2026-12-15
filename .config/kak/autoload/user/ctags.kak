provide-module config-ctags %{
    define-command -hidden config-ctags-search %{
        map window prompt <c-j> <tab>
        map window prompt <c-k> <s-tab>
        hook -once window ModeChange .*:prompt:.* %{
            map window prompt <c-j> <down>
            map window prompt <c-k> <up>
        }
        ctags-search
    }

    # require-module config-search
    # map global search t ': ctags-search ' -docstring 'search ctags'
    # map global search T ': ctags-generate<ret>' -docstring 'generate ctags'
    map global user <a-T> ': tags-generate<ret>' -docstring 'generate ctags'

    map global normal '<C-]>' '<a-i>w: config-ctags-search<ret>'
    map global normal <C-ret> '<a-i>w: config-ctags-search<ret>'
    map global normal <S-ret> '<a-i>w: config-ctags-search<ret>'

    # hook global WinDisplay .* %{
    #     ctags-enable-autocomplete
    # }

    # Auto-cd to project root.
    hook global WinDisplay .* %{
      try change-directory-project-root
    }

    hook global KakBegin .* %{
        evaluate-commands %sh{
            path="$PWD"
            while [ "$path" != "$HOME" ] && [ "$path" != "/" ]; do
                if [ -e "./tags" ]; then
                    printf "%s\n" "set-option -add current ctagsfiles %{$path/tags}"
                    break
                else
                    cd ..
                    path="$PWD"
                    # Replace any instances of repeated '/' with a single '/'
                    path=`echo "$path" | tr -s /`
                fi
            done
        }
    }
}
