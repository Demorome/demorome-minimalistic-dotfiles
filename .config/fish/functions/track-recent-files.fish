function track-recent-files
	for a in $argv
		# Get the full path, relative to $HOME.
		set --local a (string replace "$HOME/" '' (realpath "$a"))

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
