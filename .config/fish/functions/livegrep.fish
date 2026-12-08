function livegrep
  true | fzf \
    --ansi \
    --disabled \
    --bind "change:reload:sleep 0.1; \
		    command grep -rEIn --color=always $GREP_EXCLUDE_DIRS_QUOTED $argv -- {q} 2>/dev/null \
                  || true" \
    --delimiter ":" \
    # --preview 'command grep --color=always -C 5 {q} {1}' \
    # --preview 'nl -ba {1} | sed -n "$(( {2} > 10 ? {2} - 10 : 1 )),$(( {2} + 15 ))p"' \
    --preview '
        set -l file {1}
        set -l line {2}
        set -l start (math "max(1, $line - 15)")
        set -l end (math "$line + 15")
        nl -ba -v 1 "$file" | sed -n "$start,$end p" | command grep --color=always -E "^ *$line.*|\$"
    ' \
    # --preview-window 'up:80%:border-bottom:+{2}+3/3' \
    --preview-window 'up:80%,border-bottom' \
    --bind "enter:execute:track-recent-files {1} && $EDITOR +{2} {1}"
end
