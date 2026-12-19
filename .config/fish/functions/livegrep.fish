function livegrep
    set -l repo_info (command git rev-parse --git-dir --git-common-dir --is-inside-git-dir --is-bare-repository --is-inside-work-tree HEAD 2>/dev/null)
    set -l url (command git remote get-url origin)
    set -l in_dotfiles (echo "$url" | grep 'dotfiles')

    # Prefer regular `grep` in dotfiles; otherwise, we'd be ignoring
    # everything that's untracked, which is most things.
    if test -n "$repo_info"; and not test -n "$in_dotfiles"
        set -f grep_cmd "command git grep -rEIn --column --color=always"
    else if test -n (which ag)
        set -f grep_cmd "command ag -p $XDG_CONFIG_HOME/grepignore -rS --no-group --numbers --column --color"
        if test -n "$in_dotfiles"
            set -f grep_cmd "$grep_cmd -U"
        end
    else
        set -f grep_cmd "command grep -rEIn --color=always $GREP_EXCLUDE_DIRS_QUOTED"
    end

    # echo $grep_cmd

  true | fzf \
    --ansi \
    --disabled \
    --bind "change:reload:sleep 0.1; \
		    $grep_cmd $argv -- {q} 2>/dev/null \
                  || true" \
    --delimiter ":" \
    # --preview 'command grep --color=always -B 5 -A 5 {q} {1}' \
    # --preview 'nl -ba {1} | sed -n "$(( {2} > 10 ? {2} - 10 : 1 )),$(( {2} + 15 ))p"' \
    # --preview '
    #     set -l file {1}
    #     set -l line {2}
    #     set -l start (math "max(1, $line - 6)")
    #     set -l end (math "$line + max(5, 13 - $line)")
    #     nl -ba -s "  " -v 1 "$file" | sed -n "$start,$end p" | command grep --color=always -E "^ *$line  .*|\$"
    # ' \
    --preview 'smart-preview {1} {2} {3}' \
    # --preview-window 'up:80%:border-bottom:+{2}+3/3' \
    --preview-window 'up:40%,border-bottom' \
    --bind "enter:execute:track-recent-files {1} && $EDITOR +{2}:{3} {1}"
	# --bind "ctrl-u:preview-page-up" --bind "ctrl-d:preview-page-down"
end
