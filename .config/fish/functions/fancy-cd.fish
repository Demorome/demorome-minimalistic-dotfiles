function fancy-cd --description 'Change directory'
    if test -n "$argv[1]"
        cd "$argv[1]"
    end

    if set -l result (fzf --walker=dir,follow --scheme=path --no-multi --print0 --reverse)
      cd -- $result
      clear
      ls-cmd
    else
        if test -n "$argv[1]"
    		cd -
        end
    end

    commandline -f repaint
end
