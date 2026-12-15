function __dir-mark-jump
    printf '\nEnter mark key to jump to:\n'
    read -n 1 -l key
    set -l jump_dir (sed -En 's@^'"$key"' = (.*)$@\1@w /dev/stdout' $MARKS)
    if test -n "$jump_dir"
        cd "$jump_dir"
        clear
        commandline -f repaint
        ls-cmd
    else
        echo "Mark '$key' not set"
    end
    commandline -f repaint
end
