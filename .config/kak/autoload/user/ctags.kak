provide-module config-ctags %{
    # require-module config-search
    # map global search t ':ctags-search ' -docstring 'search ctags'
    # map global search T ':ctags-generate<ret>' -docstring 'generate ctags'

    map global normal '<C-]>' '<a-i>w: ctags-search<ret>'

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
