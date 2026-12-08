function editor --description 'Open $EDITOR and track recent files'
	track-recent-files $argv
	$EDITOR $argv
end
