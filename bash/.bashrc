# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
if [[ -n "$PS1" ]] ; then
    # Customize PS1 with Git routines
    GIT_PS1_SHOWDIRTYSTATE=true # Add Git dirty state mark to PS1
    GIT_PS1_SHOWSTASHSTATE=true # Show if something is stashed
    GIT_PS1_SHOWUNTRACKEDFILES=true # Show if there're untracked files

    __prompt_path() {
        local common_dir git_dir toplevel prefix wt_name project rel
        if common_dir=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null); then
            git_dir=$(git rev-parse --path-format=absolute --git-dir 2>/dev/null)
            toplevel=$(git rev-parse --show-toplevel 2>/dev/null)
            prefix=$(git rev-parse --show-prefix 2>/dev/null)
            prefix=${prefix%/}
            # Bare-repo worktree layout: .../linux/.bare (or .../linux/.bare/worktrees/<name>)
            if [[ "$common_dir" == */.bare ]]; then
                project=$(basename "$(dirname "$common_dir")")
                wt_name=$(basename "$toplevel")

                if [[ "$git_dir" == "$common_dir" ]]; then
                    # Inside .bare itself
                    printf '%s' "$project/.bare${prefix:+/$prefix}"
                elif [[ "$wt_name" == "$project" ]]; then
                    # Primary checkout if named same as project
                    printf '%s' "$project${prefix:+/$prefix}"
                else
                    printf 'wt:%s%s' "$wt_name" "${prefix:+/$prefix}"
                fi
                return
            fi
            # Standard git repo (or linked worktree off a non-.bare repo)
            project=$(basename "$toplevel")
            if [[ "$git_dir" != "$common_dir" ]]; then
                wt_name=$(basename "$toplevel")
                printf 'wt:%s%s' "$wt_name" "${prefix:+/$prefix}"
            else
                printf '%s%s' "$project" "${prefix:+/$prefix}"
            fi
            return
        fi
        # Outside any git repo: full path with ~ contraction
        local p="${PWD/#$HOME/~}"
        printf '%s' "$p"
    }

    __build_ps1() {
        local rc=$?
        local time_str path_str git_str
        time_str=$(date +%R)
        
        if git rev-parse --git-common-dir >/dev/null 2>&1; then
            path_str=$(__prompt_path)
        else
            path_str='\w'
        fi

        if declare -F __git_ps1 >/dev/null 2>&1; then
            git_str=$(__git_ps1 ' %s')
        else
            git_str=""
        fi

        PS1="${time_str} ${path_str}${git_str} > "
        return "$rc"
    }

    PROMPT_COMMAND='__build_ps1'

    HISTCONTROL=ignoreboth

    shopt -s histappend

    shopt -s checkwinsize

    # make less more friendly for non-text input files, see lesspipe(1)
    [ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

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


