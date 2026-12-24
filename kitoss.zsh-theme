# kitoss.zsh-theme
#
# oh-my-zsh theme based on agnoster, with the bira layout:
#   - two-line prompt (╭─ / ╰─)
#   - no status segment on the left (✘ error, ⚡ root, ⚙ background jobs)
#   - exit code shown on the right, in red, only on error
#
# Requires oh-my-zsh (provides agnoster) and a Powerline / Nerd Font.

source "$ZSH/themes/agnoster.zsh-theme"

# Segments, left to right. Segments missing from the installed agnoster are skipped.
(( $+KITOSS_SEGMENTS )) || KITOSS_SEGMENTS=(virtualenv aws terraform context dir git bzr hg)

# Git segment color: red = uncommitted changes, yellow = commits not pushed
# (or no upstream), green = in sync with upstream.
# Colors are set here instead of wrapping prompt_git: copying that function
# corrupts its multibyte characters (the staged marker ✚ becomes garbage).
AGNOSTER_GIT_DIRTY_BG=red

kitoss_git_color() {
  AGNOSTER_GIT_CLEAN_BG=green
  if ! command git rev-parse -q --verify '@{upstream}' &>/dev/null \
     || [[ -n $(command git rev-list -1 '@{upstream}..HEAD' 2>/dev/null) ]]; then
    AGNOSTER_GIT_CLEAN_BG=yellow
  fi
}

build_prompt() {
  RETVAL=$?
  local segment
  for segment in $KITOSS_SEGMENTS; do
    [[ $segment == git ]] && kitoss_git_color
    (( $+functions[prompt_$segment] )) && prompt_$segment
  done
  prompt_end
}

PROMPT='╭─%{%f%b%k%}$(build_prompt)
╰─%B%(!.#.$)%b '
RPROMPT='%B%(?..%F{red}%? ↵%f)%b'
