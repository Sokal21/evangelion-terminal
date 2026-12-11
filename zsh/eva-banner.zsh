# EVA Amber start screen, modelled on the Evangelion UI "active time remaining" panel:
# a seven-segment countdown with unlit segments showing, the internal/external
# power readout and the speed scale. Counts down to EVA_LIMIT (default 18:00).
# Shows only in Ghostty or Terminal.app, never inside Claude Code or editors.
# Turn it off with: export EVA_BANNER=0   (or delete this file)

eva_banner() {
  emulate -L zsh
  zmodload -F zsh/datetime b:strftime p:EPOCHSECONDS

  # ---- time ----
  local now=$EPOCHSECONDS today limit_epoch clock day
  strftime -s today '%Y-%m-%d' $now
  strftime -s clock '%H:%M' $now
  strftime -s day '%Y.%m.%d' $now
  strftime -r -s limit_epoch '%Y-%m-%d %H:%M' "$today ${EVA_LIMIT:-18:00}" 2>/dev/null || limit_epoch=$now
  local rem=$(( limit_epoch - now )); (( rem < 0 )) && rem=0
  local t=$(printf '%d:%02d:%02d' $(( rem / 3600 )) $(( rem % 3600 / 60 )) $(( rem % 60 )))

  # ---- colors (truecolor where the terminal has it) ----
  local rst=$'\e[0m' fgR bgR fgG bgG fgB bgB red dim crm amb redbg tape
  if [[ $COLORTERM == (truecolor|24bit) ]]; then
    fgR=$'\e[38;2;255;43;28m'  bgR=$'\e[48;2;255;43;28m'     # lit segment
    fgG=$'\e[38;2;52;8;6m'     bgG=$'\e[48;2;52;8;6m'        # unlit segment
    fgB=$'\e[38;2;6;4;5m'      bgB=$'\e[48;2;6;4;5m'         # ground
  else
    fgR=$'\e[91m' bgR=$'\e[101m' fgG=$'\e[38;5;52m' bgG=$'\e[48;5;52m' fgB=$'\e[30m' bgB=$'\e[40m'
  fi
  red=$'\e[91m' dim=$'\e[90m' crm=$'\e[97m' amb=$'\e[1;33m' redbg=$'\e[101;30m' tape=$'\e[43;30m'

  # ---- seven-segment layout on a pixel grid (half-block pixels) ----
  # digit cell 6x10: a top, b upper right, c lower right, d bottom, e lower left, f upper left, g middle
  local -A SEG=(0 abcdef 1 bc 2 abdeg 3 abcdg 4 bcfg 5 acdfg 6 acdefg 7 abc 8 abcdefg 9 abcdfg)
  local -A G   # G[x,y] = 1 unlit segment, 2 lit segment
  local x0=0 ch s on
  _px() { G[$1,$2]=$3 }
  _seg() { # $1 segment letter, $2 x origin, $3 state
    local x=$2 i
    case $1 in
      a) for i in 1 2 3 4; do _px $((x+i)) 0 $3; done ;;
      d) for i in 1 2 3 4; do _px $((x+i)) 8 $3; done ;;
      g) for i in 1 2 3 4; do _px $((x+i)) 4 $3; done ;;
      f) for i in 1 2 3; do _px $x $i $3; done ;;
      b) for i in 1 2 3; do _px $((x+5)) $i $3; done ;;
      e) for i in 5 6 7; do _px $x $i $3; done ;;
      c) for i in 5 6 7; do _px $((x+5)) $i $3; done ;;
    esac
  }
  for ch in ${(s::)t}; do
    if [[ $ch == : ]]; then
      _px $((x0+1)) 2 2; _px $((x0+1)) 6 2
      (( x0 += 3 ))
    else
      for s in a b c d e f g; do
        [[ ${SEG[$ch]} == *$s* ]] && on=2 || on=1
        _seg $s $x0 $on
      done
      (( x0 += 8 ))
    fi
  done
  local W=$(( x0 - 1 ))

  local -a digits
  local y x up lo line f b
  for y in 0 2 4 6 8; do
    line=""
    for (( x = 0; x < W; x++ )); do
      up=${G[$x,$y]:-0} lo=${G[$x,$((y+1))]:-0}
      if (( up == 0 && lo == 0 )); then line+=' '; continue; fi
      case $up in 2) f=$fgR ;; 1) f=$fgG ;; *) f=$fgB ;; esac
      case $lo in 2) b=$bgR ;; 1) b=$bgG ;; *) b=$bgB ;; esac
      line+="${f}${b}▀${rst}"
    done
    digits+=("$line")
  done

  # ---- speed scale, chosen from the time left ----
  local -a modes=(STOP SLOW NORMAL RACING DANGER) scale=()
  local active
  if   (( rem == 0 ));     then active=STOP
  elif (( rem < 900 ));    then active=DANGER
  elif (( rem < 3600 ));   then active=RACING
  elif (( rem < 10800 ));  then active=NORMAL
  else active=SLOW; fi
  local m
  for m in $modes; do
    [[ $m == $active ]] && scale+="${redbg} ${m} ${rst}" || scale+="${dim}[${m}]${rst}"
  done

  local bar="${redbg}${(l:$(( W + 26 )):: :)}${rst}"
  local side=(
    "${redbg} 内部 ${rst} ${red}INTERNAL${rst}  ${tape}╱╱╱${rst}"
    "${red}主電源供給システム${rst}"
    "${dim}MAIN ENERGY SUPPLY SYSTEM${rst}"
    "${fgG}外部 EXTERNAL${rst}"
    ""
  )

  print
  print -r -- "  $bar"
  print -r -- "  ${red}活動限界まで${rst}  ${red}ACTIVE TIME REMAINING${rst}   ${dim}LIMIT ${EVA_LIMIT:-18:00}${rst}"
  local i
  for i in 1 2 3 4 5; do
    print -r -- "  ${digits[$i]}    ${side[$i]}"
  done
  print -r -- "  ${(j: :)scale}"
  print -r -- "  ${amb}現在時刻${rst} ${crm}${clock}${rst}  ${dim}·${rst}  ${crm}${day}${rst}  ${dim}·${rst}  ${dim}MAGI SYSTEM ONLINE${rst}"
  print -r -- "  $bar"
  unfunction _px _seg
}

if [[ -o interactive && -t 1 && -z $CLAUDECODE && ${EVA_BANNER:-1} != 0 ]]; then
  if [[ $TMUX == */eva,* ]]; then
    # inside eva-session the clock is already pinned on top: show the mark instead
    # full path: oh-my-zsh loads this before ~/.zshrc puts ~/.local/bin on PATH
    [[ -x $HOME/.local/bin/eva-logo ]] && $HOME/.local/bin/eva-logo
  elif [[ $TERM_PROGRAM == ghostty || $TERM_PROGRAM == Apple_Terminal ]]; then
    eva_banner
  fi
fi
