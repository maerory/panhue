# Optional AI titles. Nothing is sent until a service is connected and a Git
# project is allowed for that connection, and only that project's label, a branch
# label the person chose and known command names ever leave the shell.

typeset -g _PANHUE_AI_PYTHON=/usr/bin/python3
typeset -g _PANHUE_AI_WORKER="$_PANHUE_HOME/ai/panhue_ai.py"
typeset -g _PANHUE_AI_CONNECTION="$HOME/.config/panhue/ai.json"
typeset -g _PANHUE_AI_PROJECTS="$HOME/.config/panhue/ai-projects"
# Panes and the helper change the list of projects only while holding this
typeset -g _PANHUE_AI_LOCK="$HOME/.local/state/panhue/ai-projects.lock"

# A command's own name can give away a client or a system, so only these are ever sent
typeset -g _PANHUE_AI_SENDABLE=' git npm pnpm yarn bun cargo go make docker kubectl gcloud brew uv gh terraform python python3 node pytest jest vitest vim nvim ls grep rg curl ssh '

_panhue_ai_start() {
  # project is the last checkout this pane was in; leaving Git and coming back is no move
  typeset -g _panhue_ai_here="" _panhue_ai_project="" _panhue_ai_text=""
  # What was allowed when actions were gathered, a request left and a title was shown
  typeset -g _panhue_ai_gathered="" _panhue_ai_sent="" _panhue_ai_shown=""
  typeset -ga _panhue_ai_actions=()
  # gen changes whenever a reply asked for earlier would no longer describe this pane
  typeset -gi _panhue_ai_gen=0 _panhue_ai_sent_gen=0 _panhue_ai_new=0 _panhue_ai_moved=0
  typeset -gi _panhue_ai_fd=0 _panhue_ai_last=-60 _panhue_ai_claude=0 _panhue_ai_started=0
}

# Sets REPLY to the branch of a checkout, read from its files without running Git.
# Only regular files are read: anything else there could hold up the prompt.
_panhue_ai_branch() {
  emulate -L zsh
  local git="$1/.git" head=""
  REPLY=""
  if [[ -f "$git" ]]; then
    git="$(<$git)"
    git=${git#gitdir: }
    [[ "$git" == /* ]] || git="$1/$git"
  fi
  [[ -f "$git/HEAD" ]] && { head="$(<$git/HEAD)" } 2>/dev/null
  [[ "$head" == 'ref: refs/heads/'* ]] && REPLY=${head#ref: refs/heads/}
  return 0
}

# Sets reply to the connection's id, service and address; fails when not connected
_panhue_ai_connection() {
  emulate -L zsh
  setopt extended_glob
  local content key
  reply=()
  [[ -f "$_PANHUE_AI_CONNECTION" ]] || return 1
  { content="$(<$_PANHUE_AI_CONNECTION)" } 2>/dev/null
  for key in id provider; do
    [[ "$content" == (#b)*\"$key\":\ \"([^\"]##)\"* ]] || return 1
    reply+=("$match[1]")
  done
  # ChatGPT's address has a name of its own, which panes of 0.1.0 do not look for
  [[ "$content" == (#b)*\"(address|destination)\":\ \"([^\"]##)\"* ]] || return 1
  reply+=("$match[2]")
}

# For a checkout the connection may hear about, sets reply to the project label, the
# branch label and the permission: connection id and the saved lines that allow it
_panhue_ai_allowed() {
  emulate -L zsh
  local root=$1 line content="" project="" branch="" current id pline="" bline=""
  local -a fields
  [[ -n "$root" && -f "$_PANHUE_AI_PROJECTS" ]] && _panhue_ai_connection || { reply=(); return 1 }
  id=${reply[1]}
  reply=()
  { content="$(<$_PANHUE_AI_PROJECTS)" } 2>/dev/null
  _panhue_ai_branch "$root"
  current=$REPLY
  for line in ${(f)content}; do
    fields=("${(@ps:\t:)line}")
    [[ "${fields[2]}" == ${(qqqq)root} ]] || continue
    case "${fields[1]}" in
      project) [[ "${fields[4]}" == "$id" ]] && project=${fields[3]} pline=$line ;;
      branch)  [[ "${fields[5]}" == "$id" && "${fields[3]}" == ${(qqqq)current} ]] &&
                 branch=${fields[4]} bline=$line ;;
    esac
  done
  [[ -n "$project" ]] || return 1
  reply=("$project" "$branch" "$id"$'\n'"$pline"$'\n'"$bline")
}

# A pane that has run Claude Code may hold its work, so it stays local for good
_panhue_ai_local() {
  (( _panhue_ai_gen++ ))
  _panhue_ai_claude=1 _panhue_ai_new=0 _panhue_ai_text=""
  _panhue_ai_actions=()
}

# Called for every command that changes the title, with its name if it may be sent
_panhue_ai_action() {
  emulate -L zsh
  local label=$1
  (( _panhue_ai_gen++ ))
  _panhue_ai_text=""
  (( ! _panhue_ai_claude )) || return 0
  # These point Git at another checkout than the folder the pane is in
  (( ! ${+GIT_DIR} && ! ${+GIT_WORK_TREE} && ! ${+GIT_COMMON_DIR} )) || return 0
  [[ -n "$label" && "$_PANHUE_AI_SENDABLE" == *" ${label%% *} "* ]] &&
    _panhue_ai_allowed "$_panhue_ai_here" || return 0
  if [[ "${reply[3]}" != "$_panhue_ai_gathered" ]]; then
    _panhue_ai_gathered=${reply[3]}
    _panhue_ai_actions=()
    _panhue_ai_new=0
  fi
  _panhue_ai_actions+=("$label")
  (( ${#_panhue_ai_actions} <= 5 )) || shift _panhue_ai_actions
  (( _panhue_ai_new++ ))
}

_panhue_ai_prompt() {
  emulate -L zsh
  zmodload zsh/datetime
  if [[ ! -f "$_PANHUE_AI_CONNECTION" ]]; then
    # As a new pane once connected: where it is then is not a move
    _panhue_ai_started=0 _panhue_ai_here="" _panhue_ai_project="" _panhue_ai_text=""
    _panhue_ai_actions=()
    _panhue_ai_new=0 _panhue_ai_moved=0
    return 0
  fi
  local root=$_panhue_here
  if [[ "$root" != "$_panhue_ai_here" ]]; then
    (( _panhue_ai_gen++ ))
    _panhue_ai_here=$root _panhue_ai_text=""
    _panhue_ai_actions=()
    _panhue_ai_new=0
    # Where a shell opens is not a move, so opening a pane sends nothing
    _panhue_ai_moved=0
    if [[ -n "$root" ]]; then
      # A move made before the project was allowed is not sent once it is
      [[ "$root" != "$_panhue_ai_project" ]] && (( _panhue_ai_started )) && _panhue_ai_allowed "$root" &&
        _panhue_ai_moved=1
      _panhue_ai_project=$root
    fi
  fi
  _panhue_ai_started=1
  local permit=""
  _panhue_ai_allowed "$root" && permit=${reply[3]}
  [[ "$permit" == "$_panhue_ai_shown" ]] || _panhue_ai_text=""
  if (( ${#_panhue_ai_actions} )) && [[ "$permit" != "$_panhue_ai_gathered" ]]; then
    _panhue_ai_actions=()
    _panhue_ai_new=0
  fi
  [[ -n "$permit" ]] || return 0
  (( ! _panhue_ai_claude && ! _panhue_ai_fd && (_panhue_ai_moved || _panhue_ai_new >= 5) )) || return 0
  (( EPOCHSECONDS - _panhue_ai_last >= 60 )) || return 0
  _panhue_ai_send "$permit"
}

_panhue_ai_send() {
  [[ -x "$_PANHUE_AI_PYTHON" && -r "$_PANHUE_AI_WORKER" ]] || return 0
  local fd
  exec {fd}< <(print -rl -- "$1" "${(@)_panhue_ai_actions}" |
               "$_PANHUE_AI_PYTHON" -I -B "$_PANHUE_AI_WORKER" title 2>/dev/null)
  _panhue_ai_fd=$fd
  _panhue_ai_sent=$1
  _panhue_ai_sent_gen=$_panhue_ai_gen
  _panhue_ai_last=$EPOCHSECONDS _panhue_ai_new=0 _panhue_ai_moved=0
  # zsh runs this only while it waits at its prompt, never over a running command
  zle -F $fd _panhue_ai_receive
}

_panhue_ai_receive() {
  local fd=$1 text=""
  IFS= read -r -u $fd text
  zle -F $fd
  exec {fd}<&-
  _panhue_ai_fd=0
  [[ -n "$text" ]] && (( _panhue_ai_sent_gen == _panhue_ai_gen )) || return 0
  _panhue_ai_allowed "$_panhue_ai_here" && [[ "${reply[3]}" == "$_panhue_ai_sent" ]] || return 0
  _panhue_ai_text=$text
  _panhue_ai_shown=$_panhue_ai_sent
  _panhue_title idle
}

# wtitles [allow [LABEL] | branch LABEL | forbid]: what this checkout may send
wtitles() {
  emulate -L zsh
  setopt extended_glob
  local command=$1
  (( $# )) && shift
  local label="$*"
  label=${label//[[:cntrl:]]/ }
  label=${label[1,40]}
  _panhue_find_root
  local root=$REPLY branch="" id="" service="" address="" answer=""
  if _panhue_ai_connection; then
    id=${reply[1]} service=${reply[2]} address=${reply[3]}
  fi
  if [[ -z "$command" ]]; then
    local note=""
    # The helper words what a ChatGPT connection needs, which may be why there is no address
    if [[ -f "$_PANHUE_AI_CONNECTION" && ( -z "$id" || "$service" == chatgpt ) ]]; then
      note="$("$_PANHUE_AI_PYTHON" -I -B "$_PANHUE_AI_WORKER" note 2>/dev/null)"
    fi
    if [[ -z "$id" && -n "$note" ]]; then
      print -r -- "$note"
      return 0
    elif [[ -z "$id" ]]; then
      print -r -- "AI titles are not connected. Run the installer with --connect."
    elif _panhue_ai_allowed "$root"; then
      print -r -- "This project sends to $address ($service): project \"${reply[1]}\"${reply[2]:+, branch \"${reply[2]}\"}, and up to five command names."
    else
      print -r -- "This folder sends nothing. Allow this project with: wtitles allow"
    fi
    [[ -z "$note" ]] || print -r -- "$note"
    return 0
  fi
  [[ "$command" == (allow|branch|forbid) ]] || { print -u2 -r -- "Use: wtitles, wtitles allow [LABEL], wtitles branch LABEL or wtitles forbid"; return 1 }
  [[ -n "$root" ]] || { print -u2 -r -- "Only a Git project can be allowed, and this folder is not in one."; return 1 }
  if [[ "$command" != forbid ]]; then
    [[ -n "$id" ]] || { print -u2 -r -- "Connect a service first: run the installer with --connect."; return 1 }
    if [[ "$command" == branch ]]; then
      _panhue_ai_branch "$root"
      branch=$REPLY
      [[ -n "$branch" && -n "$label" ]] || { print -u2 -r -- "Use: wtitles branch LABEL, on a branch."; return 1 }
    fi
    label=${${label:-${root:t}}//[[:cntrl:]]/ }
    print -r -- "Panhue would send to $address ($service):"
    if [[ "$command" == allow ]]; then
      print -r -- "  project \"$label\", and up to five command names such as \"git status\""
    else
      print -r -- "  branch \"$label\", with what this project already sends"
    fi
    print -r -- "It sends these on its own, in the background, while you work."
    [[ "$service" != chatgpt ]] || print -r -- "Each request uses your ChatGPT plan."
    read -r "answer?Allow this? [y/N] "
    [[ "$answer" == [yY]* ]] || { print -r -- "Nothing changed."; return 1 }
  fi

  zmodload zsh/system zsh/datetime
  local lock line content=""
  (umask 077; command mkdir -p "${_PANHUE_AI_LOCK:h}" "${_PANHUE_AI_PROJECTS:h}" && : >>| "$_PANHUE_AI_LOCK") &&
    zsystem flock -t 20 -f lock "$_PANHUE_AI_LOCK" || { print -u2 -r -- "Could not save that."; return 1 }
  {
    [[ -f "$_PANHUE_AI_PROJECTS" ]] && content="$(<$_PANHUE_AI_PROJECTS)"
    local -a lines=(${(f)content}) kept=() fields
    for line in $lines; do
      fields=("${(@ps:\t:)line}")
      if [[ "${fields[2]}" == ${(qqqq)root} ]]; then
        [[ "$command" == forbid ]] && continue
        [[ "$command" == allow && "${fields[1]}" == project ]] && continue
        [[ "$command" == branch && "${fields[1]}" == branch && "${fields[3]}" == ${(qqqq)branch} ]] && continue
      fi
      kept+=("$line")
    done
    case "$command" in
      # The time makes a permission given again differ from the one taken back
      allow)  kept+=("project"$'\t'"${(qqqq)root}"$'\t'"$label"$'\t'"$id"$'\t'"$EPOCHREALTIME") ;;
      branch) kept+=("branch"$'\t'"${(qqqq)root}"$'\t'"${(qqqq)branch}"$'\t'"$label"$'\t'"$id") ;;
    esac
    local next="$_PANHUE_AI_PROJECTS.$$"
    (umask 077; print -rl -- $kept >| "$next") && command mv -f "$next" "$_PANHUE_AI_PROJECTS" ||
      { print -u2 -r -- "Could not save that."; return 1 }
  } always {
    zsystem flock -u $lock
  }
  # A change in what may be sent also drops what was gathered under the old choice
  (( _panhue_ai_gen++ ))
  _panhue_ai_text="" _panhue_ai_new=0
  _panhue_ai_actions=()
  case "$command" in
    allow)  print -r -- "Allowed. Stop with: wtitles forbid" ;;
    branch) print -r -- "This branch is now sent as \"$label\"." ;;
    forbid) print -r -- "This project sends nothing now." ;;
  esac
}
