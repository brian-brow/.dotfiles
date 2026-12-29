export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# --- History ---
HISTFILE=~/.zsh_history
HISTSIZE=32768
SAVEHIST=32768
setopt append_history inc_append_history hist_ignore_dups hist_ignore_space

# --- Keys ---
bindkey -e
bindkey '^[[1;5C' forward-word         # Ctrl+Right
bindkey '^[[1;5D' backward-word        # Ctrl+Left
bindkey '^[[H' beginning-of-line       # Home
bindkey '^[[F' end-of-line             # End
bindkey '^[[3~' delete-char            # Delete
bindkey '^[[3;5~' kill-word            # Ctrl+Delete
bindkey '^H' backward-kill-word        # Ctrl+Backspace
# Stop word motions at / so Ctrl+arrow walks path components, like bash
WORDCHARS=${WORDCHARS//\/}

# Up/Down search history for what you've typed so far
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# --- ls: eza with colours and Nerd Font icons ---
eval "$(dircolors -b)"   # sets LS_COLORS (also used by completion colours below)
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -lh --group-directories-first --icons=auto --git'
  alias la='eza -lah --group-directories-first --icons=auto --git'
  alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
fi

# --- Completion ---
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zmodload zsh/complist
bindkey -M menuselect '^[[Z' reverse-menu-complete
setopt mark_dirs  # trailing / on completed directories
autoload -Uz bashcompinit && bashcompinit

# Prompt: starship, with a transient prompt that collapses past prompts to the folder name
if [[ $TERM != dumb ]] && (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi
if (( $+commands[fzf] )) && fzf_init=$(fzf --zsh 2>/dev/null); then
  eval "$fzf_init"
fi
unset fzf_init

_transient_prompt() {
  local saved=$PROMPT
  PROMPT='%F{8}%1~%f %F{cyan}❯%f '
  zle .reset-prompt
  PROMPT=$saved
}

zle -N zle-line-finish _transient_prompt

