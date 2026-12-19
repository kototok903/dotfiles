export PATH="$HOME/.local/bin:$PATH"

# Completions
autoload -Uz compinit && compinit

# Plugins
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Aliases
alias ll='ls -laFh'
alias la='ls -AF'

alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gd='git diff'
alias gl='git log'
alias gco='git checkout'
alias gsw='git switch'

alias zshrc='open -e ~/dotfiles/zsh/.zshrc'
alias reload='source ~/.zshrc'

alias brew-clean='brew update && brew upgrade && brew autoremove && brew cleanup -s'
alias brewsize='du -sh $(brew --cellar)/* | sort -h'
alias appsize='du -sh /Applications/*.app | sort -h'

# Prompt
eval "$(starship init zsh)"

# Transient prompt for Starship
# (after Enter, collapses the prompt to just ❯ line)
# (may break plugins that use zle-line-init)
zle-line-init() {
  emulate -L zsh
  [[ $CONTEXT == start ]] || return 0

  # Let the user edit the command line
  while true; do
    zle .recursive-edit
    local -i ret=$?
    [[ $ret == 0 && $KEYS == $'\4' ]] || break   # Ctrl-D on empty line
    [[ -o ignore_eof ]] || exit 0
  done

  # Redraw the finished prompt in its short form
  local saved_prompt=$PROMPT saved_rprompt=$RPROMPT
  local transient='$(starship module character --status="${STARSHIP_CMD_STATUS:-}")'
  # Swap only Starship's part, keeping markers that VS Code wrap around the prompt
  PROMPT=${PROMPT/\$\(*starship*prompt*\)/$transient}
  [[ $PROMPT == $saved_prompt ]] && PROMPT=$transient
  RPROMPT=''
  zle .reset-prompt
  PROMPT=$saved_prompt RPROMPT=$saved_rprompt

  if (( ret )); then
    zle .send-break    # Ctrl-C
  else
    zle .accept-line   # Enter
  fi
  return ret
}
zle -N zle-line-init

# Local stuff
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local