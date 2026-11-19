#!/usr/bin/env bash

# ignore duplicates in history
# history commands:
#   !XX to run history command number XX
#   !! rerun last command
export HISTCONTROL=$HISTCONTROL${HISTCONTROL+,}ignoredups
export HISTSIZE=100000
export HISTTIMEFORMAT="%Y-%m-%d %T "
export EDITOR=vim
umask 077 # newly created files / folders will be private

# setup better ls colors if configured
if [[ -e ~/.dircolors ]]; then
  eval "$(dircolors -b ~/.dircolors)"
else
  eval "$(dircolors -b)"
fi

alias rc='${EDITOR} ~/.bashrc'

# ---------- datetime
alias datestamp='date +"%Y-%m-%d_%H-%M-%S"'
alias time_s='date +%s'
alias time_ns='date +%s%N'
alias time_ys='bc <<< "`date +%s%N` / 10^3"'
alias time_ms='bc <<< "`date +%s%N` / 10^6"'
alias datef="date +%y%m%d-%k%M%S"

# ---------- system info
alias ns='nvidia-smi && nvidia-smi -L && who'
alias nsi='for i in {0..7}; do nvidia-smi -i $i; done'
alias pi='ps -ef | grep python'

alias info_cpu='mpstat -P ALL; echo num cpus && cat /proc/cpuinfo | grep processor | wc -l'
alias info_memory='free -h'
alias info_dist='cat /etc/*-release | grep PRETTY && lsb_release && cat /proc/version && hostnamectl && echo $DESKTOP_SESSION && cat /etc/os-release'
alias info_processes='ps u -A | grep python'
alias info_ip="ip a"
alias info_ip2='curl -4 ifconfig.co'
alias info_ip3='curl -4 ifconfig.me'
alias info_pc='lshw'
alias info_audio="pacmd list-modules"
alias info_soundcard="sudo dmesg | grep snd"
alias info_path='echo ${PATH} | tr ":" "\n"'
alias info_shutdown="date -d @$(cat /run/systemd/shutdown/scheduled 2>/dev/null | head -n 1 | cut -c6-15) 2>/dev/null || echo no planned shutdown found"
alias toploop="while true; do top -b -n 1 | head -n 20; sleep 1; done"

# ---------- file / disk info
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias countfiles='find . -type f | wc -l'
alias countfileendings="find . -type f | awk -F '.' '{print $NF}' | sort | uniq -c"
alias info_disk='df -h && lsblk'
alias duhflat='du -Pksh *. [^.] * | sort -n'  # show sizes without recursion
alias duh='du -d 1 -h'
alias duh1g='du -t 1073741824 -h -d 1 '
alias duh100m='du -t 104857600 -h -d 1 '
alias pwdp="readlink -f ."
alias mactrash='find . -name ".DS_Store" -delete -or -name "._*" -delete -or -name "__MACOSX" -exec rm -rfv {} +'
alias fdvideos='fd -HI -t f -e mp4 -e mov -e m4v -e mkv -e avi -e webm -e 3gp -e mts'

alias ld='ls -AlhXdv --color=auto' # show directories
alias ll="ls -AlhX --color=auto --time-style='+%Y-%m-%d %H:%M'"
function lf() { # find + ls
  find . -maxdepth 1 -name "$@" -type f -exec ls -AlhX {} \;
}


function grepr() {
  pattern=$1
  dir=$2
  if [[ "${pattern}" == "" ]]; then echo "syntax: cmd [pattern] [dir]"; return; fi
  grep -R --color=never "${pattern}" ${dir} | cat -A | cut -c -200
}


# ---------- chmod
# find requires -L to follow symlinks, so these commands do not follow symlinks.
# MUST expand the alias with C+M+e before running for it to work.
alias chmodd755='find . -type d -exec chmod u=rwx,go=rx {} \\;'
alias chmodd770='find . -type d -exec chmod ug=rwx,o= {} \\;'
alias chmodd750='find . -type d -exec chmod u=rwx,g=rx,o= {} \\;'
alias chmodd700='find . -type d -exec chmod u=rwx,go= {} \\;'
alias chmodf644='find . -type f -exec chmod u=rw,go=r {} \\;'
alias chmodf660='find . -type f -exec chmod ug=rw,o= {} \\;'
alias chmodf640='find . -type f -exec chmod u=rw,g=r,o= {} \\;'
alias chmodf600='find . -type f -exec chmod u=rw,go= {} \\;'

alias chmode755='find . -type f -executable -exec chmod u=rwx,go=rx {} \\;'
alias chmode700='find . -type f -executable -exec chmod u=rwx,go= {} \\;'
alias chmodne644='find . -type f -not -executable -exec chmod u=rw,go=r {} \\;'
alias chmodne600='find . -type f -not -executable -exec chmod u=rw,go= {} \\;'

chmodsmart() {
    local mode="$1"
    shift

    if [[ ! "$mode" =~ ^[750][750][750]$ ]]; then
        printf 'usage: chmodsmart [750][750][750] [path ...]\n' >&2
        return 1
    fi

    [[ $# -eq 0 ]] && set -- .

    local u="${mode:0:1}"
    local g="${mode:1:1}"
    local o="${mode:2:1}"

    local dspec="" fspec="" target

    case "$u" in
        7) dspec+="u=rwx," ;;
        5) dspec+="u=rx,"  ;;
        0) dspec+="u=,"    ;;
    esac
    case "$g" in
        7) dspec+="g=rwx," ;;
        5) dspec+="g=rx,"  ;;
        0) dspec+="g=,"    ;;
    esac
    case "$o" in
        7) dspec+="o=rwx" ;;
        5) dspec+="o=rx"  ;;
        0) dspec+="o="    ;;
    esac

    case "$u" in
        7) fspec+="u+rw,"    ;;
        5) fspec+="u+r,u-w," ;;
        0) fspec+="u-rw,"    ;;
    esac
    case "$g" in
        7) fspec+="g+rw,"    ;;
        5) fspec+="g+r,g-w," ;;
        0) fspec+="g-rw,"    ;;
    esac
    case "$o" in
        7) fspec+="o+rw"     ;;
        5) fspec+="o+r,o-w"  ;;
        0) fspec+="o-rw"     ;;
    esac

    for target in "$@"; do
        sudo find "$target" -type d -exec chmod "$dspec" {} +
        sudo find "$target" -type f -exec chmod "$fspec" {} +
    done
}


# ---------- rsync
# easy rsync: --partial-dir stores and resumes interrupted downloads, works also for big files.
# --progress show progress, -h human readable, -t preserve mod times
alias rsy="rsync --partial-dir=.rsync-partial --progress -h -t"
alias rsyq="rsync --partial-dir=.rsync-partial --info=stats2,progress2 -h -t"  # less spam
alias rsynoimages='rsync --partial-dir=.rsync-partial --progress -h -t  --exclude \"*.jp*g\" --exclude \"*.JP*G\" --exclude \"*.png\" --exclude \"*.PNG\"'
alias rsyonlyjson='rsync --partial-dir=.rsync-partial --progress -h -t --include=\"*/\" --include=\"*/json\" --exclude \"*\"'


# ---------- unsorted
alias pj="python3 -m json.tool"
alias pt="python -m pytest"
alias ecd='export CUDA_VISIBLE_DEVICES='
alias bell='sleep 1 ; echo -e "\a"'
alias black100='black --line-length 100'

function killallother() {
  ps -u "$USER" -o pid=,comm=  | grep -vE 'grep|bash|ssh|tmux|ps|nvitop' | awk '{print $1}' | xargs kill -9
}


# LeaveColorUnchanged: /ebook converts colors to sRGB, which fails on transparency groups
# with ICC colors and silently drops whole figures.
alias pdfcompressghostscript="gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 \
   -dPDFSETTINGS=/ebook -dColorConversionStrategy=/LeaveColorUnchanged \
   -dDownsampleColorImages=true -dColorImageResolution=150 \
   -dDownsampleGrayImages=true  -dGrayImageResolution=150 \
   -dDownsampleMonoImages=true  -dMonoImageResolution=300 \
   -dDetectDuplicateImages=true -dNOPAUSE -dBATCH -dQUIET \
   -sPAPERSIZE=a4 -dFIXEDMEDIA \
   -sOutputFile=output_smaller.pdf"
# for papers: keeps the original page size (US Letter would be cropped by FIXEDMEDIA a4).
# Some PDFs still lose figures, compare the output before deleting the original.
alias pdfcompressghostscript300="gs -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 \
   -dPDFSETTINGS=/ebook -dColorConversionStrategy=/LeaveColorUnchanged \
   -dDownsampleColorImages=true -dColorImageResolution=300 \
   -dDownsampleGrayImages=true  -dGrayImageResolution=300 \
   -dDownsampleMonoImages=true  -dMonoImageResolution=300 \
   -dDetectDuplicateImages=true -dNOPAUSE -dBATCH -dQUIET \
   -sOutputFile=output_smaller.pdf"

alias i3c="ipdb3 -c continue"

glowstar() {
  for f in "$@"; do
    [[ -f "$f" ]] || continue
    echo "-------------------- $f --------------------"
    glow "$f"
    echo
  done
}

gitshare() {
  sudo git -C "$1" config core.sharedRepository group
  sudo chgrp -R oclaw "$1"
  sudo chmod -R g+rwX "$1"
  sudo find "$1" -type d -exec chmod g+s {} +
}

alias mdformatinstall="cargo install mdformat"
mdformatrun() {
    local file
    for file in "$@"; do
        mdformat -i 4 "$file" -o "$file"
    done
}

mp3tagsffprobe() {
  ffprobe -hide_banner -loglevel error -show_entries format_tags -of default=nw=1 "$1" | cut -c1-500
}
