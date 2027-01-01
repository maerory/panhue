# Decides what a command line is (remote, serving, agent) and how to name it safely.
# Nothing here evaluates or reruns the command.

typeset -ga _panhue_rules

# The only words a title may show after a command, keyed by everything before them,
# so an argument that happens to look like a verb is never shown
typeset -gA _PANHUE_SUBCOMMANDS
_PANHUE_SUBCOMMANDS=(
  git            'status pull push commit diff log show checkout switch merge rebase fetch clone add branch'
  npm            'run dev build test start install lint'
  'npm run'      'dev build test start lint'
  pnpm           'run dev build test start install lint'
  'pnpm run'     'dev build test start lint'
  yarn           'run dev build test start install lint'
  'yarn run'     'dev build test start lint'
  bun            'run dev build test start install lint'
  'bun run'      'dev build test start lint'
  cargo          'build test run check'
  go             'build test run'
  make           'build test dev clean install run'
  docker         'build run compose up down ps logs'
  'docker compose' 'build run up down ps logs'
  kubectl        'get logs describe apply port-forward exec'
  gcloud         'compute beta auth'
  'gcloud compute' 'start-iap-tunnel ssh'
  'gcloud beta'  'compute'
  'gcloud beta compute' 'start-iap-tunnel ssh'
  brew           'install update upgrade'
  uv             'run sync'
  gh             'pr issue repo'
  terraform      'init plan apply'
)

# Commands that say nothing about what a pane is for
typeset -g _PANHUE_QUIET=' cd clear exit logout fg bg jobs history pushd popd reset wname wtheme wpin wunpin wtitles '

_panhue_load_rules() {
  emulate -L zsh
  _panhue_rules=()
  local file line content
  local -a words
  # First match wins, so the private file comes first
  for file in "$HOME/.config/panhue/rules" "$1"; do
    if ! { content="$(<$file)" } 2>/dev/null; then
      [[ "$file" != "$1" ]] || return 1
      continue
    fi
    for line in "${(@f)content}"; do
      words=(${=line})
      [[ "${words[1]}" == (remote|serving|agent) && ${#words} -ge 2 ]] || continue
      _panhue_rules+=("${(j: :)words}")
    done
  done
  return 0
}

# Removes assignments and wrappers like env, sudo or command from the front of reply.
# REPLY is the text env -S was given to split into a command, if any.
_panhue_strip_prefixes() {
  emulate -L zsh
  setopt extended_glob
  local -a words=("$@")
  REPLY=""
  while (( ${#words} )); do
    case "${words[1]}" in
      [A-Za-z_][A-Za-z0-9_]#(|+)=*|'!'|-|noglob|nocorrect|builtin|nohup|time) shift words ;;
      command|exec)
        shift words
        while [[ "${words[1]}" == -* ]]; do
          # "command -v name" only looks the name up
          [[ "${words[1]}" == -[vV]* ]] && { reply=(); return }
          shift words
        done ;;
      env)
        shift words
        while (( ${#words} )); do
          case "${words[1]}" in
            -[iv0]#S*|--split-string(|=*))
              REPLY=${words[1]##(-[iv0]#S|--split-string(=|))}
              shift words
              if [[ -z "$REPLY" ]] && (( ${#words} )); then REPLY=${words[1]}; shift words; fi ;;
            -u|-C|--unset|--chdir) shift words; (( ${#words} )) && shift words ;;
            --) shift words; break ;;
            -*) shift words ;;
            [A-Za-z_][A-Za-z0-9_]#=*) shift words ;;
            *) break ;;
          esac
        done ;;
      sudo|caffeinate)
        local takes='-[ughpCrtUw]'
        [[ "${words[1]}" == caffeinate ]] && takes='-[tw]'
        shift words
        while [[ "${words[1]}" == -* ]]; do
          if [[ "${words[1]}" == ${~takes} ]]; then shift words; fi
          (( ${#words} )) && shift words
        done ;;
      *) break ;;
    esac
  done
  reply=("${words[@]}")
}

# Sets REPLY to remote, serving, agent or nothing for one ssh command
_panhue_classify_ssh() {
  emulate -L zsh
  local -a args=("$@")
  local dest="" word flags flag
  local -i i=1 no_shell=0 forwards=0 options=1
  REPLY=""
  while (( i <= ${#args} )); do
    word=${args[i]}
    if (( options )) && [[ "$word" == -- ]]; then
      options=0
    elif (( options )) && [[ "$word" == -?* ]]; then
      flags=${word#-}
      while [[ -n "$flags" ]]; do
        flag=${flags[1]} flags=${flags[2,-1]}
        case "$flag" in
          G|V|Q) return 0 ;;
          N) no_shell=1 ;;
          [LRD]) forwards=1 ;;
        esac
        if [[ "$flag" == [BbcDEeFIiJLlmOoPpQRSWw] ]]; then
          [[ -z "$flags" ]] && (( i++ ))
          flags=""
        fi
      done
    elif [[ -z "$dest" ]]; then
      dest=$word
    else
      break
    fi
    (( i++ ))
  done
  [[ -n "$dest" ]] || return 0
  if (( no_shell && forwards )); then REPLY=serving; return 0; fi
  if [[ "$dest" == ssh://* ]]; then dest=${${dest#ssh://}%%/*}; dest=${dest%:<->}; fi
  dest=${(L)dest##*@}
  local rule
  local -a parts
  for rule in $_panhue_rules; do
    parts=(${=rule})
    [[ "${parts[2]}" == ssh && ${#parts} == 3 ]] || continue
    if [[ "$dest" == ${~${(L)parts[3]}} ]]; then REPLY=${parts[1]}; return 0; fi
  done
}

# Sets REPLY to the class of a command whose prefixes are already removed
_panhue_classify() {
  emulate -L zsh
  setopt extended_glob
  local -a words=("$@") parts plain
  REPLY=""
  (( ${#words} )) || return 0
  words[1]=${words[1]:t}
  if [[ "${words[1]}" == ssh ]]; then
    _panhue_classify_ssh "${(@)words[2,-1]}"
    return 0
  fi
  local -i i=1
  while (( i <= ${#words} )); do
    # Only options these tools accept before their verbs; no other word is skipped
    if [[ "${words[1]}" == gcloud && "${words[i]}" == --(project|account|configuration|verbosity)(|=*) ]] ||
       [[ "${words[1]}" == kubectl && "${words[i]}" == (-n|--(namespace|context|kubeconfig)(|=*)) ]]; then
      [[ "${words[i]}" == *=* ]] || (( i++ ))
    else
      plain+=("${words[i]}")
    fi
    (( i++ ))
  done
  local rule
  for rule in $_panhue_rules; do
    parts=(${=rule})
    (( ${#plain} >= ${#parts} - 1 )) || continue
    # Word by word: one quoted argument must not match two rule words
    for (( i = 2; i <= ${#parts}; i++ )); do
      [[ "${plain[i-1]}" == "${parts[i]}" ]] || continue 2
    done
    REPLY=${parts[1]}
    return 0
  done
}

# Sets REPLY to a title-safe name: a known command plus allowlisted words only
_panhue_label() {
  emulate -L zsh
  setopt extended_glob
  local typed=$1; shift
  local -a words=("$@")
  local first=${words[1]} name=${words[1]:t}
  REPLY=""
  [[ -n "$first" ]] || return 0
  [[ "$first" != */* && -o autocd && -d "$first" ]] && return 0
  # Anything that is not a real command may be a pasted password, so it is never shown
  if ! { (( ${+commands[$name]} || ${+functions[$name]} || ${+builtins[$name]} )) ||
         [[ "$first" == */* && -f "$first" && -x "$first" ]] } ||
     [[ "$name" != [A-Za-z0-9_.+-]## || ${#name} -gt 24 ]]; then
    REPLY=command
    return 0
  fi
  [[ "$_PANHUE_QUIET" == *" $name "* ]] && return 0
  local -a label=($name) allowed
  local word
  for word in "${(@)words[2,-1]}"; do
    allowed=(${=_PANHUE_SUBCOMMANDS[${(j: :)label}]})
    (( ${allowed[(Ie)$word]} )) || break
    label+=($word)
  done
  # An alias name is the person's own short word, so "ls" stays "ls"
  [[ -n "$typed" ]] && label=($typed)
  REPLY="${(j: :)label}"
}

# Whether this command is Claude Code, or a program that hands on to it. Naming it among
# another command's arguments does not run it.
_panhue_runs_claude() {
  emulate -L zsh
  setopt extended_glob
  local string=""
  local -a reply
  local REPLY
  local -i takes_string=0
  _panhue_strip_prefixes "$@"
  set -- "${reply[@]}"
  if [[ -n "$REPLY" ]]; then
    _panhue_describe "env $REPLY ${(j: :)${(@q)@}}"
    (( reply[4] )) && return 0
  fi
  local tool=${1:t}
  (( $# )) && shift
  case $tool in
    claude|claude-code(|@*)) return 0 ;;
    eval) string="$*" ;;
    sh|bash|zsh)
      while [[ "$1" == [-+]* ]]; do
        [[ "$1" == -[^-]#c* ]] && takes_string=1
        [[ "$1" == [-+][^-]#[oO] ]] && (( $# > 1 )) && shift
        shift
      done
      (( takes_string )) || { [[ "${1:t}" == claude ]]; return }
      string=$1 ;;
    xargs|timeout|npx)
      while [[ "$1" == -* ]]; do
        [[ $tool == npx && "$1" == (-c|--call) ]] && { string=$2; break }
        if [[ $tool == xargs && "$1" == (-[^-]#[nPILsEdaJRS]|--(max-args|max-procs|max-chars|arg-file|delimiter)) ||
              $tool == timeout && "$1" == (-[sk]|--(signal|kill-after)) ||
              $tool == npx && "$1" == (-p|--package) ]] && (( $# > 1 )); then
          shift
        fi
        shift
      done
      if [[ -z "$string" ]]; then
        [[ $tool == timeout ]] && (( $# )) && shift
        _panhue_runs_claude "$@"
        return
      fi ;;
  esac
  [[ -n "$string" ]] || return 1
  _panhue_describe "$string"
  (( reply[4] ))
}

# Sets reply to (class label name agent) for a whole line, already alias-expanded. name
# is the label without any alias, and empty when any part of the line may work outside
# this folder; agent is 1 when Claude Code may run anywhere in it. A class is given only when one foreground role job is clearly what the line runs:
# anything else that could take time, or decide whether the job starts, drops it.
_panhue_describe() {
  emulate -L zsh
  setopt extended_glob
  local line=${1//$'\\\n'/ } typed=$2
  local -a tokens segment=()
  tokens=(${(Z+c+)line} ';')
  local token previous="" class="" special_label="" label="" alias_name="" name=""
  # Of the current pipeline: its role, and whether it may take time
  local role="" role_label=""
  local -i slow=0 jobs=0 waits=0 either=0 unclear=0 first=0 agent=0 outside=0
  [[ -n "$typed" && "$typed" == [A-Za-z0-9_.+-]## && ${#typed} -le 24 ]] &&
    (( ${+aliases[$typed]} )) && alias_name=$typed
  for token in "${tokens[@]}"; do
    if [[ "$token" != (';'|'&'|'&&'|'||'|'|'|'|&'|';;'|'&!'|'&|'|'('|')'|'{'|'}') ]]; then
      segment+=("${(Q)token}")
      # Claude Code started inside a substitution is part of this one word
      [[ "$token" != (|\$)\'[^\']#\' &&
         "$token" == *('$('|'`')[[:space:]]#([^[:space:]]#/|)claude([[:space:]\)\`]*|) ]] && agent=1
      # Another folder, by an option, a path or a variable that points a tool there
      [[ "${(Q)token}" == (-C*|--(git-dir|work-tree|dir|directory|prefix|cwd|chdir|manifest-path)(|=*)|/*|'~'*|(|*/)..(|/*)|*=(/|'~'|..)*|GIT_(DIR|WORK_TREE)=*) ]] &&
        outside=1
      # A substitution outside single quotes runs before its command starts
      [[ "$token" == (|\$)\'[^\']#\' || "$token" != *('$('|'`'|'<('|'=(')* ]] || first=1
      continue
    fi
    if (( ${#segment} )); then
      _panhue_strip_prefixes "${segment[@]}"
      local -a words=("${reply[@]}")
      # Steps that hand on at once, unless they first run another command. A wrapper
      # with nothing after it, such as "caffeinate -t 60", is itself what runs.
      local -a other=(${segment:#[A-Za-z_][A-Za-z0-9_]#(|+)=*})
      if (( first )); then
        slow=1
      elif (( ${#words} )); then
        [[ "${words[1]}" == (cd|pushd|popd|clear|export|unset|exit) ]] || slow=1
      elif (( ${#other} )); then
        slow=1
      fi
      _panhue_runs_claude "${segment[@]}" && agent=1
      segment=()
      if (( ${#words} )); then
        [[ "$_PANHUE_AI_SENDABLE" == *" ${words[1]} "* ]] || outside=1
        _panhue_classify "${words[@]}"
        [[ "$REPLY" == agent ]] && agent=1
        if [[ -n "$REPLY" ]]; then
          [[ -n "$role" ]] || (( either || first )) && unclear=1
          role=$REPLY
          _panhue_label "" "${words[@]}"
          role_label=$REPLY
        fi
        if [[ -z "$label" ]]; then
          _panhue_label "" "${words[@]}"
          name=$REPLY
          _panhue_label "$alias_name" "${words[@]}"
          label=$REPLY
        fi
        alias_name=""
      fi
      first=0
    elif [[ "$token" == ('&'|'&!'|'&|') && "$previous" == (')'|'}') ]]; then
      # A whole group sent to the background
      unclear=1
    fi
    previous=$token
    [[ "$token" == ('('|'{') ]] && outside=1
    case "$token" in
      '|'|'|&'|'('|')'|'{'|'}') ;;
      '&'|'&!'|'&|') role="" slow=0 ;;  # it hands the prompt straight back
      *)
        if [[ -n "$role" ]]; then
          class=$role special_label=$role_label
          (( jobs++ ))
        elif (( slow )); then
          waits=1
        fi
        [[ "$token" == '||' ]] && either=1
        role="" slow=0 ;;
    esac
  done
  (( jobs == 1 && ! waits && ! unclear )) || class="" special_label=""
  (( outside )) && name="" || name=${special_label:-$name}
  reply=("$class" "${special_label:-$label}" "$name" $agent)
}
