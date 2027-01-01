# Theme discovery, colors and the per-project color assignment.

typeset -g _PANHUE_RESERVED='Toy Chest|Gruvbox Dark|Rose Pine Dawn'
typeset -gA _panhue_specs _panhue_bundled

# Keeps dark, colorful, readable themes and prints "hue-group<TAB>name"
typeset -g _PANHUE_SCAN='
function hex(s,  i, v) {
  v = 0; s = tolower(s)
  for (i = 1; i <= length(s); i++) v = v * 16 + index("0123456789abcdef", substr(s, i, 1)) - 1
  return v
}
function lin(c) { c /= 255; return c <= 0.03928 ? c / 12.92 : exp(2.4 * log((c + 0.055) / 1.055)) }
function lum(h) { return 0.2126 * lin(hex(substr(h,1,2))) + 0.7152 * lin(hex(substr(h,3,2))) + 0.0722 * lin(hex(substr(h,5,2))) }
function flush(  n, name, r, g, b, mx, mn, d, h, lb, lf, k, res) {
  if (file == "" || length(bg) != 6 || length(fg) != 6) return
  n = split(file, k, "/"); name = k[n]
  n = split(reserved, res, "|")
  for (h = 1; h <= n; h++) if (res[h] == name) return
  r = hex(substr(bg,1,2)); g = hex(substr(bg,3,2)); b = hex(substr(bg,5,2))
  mx = r; if (g > mx) mx = g; if (b > mx) mx = b
  mn = r; if (g < mn) mn = g; if (b < mn) mn = b
  d = mx - mn
  if (d < 20) return
  lb = lum(bg); lf = lum(fg)
  if (lb > 0.06 || (lf + 0.05) / (lb + 0.05) < 5.5) return
  if (mx == r) h = (g - b) / d; else if (mx == g) h = 2 + (b - r) / d; else h = 4 + (r - g) / d
  if (h < 0) h += 6
  printf "%d\t%s\n", int(h + 0.5) % 6, name
}
FNR == 1 { flush(); file = FILENAME; bg = ""; fg = "" }
{
  line = $0; gsub(/[ \t\r"#]/, "", line)
  if (line ~ /^background=/) bg = substr(line, 12)
  if (line ~ /^foreground=/) fg = substr(line, 12)
}
END { flush() }
'

_panhue_theme_dir() {
  REPLY="${GHOSTTY_RESOURCES_DIR:-/Applications/Ghostty.app/Contents/Resources/ghostty}/themes"
}

_panhue_theme_file() {
  emulate -L zsh
  [[ -n "$1" && "$1" != */* ]] || return 1
  # The bundled file wins: automatic colors were checked for contrast against it
  _panhue_theme_dir
  REPLY="$REPLY/$1"
  [[ -f "$REPLY" && -r "$REPLY" ]] && return 0
  REPLY="$HOME/.config/ghostty/themes/$1"
  [[ -f "$REPLY" && -r "$REPLY" ]]
}

# Sets reply to the eligible "group<TAB>name" lines, scanning once per Ghostty version
_panhue_theme_list() {
  emulate -L zsh
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/panhue"
  local list="$cache/themes-${TERM_PROGRAM_VERSION:-unknown}"
  _panhue_theme_dir
  local themes=$REPLY line
  if [[ -s "$list" ]]; then
    reply=(${(f)"$(<$list)"})
    # A theme that has gone since the scan means the list is out of date
    for line in $reply; do
      [[ -r "$themes/${line#*$'\t'}" ]] || { reply=(); break }
    done
    (( ${#reply} )) && return 0
  fi
  command mkdir -p "$cache" 2>/dev/null
  local scanned="$(command find "$themes" -type f -print0 2>/dev/null |
    command xargs -0 awk -v reserved="$_PANHUE_RESERVED" "$_PANHUE_SCAN" 2>/dev/null |
    command sort -t $'\t' -k2)"
  reply=(${(f)scanned})
  (( ${#reply} )) || return 1
  { print -rl -- $reply >| "$list.$$" && command mv -f "$list.$$" "$list" } 2>/dev/null
  return 0
}

# Builds the escape sequences for a theme once, then reuses them
_panhue_load_theme() {
  emulate -L zsh
  (( ${+_panhue_specs[$1]} && ${+_panhue_bundled[$1]} )) && return 0
  _panhue_theme_file "$1" || return 1
  # Kept with the colors, as the files on disk may change while they stay cached
  local -i bundled=1
  [[ "$REPLY" == "$HOME/.config/ghostty/themes/$1" ]] && bundled=0
  local spec="" bg="" key val
  while IFS='=' read -r key val || [[ -n "$key" ]]; do
    key="${key//[[:space:]]/}"
    val="${${val//[[:space:]]/}//\"/}"
    [[ -z "$key" || "$key" == \#* ]] && continue
    if [[ "$key" == palette ]]; then
      local index="${val%%=*}" color="#${${val#*=}#\#}"
      [[ "$index" == <-> && "$color" =~ '^#[0-9A-Fa-f]{6}$' ]] && spec+="${index}=${color};"
      continue
    fi
    val="#${val#\#}"
    [[ "$val" =~ '^#[0-9A-Fa-f]{6}$' ]] || continue
    case "$key" in
      cursor-color)         spec+="cursor=${val};" ;;
      cursor-text)          spec+="cursor_text=${val};" ;;
      selection-foreground) spec+="selection_foreground=${val};" ;;
      selection-background) spec+="selection_background=${val};" ;;
      foreground)           spec+="foreground=${val};" ;;
      background)           spec+="background=${val};"; bg="$val" ;;
    esac
  done < "$REPLY"
  [[ -n "$bg" ]] || return 1
  # OSC 21 colors the pane; OSC 11 also lets a transparent title bar follow
  _panhue_bundled[$1]=$bundled
  _panhue_specs[$1]=$'\e]21;'"${spec%;}"$'\a\e]11;'"$bg"$'\a'
}

# Resets first, so colors a theme does not define never leak from the previous one
_panhue_apply() {
  # With no loadable theme the pane still returns to Ghostty's own colors
  print -rn -- $'\e]21;foreground;background;cursor;cursor_text;selection_foreground;selection_background;0;1;2;3;4;5;6;7;8;9;10;11;12;13;14;15\a\e]111\a'
  _panhue_load_theme "$1" || { _panhue_syntax_restore; return 1 }
  print -rn -- "${_panhue_specs[$1]}"
  _panhue_syntax_apply "$1"
}

# Optional typed-syntax colors for zsh-syntax-highlighting. Roles, in order:
# command, option, quoted argument, comment, invalid token.
typeset -g _PANHUE_SYNTAX_KEYS=(
  'arg0 command builtin function alias hashed-command precommand reserved-word suffix-alias global-alias autodirectory'
  'single-hyphen-option double-hyphen-option'
  'single-quoted-argument single-quoted-argument-unclosed double-quoted-argument double-quoted-argument-unclosed dollar-quoted-argument dollar-quoted-argument-unclosed rc-quote dollar-double-quoted-argument back-double-quoted-argument back-dollar-quoted-argument'
  'comment'
  'unknown-token'
)
# Palette slots tried per role, first readable one wins
typeset -ga _PANHUE_SYNTAX_SLOTS=('6 14 4 12' '3 11' '5 13 2 10' '8 7' '1 9')
typeset -gA _PANHUE_SYNTAX_FIXED=(
  'TokyoNight Night' '6 3 5 8 1'
  'Toy Chest'        '12 3 14 7 9'
  'Gruvbox Dark'     '14 11 10 8 9'
  'Rose Pine Dawn'   '5 1 2 7 1'
)
typeset -gA _panhue_syntax_cache _panhue_syntax_own _panhue_syntax_set

# WCAG relative luminance of #rrggbb
_panhue_luminance() {
  emulate -L zsh
  local -F c total=0
  local -a weight=(0.2126 0.7152 0.0722)
  local -i i
  for i in 1 2 3; do
    (( c = 16#${1[2*i,2*i+1]} / 255.0 ))
    (( total += weight[i] * (c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4) ))
  done
  REPLY=$total
}

# Sets REPLY to the color, moved toward white or black only as far as the
# background needs for 4.5:1 contrast
_panhue_readable() {
  emulate -L zsh
  local color=$1 mixed
  local -F back light ratio
  _panhue_luminance "$2"; back=$REPLY
  local -i toward=0 step i
  (( 1.05 / (back + 0.05) >= (back + 0.05) / 0.05 )) && toward=255
  local -a parts
  for (( step = 0; step <= 100; step++ )); do
    parts=()
    for i in 2 4 6; do
      parts+=$(( 16#${color[i,i+1]} + (toward - 16#${color[i,i+1]}) * step / 100 ))
    done
    printf -v mixed '#%02x%02x%02x' $parts
    _panhue_luminance $mixed; light=$REPLY
    (( ratio = light > back ? (light + 0.05) / (back + 0.05) : (back + 0.05) / (light + 0.05) ))
    (( ratio >= 4.5 )) && break
  done
  REPLY=$mixed
}

# Sets reply to the five styles for a loaded theme. A palette number is used when
# its color is already readable, so lines on screen still follow a later theme.
_panhue_syntax_styles() {
  emulate -L zsh
  local key="$_panhue_syntax_profile:$1"
  if (( ${+_panhue_syntax_cache[$key]} )); then
    reply=("${(@s:|:)_panhue_syntax_cache[$key]}")
    return 0
  fi
  local -A color
  local pair
  for pair in ${(s:;:)${${_panhue_specs[$1]#$'\e]21;'}%%$'\a'*}}; do
    color[${pair%%=*}]=${pair#*=}
  done
  local bg=$color[background] fg=$color[foreground] plain=none REPLY
  if [[ -n "$fg" ]]; then
    _panhue_readable "$fg" "$bg"
    [[ "$REPLY" == "${(L)fg}" ]] || plain="fg=$REPLY"
  fi
  local -a fixed=(${=_PANHUE_SYNTAX_FIXED[$1]}) styles
  local -i role
  local slot first style
  for role in 1 2 3 4 5; do
    style="" first=""
    if [[ "$_panhue_syntax_profile" != quiet ]] || (( role == 1 || role == 5 )); then
      for slot in ${=fixed[role]:-$_PANHUE_SYNTAX_SLOTS[role]}; do
        (( ${+color[$slot]} )) || continue
        [[ -n "$first" ]] || first=$slot
        _panhue_readable "$color[$slot]" "$bg"
        [[ "$REPLY" == "${(L)color[$slot]}" ]] && { style="fg=$slot"; break }
      done
      if [[ -z "$style" && -n "$first" ]]; then
        _panhue_readable "$color[$first]" "$bg"
        style="fg=$REPLY"
      fi
    fi
    style=${style:-$plain}
    if (( role == 5 )); then
      [[ "$style" == none ]] && style=bold || style+=,bold
    fi
    styles+=("$style")
  done
  _panhue_syntax_cache[$key]="${(j:|:)styles}"
  reply=("${styles[@]}")
}

_panhue_syntax_apply() {
  emulate -L zsh
  [[ -n "$_panhue_syntax_profile" ]] || return 0
  local -a reply
  local key
  # A private theme keeps the person's styles: only bundled colors were checked
  (( ${_panhue_bundled[$1]} )) || { _panhue_syntax_restore; return 0 }
  # Written only when the theme changes, not at every prompt
  [[ "$_panhue_syntax_now" != "$_panhue_syntax_profile:$1" ]] || return 0
  typeset -g _panhue_syntax_now="$_panhue_syntax_profile:$1"
  local -i role
  _panhue_syntax_styles "$1"
  for role in 1 2 3 4 5; do
    for key in ${=_PANHUE_SYNTAX_KEYS[role]}; do
      # Whatever is there and is not Panhue's is the person's latest, to give back
      if (( ! ${+_panhue_syntax_set[$key]} )) ||
         [[ "$ZSH_HIGHLIGHT_STYLES[$key]" != "$_panhue_syntax_set[$key]" ]]; then
        if (( ${+ZSH_HIGHLIGHT_STYLES[$key]} )); then
          _panhue_syntax_own[$key]=$ZSH_HIGHLIGHT_STYLES[$key]
        else
          unset "_panhue_syntax_own[$key]"
        fi
      fi
      ZSH_HIGHLIGHT_STYLES[$key]=$reply[role]
      _panhue_syntax_set[$key]=$reply[role]
    done
  done
}

# Puts back the person's styles wherever Panhue's are still in place
_panhue_syntax_restore() {
  emulate -L zsh
  local key
  for key in ${(k)_panhue_syntax_set}; do
    [[ "$ZSH_HIGHLIGHT_STYLES[$key]" == "$_panhue_syntax_set[$key]" ]] || continue
    if (( ${+_panhue_syntax_own[$key]} )); then
      ZSH_HIGHLIGHT_STYLES[$key]=$_panhue_syntax_own[$key]
    else
      unset "ZSH_HIGHLIGHT_STYLES[$key]"
    fi
  done
  _panhue_syntax_set=()
  typeset -g _panhue_syntax_now=""
}

# Turns matching off and gives back everything it replaced
_panhue_syntax_stop() {
  _panhue_syntax_restore
  typeset -g _panhue_syntax_profile=""
  (( ${+_panhue_suggest} )) || return 0
  # A value set since then, as by reloading the startup file, is the person's
  if [[ "$ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE" == 'fg=#8088b0' ]]; then
    if (( ${#_panhue_suggest} )); then typeset -g ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="${_panhue_suggest[1]}"
    else unset ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE; fi
  fi
  unset _panhue_suggest
}

# Turns matching on only when asked and the highlighter is already loaded
_panhue_syntax_start() {
  _panhue_syntax_stop
  case "$PANHUE_SYNTAX_COLORS" in
    ''|off) return 0 ;;
    distinct|quiet) ;;
    *) print -r -- "Panhue syntax colors are off: set PANHUE_SYNTAX_COLORS to distinct or quiet."
       return 0 ;;
  esac
  if (( ! ${+functions[_zsh_highlight_highlighter_main_paint]} )) ||
     [[ "${(t)ZSH_HIGHLIGHT_STYLES}" != association* ]] ||
     (( ! ${ZSH_HIGHLIGHT_HIGHLIGHTERS[(Ie)main]} )); then
    print -r -- "Panhue syntax colors are off: load zsh-syntax-highlighting, with its main highlighter, before Panhue in your startup file. Pane colors work as usual."
    return 0
  fi
  typeset -g _panhue_syntax_profile=$PANHUE_SYNTAX_COLORS
  typeset -ga _panhue_suggest
  _panhue_suggest=()
  (( ${+ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE} )) && _panhue_suggest=("$ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE")
  typeset -g ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#8088b0'
}

# Automatic role colors come only from the bundled file; without it the pane keeps its theme
_panhue_role() {
  _panhue_theme_dir
  [[ -f "$REPLY/$1" && -r "$REPLY/$1" ]] && _panhue_load_theme "$1" && _panhue_apply "$1"
}

# Sets REPLY to a varied theme for a shell that is not in a project
_panhue_random_theme() {
  emulate -L zsh
  _panhue_theme_list || return 1
  local -A by_group
  local line recent_file="${XDG_CACHE_HOME:-$HOME/.cache}/panhue/recent"
  for line in $reply; do by_group[${line%%$'\t'*}]+="${line#*$'\t'}"$'\n'; done
  local -a recent pool names
  [[ -r "$recent_file" ]] && recent=(${=$(<$recent_file)})
  local keep
  for (( keep = 3; keep >= 0; keep-- )); do
    pool=(${(ko)by_group})
    (( keep )) && pool=(${pool:|recent})
    (( ${#pool} )) && break
  done
  local group=${pool[RANDOM % ${#pool} + 1]}
  names=(${(f)by_group[$group]})
  recent+=($group)
  { print -r -- "${recent[-3,-1]:-$recent}" >| "$recent_file" } 2>/dev/null
  REPLY=${names[RANDOM % ${#names} + 1]}
}

_panhue_hash() {
  emulate -L zsh
  local -i h=0 i
  for (( i = 1; i <= ${#1}; i++ )); do
    local c=${1[i]}
    (( h = (h * 31 + #c) % 1000003 ))
  done
  REPLY=$h
}

# Sets REPLY to the theme that belongs to a project root, remembering new ones
_panhue_project_theme() {
  emulate -L zsh
  _panhue_theme_list || return 1
  local -a list=($reply)
  local -A group_of
  local line
  for line in $list; do group_of[${line#*$'\t'}]=${line%%$'\t'*}; done

  # $'...' quoting keeps a path with tabs or newlines on one line
  local key=${(qqqq)1}
  local state="${XDG_STATE_HOME:-$HOME/.local/state}/panhue"
  local file="$state/projects" fd="" locked=0
  # -i: zsh otherwise retries once a second, so panes opening together give up
  if (umask 077; command mkdir -p "$state" && : >>| "$state/lock") 2>/dev/null &&
     zmodload zsh/system 2>/dev/null && zsystem flock -t 2 -i 0.01 -f fd "$state/lock" 2>/dev/null; then
    locked=1
  fi

  local -a kept
  local -A used
  local found="" entry_key entry_theme
  if [[ -r "$file" ]]; then
    for line in ${(f)"$(<$file)"}; do
      [[ "$line" == *$'\t'* ]] || continue
      entry_key=${line%%$'\t'*} entry_theme=${line#*$'\t'}
      (( ${+group_of[$entry_theme]} )) && _panhue_theme_file "$entry_theme" || continue
      if [[ "$entry_key" == "$key" ]]; then
        found=$entry_theme
      else
        kept+=("$line")
        used[$entry_theme]=1
      fi
    done
  fi

  if [[ -z "$found" ]]; then
    local -a names=(${(ko)group_of}) free candidates
    local -A count
    local name fewest=999999
    for name in ${(k)used}; do (( count[${group_of[$name]}]++ )); done
    for name in $names; do (( ${+used[$name]} )) || free+=("$name"); done
    (( ${#free} )) || free=($names)
    for name in $free; do (( ${count[${group_of[$name]}]:-0} < fewest )) && fewest=${count[${group_of[$name]}]:-0}; done
    for name in $free; do (( ${count[${group_of[$name]}]:-0} == fewest )) && candidates+=("$name"); done
    # Without the lock nothing is saved, so pick from the path alone to stay stable
    (( locked )) || candidates=($names)
    _panhue_hash "$key"
    found=${candidates[REPLY % ${#candidates} + 1]}
    if (( locked )); then
      kept+=("$key"$'\t'"$found")
      { (umask 077; print -rl -- $kept >| "$file.$$") && command mv -f "$file.$$" "$file" } 2>/dev/null
    fi
  fi

  (( locked )) && zsystem flock -u $fd
  REPLY=$found
}

# Sets REPLY to the canonical Git checkout root of the current folder, or nothing
_panhue_find_root() {
  emulate -L zsh
  local dir=${PWD:A}
  REPLY=""
  while true; do
    if [[ -e "$dir/.git" ]]; then REPLY=$dir; return 0; fi
    [[ "$dir" == / ]] && return 0
    dir=${dir:h}
  done
}
