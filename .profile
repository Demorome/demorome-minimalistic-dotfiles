export ENV=~/.env
export PATH=~/bin/$(hostname):~/bin/$(uname -m):~/bin:$PATH

export EDITOR=kak
export BROWSER=w3m
export LANG=en_US.UTF-8
export HISTSIZE=1048576

export TODO="$HOME/todo"
export NOTES="$HOME/notes"
export JOURNAL="$HOME/journal"

# Standardize user directories for programs.
# This helps avoid polluting $HOME, expecially for configs.
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_PICTURES_DIR="$HOME/pic"

# Some programs need to be told where stuff should go.
export W3M_DIR="$XDG_CONFIG_HOME/w3m"
export WGETRC="$XDG_CONFIG_HOME/wgetrc"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export GNUPGHOME="$XDG_DATA_HOME/gnupg"

# Auto-launch the Window Manager in TTY #1
if [ "$(tty)" = "/dev/tty1" ]; then
	exec sway-run.sh
fi
