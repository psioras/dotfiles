# My configs

This repo **is** the `~/.config` folder: zsh, tmux, nvim, git, lazygit, k9s, starship, hunk, herdr, claude.
Works on Debian 13+, Fedora and Arch (x86_64), including WSL.

## New machine

1. Install git: `sudo apt update && sudo apt install -y git`
   (Fedora: `sudo dnf install -y git`, Arch: `sudo pacman -Syu git`)

2. Get the configs. Don't `git clone` and `mv repo/*`: that leaves `.git` and `.gitignore` behind.

   ```
   mkdir -p ~/.config && cd ~/.config
   git init -b main
   git remote add origin <repo_url>
   git pull origin main
   git branch -u origin/main
   ```

   If a config file already exists, git stops instead of overwriting it. Move that file away and pull again.

3. Install the tools and link `~/.zshrc` and the Claude files: `./install.sh` (safe to run again)

4. Make zsh the default shell: `chsh -s $(command -v zsh)`, then log out and in (WSL: reopen the terminal).

5. Open `nvim` and leave it a few minutes. Errors are normal the first time, while it downloads its tools.

6. Create `~/.config/git/config.local` with this machine's default name and email (work, self-hosted git...), and `~/.config/git/config.github`
   with the ones for GitHub (its no-reply address). Git picks by the repo's remote. Both look like this:

   ```
   [user]
   	name = Your Name
   	email = you@example.com
   ```

7. Copy `~/.claude/private.md` from another machine (the private part of `CLAUDE.md`).

Use the HTTPS url above: a public repo needs no login to pull. To push from that machine, add its SSH key
to GitHub, then:

```
cd ~/.config
git remote set-url origin git@github.com:<user>/<repo>.git
```

## Not in this repo

- **SSH keys.** Make a new one per machine: `ssh-keygen -t ed25519`, then `ssh-copy-id <host>`.
- **`~/.ssh/config`.** Run `mkdir -p ~/.ssh/sockets` and add this. The first part asks for each key's
  passphrase once per boot, the second lets `vssh` and `vfind` reuse one connection:

  ```
  Host *
      AddKeysToAgent yes

  Match exec "test -n \"$VSSH\""
      ControlMaster auto
      ControlPath ~/.ssh/sockets/%C
      ControlPersist 10m
  ```
- **Tools the script doesn't install:** docker, kubectl, helm, gcloud, hunk, herdr, AI tools.
- **On WSL:** set a Nerd Font in Windows Terminal, and put `win32yank.exe` on the PATH for the clipboard.

## Saving and getting changes

```
dotfiles                      # show changes, ask, commit, get changes from other machines, push
dotfiles "what I changed"     # same, with your own message
git -C ~/.config pull         # only get changes
```

## What gets saved

`.gitignore` ignores everything except what it lists, so new apps (firefox/ etc.) stay out.

- `nvim/`, `tmux/`: the whole folder, new files too (not plugins, logs or `*.bak*`)
- zsh, git, lazygit, k9s, hunk, herdr, claude: only the config files listed there
- To add an app, follow the comment at the top of `.gitignore`. Allow single files, not the whole folder, if it may hold tokens.
- `nvim/lazy-lock.json` is left out on purpose: every machine gets the newest plugins.

## Good to know

- `~/.zshrc` is a link to `zsh/.zshrc`. Anything for one machine only goes in `~/.zshrc.local` (not in the repo).
- `~/.claude/CLAUDE.md` (my instructions for Claude Code, every project) is a link to `claude/CLAUDE.md`.
- `~/.claude/statusline-command.sh` is a link too. A new machine also needs this in `~/.claude/settings.json`:
  `"statusLine": {"type": "command", "command": "bash ~/.claude/statusline-command.sh"}`
- Claude's own settings, history and login stay in `~/.claude`, not in this repo.
- Git settings are in `git/config`, name and email in `git/config.local` and `git/config.github` (not in the repo). Don't create a `~/.gitconfig`, it would override them.
- Handy keys: `Ctrl-R` history, `Ctrl-F` search text in files, `Ctrl-N` open a file, `prefix + g` lazygit popup, `gs` git status, `cd <name>` jumps to a known folder, `zi` picks from a list.
