function open-recent
    cd $HOME
    set -l results (tac "$recent_files_list" | fzf)
    if test -n "$results"
        editor $results
    end
    cd -
end
