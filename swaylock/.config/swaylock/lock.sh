#!/bin/sh

WD="$XDG_CONFIG_HOME/swaylock"

already_running() {
    pgrep -x swaylock >/dev/null 2>&1
}

if already_running; then
  echo "swaylock is already running"
  exit 0
fi

aplay "$WD/ui-click-1.wav"
swaylock
[ "$?" -eq 0 ] && aplay "$WD/8-bit-ui-fx-7.wav"
