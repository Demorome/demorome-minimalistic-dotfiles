#!/bin/sh

work_scripts=~/bin/work-init/
chosen_script=$(ls $work_scripts | fzf)
if [ -n "$chosen_script" ]; then
	nohup $work_scripts$chosen_script 2>/dev/null 1>/dev/null
fi
exit
