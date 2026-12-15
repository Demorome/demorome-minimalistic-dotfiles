# FIXME: Move these 2 to .profile!
# Increase file descriptor limit.
# This is in case you have a big codebase and a chunky LSP.
#ulimit -n 4096

fish_add_path /home/demorome/.dotnet/tools

### INTERACTIVE SHELL SETTINGS ###
if not status --is-interactive
	exit
end

set -gx FZF_DEFAULT_OPTS \
	'--preview="smart-preview {}" 
	--preview-window=right,66%'

set -g __fish_git_prompt_show_informative_status 1
set -g __fish_git_prompt_char_dirtystate '+'
set -g __fish_git_prompt_char_stagedstate '++'
set -g __fish_git_prompt_showcolorhints 1
set -g __fish_git_prompt_describe_style 'branch'
set -g __fish_git_prompt_char_cleanstate ''

#
# == Functions
#
abbr --add l ls-cmd
function ls-cmd
	command ls -Ap --group-directories-first --color=auto -1
end

set -g fzf_binds \
	--bind "alt-l:accept" --bind "alt-q:abort" \
	--bind "l:accept" \
	# Custom exit code, to signal a special exit case (go up a directory).
	--bind "h:become(exit 69)" --bind "alt-h:become(exit 69)" \
	--bind "q:abort" \
	--bind "alt-c:abort" --bind "alt-k:up" --bind "alt-j:down" --bind "alt-enter:accept" \
	--bind "k:up" --bind "j:down" \
	--bind "ctrl-k:put(k)" --bind "ctrl-j:put(j)" --bind "ctrl-h:put(h)" --bind "ctrl-l:put(l)" \
	--bind "/:show-input" \
	--bind "ctrl-u:preview-page-up" --bind "ctrl-d:preview-page-down" \
	--bind "start:hide-input" \
	# Start in the center, to reduce the navigation distance with vi-style nav.
	--sync --bind 'result:transform:
		set -l half_match (math ceil $FZF_MATCH_COUNT / 2)
		echo "pos($half_match)"'
	#--bind "alt-tab:toggle+down" --bind "alt-shift-tab:toggle+up"

function pick-files-dirs-maybe-auto-cd
    set -l ls_result (ls -Ap --group-directories-first --color=always)
	if test -z "$ls_result"
    	echo 'Empty directory.'
    	commandline -f repaint
    	return
	end
    set -l results (printf "%s\n" $ls_result | fzf -m --reverse --ansi -0 $fzf_binds)
    set -l fzf_status $status
    if test $fzf_status -eq 0
		set -l last_char (string sub --start=-1 "$results")
		if test $last_char != '/'; or test (count $results) -ge 2
    		set -l cursor_pos (commandline --cursor)
    		for val in $results
    			commandline -i " \"$val\""
    		end
    		commandline --cursor $cursor_pos
    		return
		end
		cd $results[1]
	else if test $fzf_status -eq 69
    	cd ..
	else
    	return
	end

	clear
	ls-cmd
	commandline -f repaint
	# Recursion!
	pick-files-dirs-maybe-auto-cd
end

bind alt-c fancy-cd
bind alt-C fancy-cd-from-home
bind -M insert alt-c fancy-cd
bind -M insert alt-C fancy-cd-from-home

set -g MARKS $HOME/.marks

function marks -d 'View+edit all active marks'
    $EDITOR $MARKS
end

# Bind in Vi Normal (default) mode
bind -M default m __dir-mark-set
bind -M insert alt-m __dir-mark-set
bind -M insert ctrl-m __dir-mark-set
bind -M default "'" __dir-mark-jump
bind -M default '`' __dir-mark-jump
bind -M insert "alt-'" __dir-mark-jump
bind -M insert 'alt-`' __dir-mark-jump

#
# == Keybindings
#

abbr -a weather 'wget -Sq -O - wttr.in/?T 2>/dev/null | less'

# Sync Fish Vi-mode copy+pasting to global clipboard.
# If we don't specify a --mode, "default" is used, aka Vi's "normal" mode, aka command mode.
bind yy fish_clipboard_copy
bind y fish_clipboard_copy
bind --mode visual y fish_clipboard_copy
bind p fish_clipboard_paste

# Enable Vi keybinds
set -g fish_key_bindings fish_vi_key_bindings

bind --mode insert ctrl-r history-pager
bind --mode default q backward-word

# Allow changing cursor position without reaching for arrow keys or Normal mode.
bind --mode insert ctrl-l forward-char 
bind --mode insert ctrl-h backward-char 

# 'echo' is there to insert a newline, so ls output is aligned.
bind --mode insert alt-l 'pick-files-dirs-maybe-auto-cd'
bind --mode insert alt-h 'cd ..' clear 'ls-cmd' repaint
bind --mode insert alt-j 'nextd' clear 'ls-cmd' repaint
bind --mode insert alt-k 'prevd' clear 'ls-cmd' repaint

#abbr --add c 'pick-files-dirs-maybe-auto-cd'
bind --mode insert ctrl-j down-or-search
bind --mode insert ctrl-k up-or-search

set -gx GREP_EXCLUDE_DIRS_BASE --exclude-dir='bin' --exclude-dir='obj'
# This version can more safely be used inside eval'd string commands.
set -gx GREP_EXCLUDE_DIRS_QUOTED "$GREP_EXCLUDE_DIRS_BASE" --exclude-dir="'.*'"
set -gx GREP_EXCLUDE_DIRS_UNQUOTED "$GREP_EXCLUDE_DIRS_BASE" --exclude-dir='.*'

function grep --wraps grep
    # -I is so we ignore binary files.
    # -E is for Extended Regexp.
    # -n is to print line numbers.
    command grep --color=always -IEn $GREP_EXCLUDE_DIRS_UNQUOTED $argv
end

function improve-grep-format
    # TODO: Is there a way to optimize this? Async?
	while read -l dir_match
		set -l dir (echo $dir_match | cut -d: -f 1,2)
		set -l match (echo $dir_match | cut -d: -f 3)

        # Adding the ./ helps so my Foot terminal can accurately quick-open files.
        # Otherwise, increase readability by splitting the output.
		printf "./$dir\n$match\n\n"
	end
end

# 'ctrl-g' is for grepping inside the directory. 
# bind --mode insert ctrl-g 'commandline "grep -ri \'"' 'set -l cursor_pos (commandline --cursor)' 'commandline -i "\' | improve-grep-format"' 'commandline --cursor $cursor_pos'
bind --mode insert ctrl-g 'livegrep'

# TODO: Add 'git grep' shortcuts!

# TODO: Improve fzf options here? Make it auto-open in xdg-open or $EDITOR?
# TODO: Add file preview to fzf!
# bind --mode insert ctrl-f 'commandline "find . -type f -iname \'*"' 'set -l cursor_pos (commandline --cursor)' 'commandline -i "\' | fzf"' 'commandline --cursor $cursor_pos'
# "Find Files" mode.
bind --mode insert ctrl-f 'find-files'

# Units allows unit conversion, ex currency, and even calculates math with sin, cos, etc.
# TODO: replace default currency away from USD.
# TODO: Find a non-Python script to update currency exchange rates.
set -g math_cmd 'units -t'
abbr --add u --set-cursor=! '$math_cmd "!"'
# Lenghty binding that is just the equivalent of the above abbrev.
# Most of the code is just to set and restore the cursor pos, so we land in the string.
bind --mode insert ctrl-u 'commandline "$math_cmd \'"' 'set -l cursor_pos (commandline --cursor)' 'commandline -i "\'"' 'commandline --cursor $cursor_pos'
# bind --mode insert ctrl-m 'commandline "$math_cmd \'"' 'set -l cursor_pos (commandline --cursor)' 'commandline -i "\'"' 'commandline --cursor $cursor_pos'

abbr --add t --set-cursor=! "echo '- !' >> "'$TODO'
bind --mode insert ctrl-t 'commandline "echo \'- "' 'set -l cursor_pos (commandline --cursor)' 'commandline -i "\' >> \$TODO"' 'commandline --cursor $cursor_pos'
# Open editor at the last line.
bind --mode insert alt-t "$EDITOR +(wc -l < $TODO) $TODO"

abbr --add n --set-cursor=! "echo '- !' >> "'$NOTES'
bind --mode insert ctrl-n 'commandline "echo \'- "' 'set -l cursor_pos (commandline --cursor)' 'commandline -i "\' >> \$NOTES"' 'commandline --cursor $cursor_pos'
# Open editor at the last line.
bind --mode insert alt-n "$EDITOR +(wc -l < $NOTES) $NOTES"

# Quick-open mail.
abbr --add m 'aerc'
# bind --mode insert ctrl-m 'aerc'

abbr --add irc 'catgirl config'

bind --mode insert ctrl-z 'fg' repaint
bind --mode insert alt-z 'fg' repaint

# TODO: Find/make a flirt replacement. Very cool concept, but embraces Rust dependency hell.
#bind --mode insert ctrl-s 'commandline -i "\$(flirt)"'
#bind --mode insert ctrl-s 'commandline -i "\fzf -m --walker=file,dir,follow,hidden"'

# TODO: Find a more ethical fzf replacement.
set -g arg_finder '$(fzf -m --walker=file,follow,hidden --preview="cat {}")'
abbr --add f --position anywhere $arg_finder 
abbr --add F 'fzf -m' 
#bind --mode insert ctrl-f 'commandline -i "\$(fzf -m --preview=\"cat {}\")"'
#bind --mode insert ctrl-f 'cd $(fzf -m --walker=dir,follow,hidden --preview="cat {}")' repaint
bind --mode insert alt-f 'cd $(fzf -m --walker=dir,follow,hidden --preview="cat {}")' repaint

# Quick-return to Normal mode.
#bind --mode insert jj -m default backward-char force-repaint
bind --mode insert ctrl-space -m default backward-char force-repaint
# Need to replace the ctrl+space binding, previously used to escape abbrevs.
bind --mode insert ctrl-shift-space 'commandline -i " "'

abbr --add q exit

# Quick-enter local containter.
# Mostly used to get glibc-reliant software working,
# if we're in a MUSL libc environment.
bind --mode insert alt-a 'distrobox enter arched' repaint

#
# Add GOTO mode.
#
# Enter GOTO mode.
bind --mode insert alt-g --sets-mode goto clear-screen
# Exit GOTO mode.
bind --mode goto jj -m insert repaint-mode
bind --mode goto escape -m insert repaint-mode
bind --mode goto alt-g -m insert repaint-mode
# One-shot movement to common paths/files.
bind --mode goto alt-c -m insert 'cd ~/code' repaint 'echo' 'ls-cmd' repaint
bind --mode goto c -m insert 'cd ~/code' repaint 'echo' 'ls-cmd' repaint
bind --mode goto alt-b -m insert 'cd ~/bin' repaint 'echo' 'ls-cmd' repaint
bind --mode goto b -m insert 'cd ~/bin' repaint 'echo' 'ls-cmd' repaint
bind --mode goto alt-C -m insert 'cd ~/.config' repaint 'echo' 'ls-cmd' repaint
bind --mode goto C -m insert 'cd ~/.config' repaint 'echo' 'ls-cmd' repaint
bind --mode goto alt-d -m insert 'cd ~/Downloads' repaint 'echo' 'ls-cmd' repaint
bind --mode goto d -m insert 'cd ~/Downloads' repaint 'echo' 'ls-cmd' repaint
#bind --mode goto t -m insert 'cd ~/Trash' repaint 'echo' 'ls-cmd' repaint
bind --mode goto alt-l -m insert 'cd ~/learn' repaint 'echo' 'ls-cmd' repaint
bind --mode goto l -m insert 'cd ~/learn' repaint 'echo' 'ls-cmd' repaint
# 's' for Shell.
bind --mode goto alt-s -m insert '$EDITOR ~/.config/fish/config.fish' repaint
bind --mode goto s -m insert '$EDITOR ~/.config/fish/config.fish' repaint
bind --mode goto alt-S -m insert 'cd ~/.config/fish' repaint 'echo' 'ls-cmd' repaint 'pick-files-dirs-maybe-auto-cd'
bind --mode goto S -m insert 'cd ~/.config/fish' repaint 'echo' 'ls-cmd' repaint 'pick-files-dirs-maybe-auto-cd'
# 'm' for window Manager.
bind --mode goto alt-m -m insert '$EDITOR ~/.config/sway/config' repaint 'echo' 'ls-cmd' repaint
bind --mode goto m -m insert '$EDITOR ~/.config/sway/config' repaint 'echo' 'ls-cmd' repaint
# 'e' for Editor.
bind --mode goto alt-e -m insert '$EDITOR ~/.config/kak/kakrc' repaint 'echo' 'ls-cmd' repaint
bind --mode goto e -m insert '$EDITOR ~/.config/kak/kakrc' repaint 'echo' 'ls-cmd' repaint
bind --mode goto alt-E -m insert 'cd ~/.config/kak/autoload/user' repaint 'echo' 'ls-cmd' repaint 'pick-files-dirs-maybe-auto-cd'
bind --mode goto E -m insert 'cd ~/.config/kak/autoload/user' repaint 'echo' 'ls-cmd' repaint 'pick-files-dirs-maybe-auto-cd'
# 't' for Terminal emulator.
bind --mode goto alt-t -m insert '$EDITOR ~/.config/foot/foot.ini' repaint 'echo' 'ls-cmd' repaint
bind --mode goto t -m insert '$EDITOR ~/.config/foot/foot.ini' repaint 'echo' 'ls-cmd' repaint
# 'B' for Browser.
bind --mode goto B -m insert '$EDITOR ~/.config/w3m/keymap' repaint 'echo' 'ls-cmd' repaint
bind --mode goto alt-B -m insert '$EDITOR ~/.config/w3m/keymap' repaint 'echo' 'ls-cmd' repaint
# 'k' for Kakoune (offline wiki).
bind --mode goto k -m insert 'cd ~/learn/wiki/kak' repaint 'echo' 'ls-cmd' repaint 'pick-files-dirs-maybe-auto-cd'
bind --mode goto alt-k -m insert 'cd ~/learn/wiki/kak' repaint 'echo' 'ls-cmd' repaint 'pick-files-dirs-maybe-auto-cd'
# Show help.
bind --mode goto ? 'echo "TODO"'
bind --mode goto alt-? 'echo "TODO"'

#
# == Visuals
# 

# Show the Vi-style mode in prompt.
# TODO: Show this after the path?: https://www.reddit.com/r/fishshell/comments/lfb6ua/vi_mode_indicator_configuration/
function fish_mode_prompt
  switch $fish_bind_mode
    case default
      set_color --bold red
      echo '[N]'
    case insert
      set_color --bold green
      echo '[I]'
    case replace_one
      set_color --bold green
      echo '[R]'
    case replace
      set_color --bold bryellow
      echo '[R]'
    case visual
      set_color --bold brmagenta
      echo '[V]'
    case operator f F t T
      set_color --bold cyan
      echo '[N]'
    case goto
      set_color --bold yellow
      echo '[GOTO]'
  #case mark
      # set_color --bold yellow
      # echo '[MARK]'
    case '*'
      set_color --bold red
      echo '[?]'
  end
  set_color --reset
  echo ' '
end

# overwrite greeting
# potentially disabling fastfetch
function fish_greeting
    # smth smth
end

#
# == Abbreviations / aliases
#

# Translate error numbers into readable messages.
abbr --add error errno

abbr --add 4DIRS --set-cursor=! "$(string join \n -- 'for dir in */' 'cd $dir' '!' 'cd ..' 'end')"

# Minimize distractions by hiding tabs and omnibar.
abbr --add firefox 'exec firefox --kiosk'
abbr --add discord 'exec firefox --kiosk discord.com/channels/@me'

# Convenient aliases for power management,
# especially w/ doas config change to not require password for these.
# Specify the path for safety.
abbr --add shutdown 'doas /sbin/poweroff'
abbr --add poweroff 'doas /sbin/poweroff'
abbr --add reboot 'doas /sbin/reboot'

# Shortcuts to quick-open nvim with fuzzy file finding.
# Based on a tip from https://micahkepe.com/blog/workflow-automation/
# For fzf, the -m flag allows us to select multiple files with TAB,
# and then these will be put in open buffers when we open Vim!
#abbr --add v 'vim $(fzf -m --preview="bat --color=always {}")'

set -gx recent_files_list "$HOME/.recent"
bind --mode insert alt-r 'open-recent'
abbr --add E "editor" $arg_finder
abbr --add e "editor"

# Quickly search a work topic in the terminal, pretty sweet.
abbr -a w --set-cursor=! 'surfraw duckduckgo \'!\''
abbr -a ww 'w3m -B'
abbr -a www 'w3m -B'
abbr -a w3m 'w3m -B'

# Some abbr taken from https://github.com/lewisacidic/fish-scripting

function mkdir-cd
	command mkdir -p $argv[1]
	cd $argv[1]
end

# REMINDER: cdh is cool!
abbr --add - 'cd -'
#abbr -a rm 'trash-put'
#abbr -a sed sd
#abbr -a awk string
abbr -a ln 'ln -s'
abbr -a rd 'rmdir'
abbr -a md 'mkdir-cd'
abbr -a 'rmr' 'rm -ri'
abbr -a r 'rm -ri'
abbr -a c --set-cursor=! 'cd ! && ls-cmd'
# abbr -a cd --set-cursor=! 'cd ! && ls-cmd'

#alias l='eza -blF --git --header --group-directories-first --icons=auto --color=auto'
#alias d='dirs'
abbr -a xteink 'doas setfacl -m u:demorome:rw /dev/ttyACM-1'

# Dotnet
abbr -a dn 'dotnet'
abbr -a dnr 'dotnet run'
abbr -a dnb 'dotnet build'
abbr -a dnc 'dotnet clean'
abbr -a dnw 'dotnet watch'

# Git
# TODO: Use GOT (Game of Trees) instead, since it's anti-LLM?
# Mostly based on https://github.com/lewisacidic/fish-git-abbr
abbr --add g 'git status -sb'
abbr --add lg 'lazygit'
abbr --add gg 'lazygit'

abbr --add ga "git add -p"
# Adds all files to the git index, including untracked.
abbr --add gaa 'git add --all'
# u = update (add all tracked files).
abbr --add gau 'git add -u'
abbr --add gapp 'git apply'

abbr --add gb 'git branch'
abbr --add gba 'git branch -a'
abbr --add gbd 'git branch -d'
abbr --add gbD 'git branch -D'
abbr --add gbnm 'git branch --no-merged'
abbr --add gbr 'git branch --remote'

abbr --add gbl 'git blame -b -w'

abbr --add gbs 'git bisect'
abbr --add gbsb 'git bisect bad'
abbr --add gbsg 'git bisect good'
abbr --add gbsr 'git bisect reset'
abbr --add gbss 'git bisect start'

abbr --add gc 'git commit -v'
abbr --add gci 'git commit --allow-empty -v -m\'chore: initial commit\''
abbr --add gc! 'git commit -v --amend'
abbr --add gcn 'git commit -v --no-edit'
abbr --add gcn! 'git commit -v --amend --no-edit'
abbr --add gca 'git commit -a -v'
abbr --add gca! 'git commit -a -v --amend'
abbr --add gcan! 'git commit -a -v --no-edit --amend'
abbr --add gcans! 'git commit -a -v -s --no-edit --amend'
abbr --add gcam 'git commit -a -m'
abbr --add gcas 'git commit -a -s'
abbr --add gcasm 'git commit -a -s -m'
abbr --add gcsm 'git commit -s -m'
abbr --add gcm --position anywhere --set-cursor "git commit -m '%'"
abbr --add gcs 'git commit -S'

abbr --add gcf 'git config --list'

abbr --add gcls 'git clone --recurse-submodules'
abbr --add gcl 'git clone --bare'

abbr --add gclean 'git clean -id'

abbr --add gco 'git checkout'
abbr --add gcob 'git checkout -b'
abbr --add gcom 'git checkout (git_main_branch)'
abbr --add gcod 'git checkout (git_develop_branch)'
abbr --add gcof 'git checkout (git_feature_prepend)/'
abbr --add gcoh 'git checkout hotfix/'
abbr --add gcor 'git checkout release/'
abbr --add gcos 'git checkout support/'
abbr --add gcors 'git checkout --recurse-submodules'

abbr --add gcount 'git shortlog -sn'

abbr --add gcp 'git cherry-pick'
abbr --add gcpa 'git cherry-pick --abort'
abbr --add gcpc 'git cherry-pick --continue'

abbr --add gd 'git diff'
# Git diff all staged and unstaged changes.
abbr --add gda 'git diff HEAD'
# Git diff just (u)nstaged changes.
abbr --add gdu 'git diff'
abbr --add gds 'git diff --staged'
abbr --add gdca 'git diff --cached'
abbr --add gdcw 'git diff --cached --word-diff'
abbr --add gdt 'git diff-tree --no-commit-id --name-only -r'
# abbr --add gdnolock 'git diff ":(exclude)package-lock.json" ":(exclude)*.lock"'
abbr --add gdup 'git diff @{upstream}'
# abbr --add gdv 'git diff -w $@ | view -'

abbr --add gdct 'git describe --tags (git rev-list --tags --max-count=1)'

abbr --add gf 'git fetch'
abbr --add gfa 'git fetch --all --prune'
abbr --add gfo 'git fetch origin'

# gg
# gga
# ggf
# ggfl
# ggl
# ggp
# ggpnp
# ggpull
# ggpur
# ggpush
# ggsup
# ggu
# gpsup

abbr --add ghh 'git help'

abbr --add gi 'git init'

abbr --add gignore 'git update-index --assume-unchanged'
abbr --add gignored 'git ls-files -v | grep "^[[:lower:]]"'

abbr --add gk 'gitk --all --branches &!'
abbr --add gke 'gitk --all (git log -g --pretty=%h) &!'

abbr --add gfg 'git ls-files | grep'

# gl: git log
# abbr --add gl 'git log'
# Provide easy copy-paste access to commit IDs.
abbr --add gl --set-cursor=! 'git log --oneline --decorate ! | $EDITOR'
abbr --add glo --set-cursor=! 'git log --oneline --decorate ! | $EDITOR'
abbr --add gls 'git log --stat'
abbr --add glsp 'git log --stat -p'
abbr --add glg 'git log --graph'
abbr --add glgda 'git log --graph --decorate --all'
abbr --add glgm 'git log --graph --max-count=10'
abbr --add glog 'git log --oneline --decorate --graph'
abbr --add gloga 'git log --oneline --decorate --graph --all'
# abbr --add glol
# abbr --add glols
# abbr --add glod
# abbr --add glods
# abbr --add glola

# gm: git merge
abbr --add gm 'git merge'
abbr --add gmom 'git merge origin/(git_main_branch)'
abbr --add gmum 'git merge upstream/(git_main_branch)'
abbr --add gma 'git merge --abort'

# gmt: git mergetool
abbr --add gmt 'git mergetool --no-prompt'
abbr --add gmtvim 'git mergetool --no-prompt --tool=vimdiff'

# gp: git push
# abbr --add gp 'git push'
abbr --add gp 'git push --quiet'
abbr --add gpd 'git push --dry-run'
abbr --add gpf 'git push --force-with-lease'
abbr --add gpf! 'git push --force'
abbr --add gpsu 'git push --set-upstream origin (git_current_branch)'
abbr --add gpt 'git push --tags'
abbr --add gptf 'git push --tags --force-with-lease'
abbr --add gptf! 'git push --tags --force'
abbr --add gpoat 'git push origin --all && git push origin --tags'
abbr --add gpoatf! 'git push origin --all --force-with-lease && git push origin --tags --force-with-lease'
abbr --add gpoatf! 'git push origin --all --force && git push origin --tags --force'
abbr --add gpv 'git push -v'

# gpl: git pull
abbr --add gpl 'git pull'
abbr --add gplo 'git pull origin'
abbr --add gplom 'git pull origin (git_main_branch)'
abbr --add gplu 'git pull upstream'
abbr --add gplum 'git pull upstream (git_main_branch)'

# gr: git remote
abbr --add gr 'git remote -v'
abbr --add gra 'git remote add'
abbr --add grau 'git remote add upstream'
abbr --add grrm 'git remote remove'
abbr --add grmv 'git remote rename'
abbr --add grset 'git remote set-url'
abbr --add gru 'git remote update'
abbr --add grv 'git remote -v'
abbr --add grvv 'git remote -vvv'

# Amend last commit
abbr --add amend 'git commit --amend'

# grb: git rebase
# abbr --add grb 'git rebase'
abbr --add grb 'git rebase -i HEAD~2'
abbr --add grba 'git rebase --abort'
abbr --add grbc 'git rebase --continue'
abbr --add grbd 'git rebase (git_develop_branch)'
abbr --add grbi 'git rebase -i'
abbr --add grbom 'git rebase origin/(git_main_branch)'
abbr --add grbo 'git rebase --onto'
abbr --add grbs 'git rebase --skip'

# grev: git revert
abbr --add grev 'git revert'

# grs: git reset
abbr --add grs 'git reset'
abbr --add grs! 'git reset --hard'
abbr --add grsh 'git reset HEAD'
abbr --add grsh! 'git reset HEAD --hard'
abbr --add grsoh 'git reset origin/(git_current_branch)'
abbr --add grsoh! 'git reset origin/(git_current_branch) --hard'
abbr --add gpristine 'git reset --hard && git clean -dffx'
abbr --add grs- 'git reset --'

# grm: git rm
abbr --add grm 'git rm'
abbr --add grmc 'git rm --cached'

# grst: git restore
abbr --add grst 'git restore'
abbr --add grsts 'git restore --source'
abbr --add grstst 'git restore --staged'

# grt: git return
abbr --add grt 'cd (git rev-parse --show-toplevel || echo .)'

# gs: git status
abbr --add gs 'git status'
abbr --add gss 'git status -s'
abbr --add gsb 'git status -sb'

# gshow: git show
abbr --add gshow 'git show'
abbr --add gshowps 'git show --pretty=short --show-signature'

# gst: git stash
# abbr --add gst 'git stash'
# abbr --add gsta 'git stash apply'
# abbr --add gstc 'git stash clear'
# abbr --add gstd 'git stash drop'
# abbr --add gstl 'git stash list'
# abbr --add gstp 'git stash pop'
# abbr --add gstshow 'git stash show --text'
# abbr --add gstall 'git stash --all'
# abbr --add gsts 'git stash save'

# gsub: git submodule
abbr --add gsub 'git submodule update --init --recursive'
#abbr --add 'git sub' 'git submodule update --init --recursive'

# gsw: git switch
abbr --add gsw 'git switch'
abbr --add gswc 'git switch -c'
abbr --add gswm 'git switch (git_main_branch)'
abbr --add gswd 'git switch (git_develop_branch)'

# gt: git tag
abbr --add gt 'git tag'
abbr --add gts 'git tag -s'
abbr --add gta 'git tag -a'
abbr --add gtas 'git tag -a -s'
# gtl

# gwch: git whatchanged
abbr --add gwch 'git whatchanged -p --abbrev-commit --pretty=medium'

# gwt: git worktree
abbr --add gwt 'git worktree'
abbr --add gwta 'git worktree add'
abbr --add gwtls 'git worktree list'
abbr --add gwtmv 'git worktree move'
abbr --add gwtrm 'git worktree remove'

# gam: git am
abbr --add gam 'git am'
abbr --add gamc 'git am --continue'
abbr --add gams 'git am --skip'
abbr --add gama 'git am --abort'
abbr --add gamscp 'git am --show-current-patch'

# Git fuzzy-finders
#alias gbcopy='git branch | sed "s/^[* ] //" | fzf | wl-copy'
#alias gcof='git checkout $(git branch | fzf | sed "s/^[* ] //")'kl
