#!/bin/sh

# Convert /foo/bar.baz(53,12):someError format to /foo/bar.baz:53:12:someError.
# This standardizes it to the 'make' error format.
# We don't care about the :someError part, but we can ignore that delimiter.
INPUT=$(echo "$1" | sed -E "s/^([^(]+)\(([0-9]+),([0-9]+)\)/\1:\2:\3/")

FILE=$(echo "$INPUT" | cut -d: -f1)
LINE=$(echo "$INPUT" | cut -sd: -f2)

if [ -n "$LINE" ]; then
    # LINE may be "line 53".
    # Thus, strip all non-numerical characters.
	LINE=$(echo "$LINE" | tr -d \[[:blank:]a-zA-Z\])

    COL=$(echo "$INPUT" | cut -sd: -f3)
fi

if [ -n "$COL" ]; then
    $EDITOR "+$LINE:$COL" "$FILE"
elif [ -n "$LINE" ]; then
	$EDITOR "+$LINE" "$FILE"
else
	$EDITOR "$FILE"
fi
