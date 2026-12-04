#!/bin/sh

WD="$XDG_CONFIG_HOME/swaylock"

aplay "$WD/ui-click-1.wav"
swaylock
[ "$?" -eq 0 ] && aplay "$WD/8-bit-ui-fx-7.wav"
