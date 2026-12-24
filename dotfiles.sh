#!/bin/bash
# Review, save and push my configs: dotfiles ["message"]
set -e
cd ~/.config
ask() { read -rp "$1 [y/N] " a; [ "$a" = y ] || { echo "Stopped, nothing committed."; exit 1; }; }

# This repo is public: name and email belong in git/config.local or git/config.github
if git config -f git/config --get-regexp '^user\.(name|email)$'; then
  echo "Move these out of git/config first."; exit 1
fi

if [ -n "$(git status --porcelain)" ]; then   # skipped when nothing changed
  git status -s -uall
  ask "Add all of these?"
  git add -A
  git diff --cached                           # scroll with j/k, q to leave
  ask "Commit and push?"
  git commit -m "${1:-update dotfiles}"
fi
if git rev-parse -q --verify '@{u}' >/dev/null 2>&1; then git pull --rebase; fi   # changes from other machines
git push
