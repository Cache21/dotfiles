# If not running interactively, don't do anything (leave this at the top of this file)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source ~/.local/share/omarchy/default/bash/rc

# Add your own exports, aliases, and functions here.
#
# Make an alias for invoking commands you use constantly
# alias p='python'

export RANGER_LOAD_DEFAULT_RC=false

# Navegación rápida
alias ll='ls -lah --color=auto'
alias la='ls -la --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
mkcd() { mkdir -p "$1" && cd "$1"; }

# Herramientas con color
alias grep='grep --color=auto'
alias diff='diff --color=auto'

# Editor por defecto
export EDITOR=nvim
export VISUAL=nvim

# Historial persistente entre sesiones
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTCONTROL=ignoredups:erasedups
shopt -s histappend
PROMPT_COMMAND="history -a; $PROMPT_COMMAND"

. "$HOME/.local/share/../bin/env"
