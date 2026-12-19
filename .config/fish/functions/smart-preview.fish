function smart-preview
    set -l path (realpath $argv[1])
	set -l last_char (string sub --start=-1 $argv[1])
	# TODO: Check for MIME filetype, for image support?
	if test $last_char = '/'
        command ls -Ap --group-directories-first --color=always $path
	else
    	set -l file $path
        set -l line $argv[2]
        # set -l column $argv[3]

        if test -n "$line"
            set -l start (math "max(1, $line - 6)")
            set -l end (math "$line + max(5, 13 - $line)")
            nl -ba -s "  " -v 1 "$file" | sed -n "$start,$end p" | command grep --color=always -E "^ *$line  .*|\$"
        else
        	# TODO: Find an ethical `bat` replacement and use that instead, for fancy colors.
        	command cat $path
        end
	end
end
