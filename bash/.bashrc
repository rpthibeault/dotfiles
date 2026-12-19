# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
if [[ -n "$PS1" ]] ; then

    HISTCONTROL=ignoreboth

    shopt -s histappend

    shopt -s checkwinsize

    # make less more friendly for non-text input files, see lesspipe(1)
    [ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

    # Customize PS1 with Git routines
    GIT_PS1_SHOWDIRTYSTATE=true # Add Git dirty state mark to PS1
    GIT_PS1_SHOWSTASHSTATE=true # Show if something is stashed
    GIT_PS1_SHOWUNTRACKEDFILES=true # Show if there're untracked files

    PS1='$(date +%R) \W$(__git_ps1 " %s") > '

    # enable color support of ls and also add handy aliases
    if [ -x /usr/bin/dircolors ]; then
        test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
        alias ls='ls --color=auto'
        #alias dir='dir --color=auto'
        #alias vdir='vdir --color=auto'

        alias grep='grep --color=auto'
        alias fgrep='fgrep --color=auto'
        alias egrep='egrep --color=auto'
    fi


    # Alias definitions.
    # You may want to put all your additions into a separate file like

    if [ -f ~/.bash_aliases ]; then
        . ~/.bash_aliases
    fi

    # enable programmable completion features 
    if [ -f /etc/bash_completion ] && ! shopt -oq posix; then
        . /etc/bash_completion
    fi

fi # end of 'if [[ -n "$PS1" ]] ; then'

# This is a good place to source rvm v v v (loads RVM into a shell session).
[[ -s "$HOME/.rvm/scripts/rvm" ]] && source "$HOME/.rvm/scripts/rvm"

# Set the EDITOR variable
export EDITOR='vim'

# Set TERM for 256color support (install ncurses-term is a plus)
export TERM='gnome-256color'


