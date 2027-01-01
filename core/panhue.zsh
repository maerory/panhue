# Panhue: colors and titles each Ghostty pane. Load it from the END of ~/.zshrc.
#
#   wname Budget review   your own name for this pane (wname alone clears it)
#   wtheme [NAME]         another theme until the project changes
#   wpin [NAME]           keep one theme in this pane
#   wunpin                follow the project again
#   wtitles               what this project may send for AI titles

[[ -o interactive && -t 1 ]] || return 0
# Ghostty sets TERM_PROGRAM itself; its other variables are inherited by other
# terminals started from it, and tmux or screen would swallow the colors
[[ "$TERM_PROGRAM" == ghostty && -z "$TMUX$STY" ]] || return 0

typeset -g _PANHUE_HOME="${${(%):-%x}:A:h:h}"
[[ -r "$_PANHUE_HOME/settings.zsh" ]] && source "$_PANHUE_HOME/settings.zsh"

# Ghostty's title hooks already run in this shell, so they would still show whole
# commands. Only a new shell can start without them.
if [[ "$functions[_ghostty_preexec]$functions[_ghostty_precmd]" == *']2;'* ]]; then
  print -r -- "Panhue is off in this pane. Open a new window or tab to start it."
  return 0
fi

# Also sees wrappers loaded from other files, which the installer cannot
if (( ! ${+PANHUE_TAKE_OVER_WRAPPERS} )); then
  () {
    local -a found=(${(k)functions[(I)(ghostty_apply_theme|ghostty_reset_theme|_ghostty_title|_gw_precmd|_gw_preexec)]})
    (( ${#found} )) || return 0
    print -r -- "Panhue is off: your shell already sets colors or titles (${(oj:, :)found})."
    print -r -- "Choose one: run panhue install (Homebrew) or ./install (download) with --take-over-wrappers or --keep-wrappers"
    # A reload can bring a wrapper into a pane where Panhue already runs
    autoload -Uz add-zsh-hook
    add-zsh-hook -d precmd _panhue_precmd
    add-zsh-hook -d preexec _panhue_preexec
    (( ! ${+functions[_panhue_syntax_stop]} )) || _panhue_syntax_stop
    return 1
  } || return 0
fi

# Your own aliases (cat, ls, ...) must not rewrite the functions defined below
typeset -g _panhue_aliases=0
[[ -o aliases ]] && _panhue_aliases=1
setopt no_aliases

# An undo can remove these while a shell is still starting; then nothing loads,
# so all of them are read before a command is defined or private settings run
source "$_PANHUE_HOME/core/themes.zsh" && source "$_PANHUE_HOME/core/rules.zsh" &&
  source "$_PANHUE_HOME/core/ai.zsh" &&
  _panhue_load_rules "$_PANHUE_HOME/rules/defaults.rules" || {
  (( _panhue_aliases )) && setopt aliases
  return 0
}

_panhue_title() {
  emulate -L zsh
  local place="${_panhue_name:-${(%):-%1~}}" class=$_panhue_class
  [[ "$1" == idle && -n "$class" ]] && class="last: $class"
  local action=$_panhue_action
  [[ "$1" == idle && -n "$_panhue_ai_text" ]] && action=$_panhue_ai_text
  local -a parts=("$_panhue_start" "${place[1,40]}" $class $action)
  local text="${(j: · :)parts}"
  print -rn -- $'\e]2;'"${text//[[:cntrl:]]/ }"$'\a'
}

# The color this pane returns to: a pin, else the project or random theme
_panhue_restore() {
  _panhue_apply "${_panhue_pin:-$_panhue_base}"
}

_panhue_follow_project() {
  _panhue_find_root
  local root=$REPLY
  typeset -g _panhue_here=$root
  [[ -n "$root" && "$root" != "$_panhue_root" ]] || return 1
  _panhue_project_theme "$root" || return 1
  _panhue_root=$root
  _panhue_base=$REPLY
}

_panhue_preexec() {
  emulate -L zsh
  local typed=${${(z)1}[1]}
  _panhue_describe "${3:-$1}" "$typed"
  _panhue_ran=1
  local class=${reply[1]} label=${reply[2]} name=${reply[3]}
  (( reply[4] )) && _panhue_ai_local
  # Commands such as cd or clear keep the previous last action in the title
  [[ -n "$label" ]] || return 0
  _panhue_class=${(U)class}
  _panhue_action=$label
  _panhue_ai_action "$name"
  case "$class" in
    remote)  _panhue_role 'Toy Chest' ;;
    serving) _panhue_role 'Gruvbox Dark' ;;
    agent)   _panhue_role 'Rose Pine Dawn' ;;
  esac
  _panhue_title running
}

_panhue_precmd() {
  emulate -L zsh
  local -i changed=0
  _panhue_follow_project && changed=1
  if (( _panhue_ran || changed )); then _panhue_restore; fi
  _panhue_ran=0
  _panhue_ai_prompt
  _panhue_title idle
}

wname() {
  typeset -g _panhue_name="$*"
}

wtheme() {
  emulate -L zsh
  local name="$*"
  if [[ -z "$name" ]]; then
    _panhue_random_theme || { print -u2 -r -- "Panhue found no themes."; return 1 }
    name=$REPLY
  elif ! _panhue_load_theme "$name"; then
    print -u2 -r -- "No theme called \"$name\". See the names with: ghostty +list-themes"
    return 1
  fi
  _panhue_pin="" _panhue_base=$name
  _panhue_restore
  print -r -- "Theme: $name"
}

wpin() {
  emulate -L zsh
  local name="${*:-${_panhue_pin:-$_panhue_base}}"
  if ! _panhue_load_theme "$name"; then
    print -u2 -r -- "No theme called \"$name\". See the names with: ghostty +list-themes"
    return 1
  fi
  _panhue_pin=$name
  _panhue_restore
  print -r -- "Pinned: $name (undo with wunpin)"
}

wunpin() {
  _panhue_pin=""
  _panhue_restore
  print -r -- "Theme: $_panhue_base"
}

# Lets private wrappers keep their side effects while Panhue owns colors and titles.
# It only redefines these names in the running shell; your files are not changed.
_panhue_take_over_wrappers() {
  ghostty_apply_theme() { return 0 }
  ghostty_reset_theme() { return 0 }
  _ghostty_title() { return 0 }
  add-zsh-hook -d precmd _gw_precmd
  add-zsh-hook -d preexec _gw_preexec
}

() {
  emulate -L zsh
  # A reload after the line was removed must find syntax colors off
  unset PANHUE_SYNTAX_COLORS
  [[ -r "$HOME/.config/panhue/config.zsh" ]] && source "$HOME/.config/panhue/config.zsh"
  autoload -Uz add-zsh-hook

  (( ${PANHUE_TAKE_OVER_WRAPPERS:-0} )) && _panhue_take_over_wrappers

  # Ghostty's own title hooks run after ours and would overwrite every title.
  # They are set up at the first prompt, so dropping the feature here is enough.
  if [[ -n "$GHOSTTY_SHELL_FEATURES" ]]; then
    local -a features=(${(s:,:)GHOSTTY_SHELL_FEATURES})
    GHOSTTY_SHELL_FEATURES=${(j:,:)${features:#title}}
  fi
  typeset -g DISABLE_AUTO_TITLE=true   # the same, for Oh My Zsh

  _panhue_syntax_start

  # A second "source ~/.zshrc" keeps this pane's start time, theme and pin
  if (( ! ${+_panhue_start} )); then
    zmodload zsh/datetime
    typeset -g _panhue_start _panhue_name="" _panhue_base="" _panhue_pin="" _panhue_root=""
    typeset -g _panhue_class="" _panhue_action=""
    typeset -gi _panhue_ran=0
    _panhue_ai_start
    strftime -s _panhue_start "${PANHUE_DATE_FORMAT:-%a %b %-d %-I:%M %p}" $EPOCHSECONDS
    if ! _panhue_follow_project; then
      _panhue_random_theme && _panhue_base=$REPLY
    fi
  fi
  _panhue_restore

  add-zsh-hook precmd _panhue_precmd
  add-zsh-hook preexec _panhue_preexec
}

(( _panhue_aliases )) && setopt aliases
return 0
