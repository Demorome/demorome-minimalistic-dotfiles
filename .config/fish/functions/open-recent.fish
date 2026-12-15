function open-recent
    cd $HOME
    set -l result (tac "$recent_files_list" | fzf)
    if test -n "$result"
        cd $HOME/(dirname "$result")
        clear
        commandline -f repaint
        editor $HOME/$result
    else
        cd -
    end
end
