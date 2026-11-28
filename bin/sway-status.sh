#!/bin/sh
while true
do
	#utc="$(TZ=UTC date +"%H")"
	# Show UTC time offset.
	utc=$(date +%z)
	local="$(date +"%m-%d %H:%M")"
	battery=$(cat /sys/class/power_supply/BAT0/capacity)
	printf "%s%% | UTC %s | %s\n" "$battery" "$utc" "$local"

	# I only show the status bar manually, and idc if it's a minute off.
	sleep 60s
done
