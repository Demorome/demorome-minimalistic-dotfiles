function find-files
	set -l files (fzf --multi)
	if test -n "$files"
    	editor $files
	end
end
