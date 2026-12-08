function smart-preview
    	set -l last_char (string sub --start=-1 $argv)
    	# TODO: Check for MIME filetype, for image support?
    	if test $last_char = '/'
            command ls -Ap --group-directories-first --color=always $argv
    	else
        	# TODO: Find an ethical `bat` replacement and use that instead, for fancy colors.
        	command cat $argv
    	end
end
