function __dir-mark-jump
    read -n 1 -l key
    set -l jump_dir (sed -En 's@^'"$key"' = (.*)$@\1@w /dev/stdout' $HOME/$marks_file)
    if test -n "$jump_dir"
        cd "$jump_dir"
    else
        echo "Mark '$key' not set"
    end
    commandline -f repaint
end
