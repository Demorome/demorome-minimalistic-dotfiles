function __dir-mark-set
    printf '\nEnter key to mark this directory:\n'
    # Read a single character without needing Enter
    # TODO: Detect Esc / Ctrl-c to cancel input.
    read -n 1 -l key
    if string match -qr '^[a-zA-Z0-9]$' -- "$key"
        # sed's 'w' flag lets us send changes to a file (/dev/stdout).
        # We can then check that with grep to see if any changes were made.
		sed -Ei 's@^('"$key"' = ).*$@\1'"$PWD"'@w /dev/stdout' $MARKS | grep -q '.*'; or echo "$key = $PWD" >> $MARKS
        echo "Marked '$key' -> "$PWD
    end
    commandline -f repaint
end
