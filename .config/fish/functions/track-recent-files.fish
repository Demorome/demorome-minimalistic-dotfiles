function track-recent-files
	for a in $argv
		# Get the full path, relative to $HOME.
		if not echo $a | grep -qE '^[/~]'
    		set --function a (string replace "$HOME/" '' "$PWD"'/'"$a")
		end

    	# Check if file exits.
    	# WARNING: If we're creating a new file, then it won't get tracked...
		# if not test -f $a
			# continue
		# end

    	# Remove from the list if possible, so it can be 'refreshed'.
    	sed -i '\@^'"$a"'$@d' "$recent_files_list"

    	# Append to bottom of the list; bottom = most recent.
		echo "$a" >> "$recent_files_list"
	end
end
