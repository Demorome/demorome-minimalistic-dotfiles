function pick-files-dirs-maybe-cd
    set -l ls_result (ls -Ap --group-directories-first --color=always)
	if test -z "$ls_result"
    	echo 'Empty directory.'
    	commandline -f repaint
    	return
	end
    set -l results (printf "%s\n" $ls_result | fzf -m --reverse --ansi -0 $fzf_binds)
    set -l fzf_status $status
    if test $fzf_status -eq 0
		set -l last_char (string sub --start=-1 "$results")
		if test $last_char != '/'; or test (count $results) -ge 2
    		set -l cursor_pos (commandline --cursor)
    		for val in $results
    			commandline -i " \"$val\""
    		end
    		commandline --cursor $cursor_pos
    		return
		end
		cd $results[1]
	else if test $fzf_status -eq 69
    	cd ..
	else
    	return
	end

	clear
	ls-cmd
	commandline -f repaint

	# Recursion!
	pick-files-dirs-maybe-cd
end
