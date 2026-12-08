#!/bin/sh
while true
do
	utc="$(TZ=UTC date +"%H:%M")"
	france="$(TZ=Europe/Paris date +"%H:%M")"
	alberta="$(TZ=America/Edmonton date +"%H:%M")"
	# Show UTC time offset.
	# utc=$(date +%z)
	local="$(date +"%m-%d, %a")"
	local_time="$(date +"%H:%M")"
	battery=$(cat /sys/class/power_supply/BAT0/capacity)

	# Idc if time is slightly off, optimize for battery life.
	sleep_time='60s'

	# TODO: Force swaybar on if battery is low (red battery color).

	hour="$(date +"%H")"
	if [ $hour -ge '22' ] || [ $hour -le '6' ]; then
		brightnessctl set 1% 1>/dev/null 2>/dev/null
		swaymsg 'bar mode dock' 1>/dev/null 2>/dev/null
		# Make the time blinking red.
		# 5 = blinking.
		# 31 = red.
		# local=$(printf '\e[5;31m%s\e[m' "$local")
		# Aww, ANSI doesn't work for swaybar.
		# Use pango markup instead.

		# The hyphen (-) allows us to get ex. 8 instead of 08.
		# This could avoid interpreting the value as an octal later.
        seconds="$(date +%-S)"

		# Credits for the modulo syntax:
		# https://stackoverflow.com/a/60014569
        if [ $(( $seconds % 2 )) -eq 0 ]; then
    		COLOR='#990000'
        else
    		COLOR='#ff3300'
        fi
        local_time="<span foreground=\"$COLOR\"><b>$local_time</b></span>"

        sleep_time='0.5s'
	else
    	swaymsg 'bar mode hide' 1>/dev/null 2>/dev/null
	fi

	printf '%s%% | UTC %s, FR %s, AB %s | %s, %s\n' "$battery" "$utc" "$france" "$alberta" "$local" "$local_time"

	sleep $sleep_time
done
