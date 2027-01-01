#!/bin/sh
# Prints one version's part of CHANGELOG.md: sh .github/notes.sh 0.1.0
set -eu
notes=$(awk -v v="$1" '/^## /{on=($2==v); next} on' CHANGELOG.md)
[ -n "$notes" ] || { echo "CHANGELOG.md has no notes for $1" >&2; exit 1; }
printf '%s\n' "$notes" | sed '/./,$!d'
