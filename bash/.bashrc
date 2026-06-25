#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
# this is the default one that is been currently removed.
#PS1='[\u@\h \W]\$ '

# Anime-style prompt: cyan directory [dir] with orange arrow ❯
# PS1='\[\e[38;5;117m\][\W] \[\e[38;5;215m\]❯\[\e[0m\] '
# Initialize Starship prompt
eval "$(starship init bash)"

# for the smooth rendering of the vscode.
export PATH="$HOME/.local/bin:$PATH"

#for opening the current books that i need to read.
for file in "$HOME/.config/shell/"*.sh; do
  source "$file"
done

# exports
export PATH="$HOME/.npm-global/bin:$PATH"
eval "$(zoxide init bash)"
