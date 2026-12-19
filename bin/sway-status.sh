#!/bin/sh
while true
do
	utc="$(TZ=UTC date +"%Hh")"
	france="$(TZ=Europe/Paris date +"%Hh")"
	alberta="$(TZ=America/Edmonton date +"%Hh")"
	# Show UTC time offset.
	# utc=$(date +%z)
	local="$(date +"%m-%d, %a")"
	local_time="$(date +"%H:%M")"
	battery=$(cat /sys/class/power_supply/BAT0/capacity)

	# Idc if time is slightly off, optimize for battery life.
	sleep_time='60s'

	# Low battery warning.
	if [ $battery -le '30' ]; then
        battery="<span foreground=\"red\"><b>${battery}%</b></span>"
	else
    	battery=$battery'%'
    fi

	hour="$(date +"%-H")"
	if [ $hour -ge '22' ] || [ $hour -le '6' ]; then
		brightnessctl set 1 1>/dev/null 2>/dev/null
		# swaymsg 'bar mode dock' 1>/dev/null 2>/dev/null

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
    		blink_color='#990000'
        else
    		blink_color='#ff3300'
        fi
        local_time="<span foreground=\"$blink_color\"><b>$local_time</b></span>"

        sleep_time='0.5s'
	# else
    	# swaymsg 'bar mode hide' 1>/dev/null 2>/dev/null
	fi

	if [ $hour -gt '22' ] || [ $hour -lt '7' ] || [ $(( $hour % 2 )) -ne 0 ]; then
    	if echo $(wifi) | grep -q 'on'; then
    		doas /usr/bin/wifi off 1>/dev/null 2>/dev/null
    	fi
	else
    	if echo $(wifi) | grep -q 'off'; then
        	doas /usr/bin/wifi on 1>/dev/null 2>/dev/null
        fi
	fi

	if [ $hour -lt '7' ]; then
    	doas /sbin/poweroff
    fi

	# mail=$(unread-mails)
	# mail_icon='Unread'
	# if [ $mail -gt 0 ]; then
 #    	mail="<span foreground=\"yellow\"><b>$mail $mail_icon</b></span>"
	# else
 #    	mail="$mail $mail_icon"
	# fi

	local_time="<span foreground=\"#00F000\"><b>$local_time</b></span>"
	dim_color='#403000'
	printf '<span foreground="'$dim_color'">%s | UTC %s, FR %s, AB %s | %s, %s</span>\n' \
		"$battery" "$utc" "$france" "$alberta" "$local" "$local_time"

	sleep $sleep_time
done
