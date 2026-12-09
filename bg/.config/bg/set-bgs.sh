#!/bin/sh

if [ -z "$1" ]; then
  echo "Usage: $0 <dark|light|from_theme_file>"
  exit 1
fi

dark() {
    awww clear 000000 -n wallpaper
    awww clear 000000 -n backdrop
}

light() {
    awww img ./wallpaper.link -n wallpaper
    awww img ./backdrop.link -n backdrop
}

theme_from_file() {

  local theme_file=""
  if [ -f "$XDG_CONFIG_HOME/theme" ]; then
    theme_file="$XDG_CONFIG_HOME/theme"
  else
    theme_file="$HOME/.config/theme"
  fi  
  cat "$theme_file"
}

theme=none
case "$1" in
  "dark")
    theme="dark"
    ;;
  "light")
    theme="light"
    ;;  
  "from_theme_file")
    theme=$(theme_from_file)
    ;;
  *)
    echo "Invalid argument: $1"
    echo "Usage: $0 <dark|light|from_theme_file>"
    exit 1
    ;;
esac

if [ "$theme" = "dark" ]; then
  dark
elif [ "$theme" = "light" ]; then
  light
else
  echo "Invalid theme: $theme"
  exit 1
fi

