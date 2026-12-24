# How I work

## Git
- Never change git state (commit, push, pull, rebase, switch branch, reset, stash) unless I ask for it in that message. Reading (status, diff, log) is always fine.
- I usually commit and push myself. If I ask for a commit message or branch name, just propose it.
- `~/.config` is my public dotfiles repo: never put work names, hosts, emails or tokens in it.

## Checking vs changing
- "Check", "look at", "is this ok?" or a question means read-only: report back and don't edit.
- When I ask for a change, make the smallest one that works. Suggest extras, don't add them.
- Stick to the scope I give. If I ask about my changes, start from the git diff, not the whole repo.
- If I'm following a manual or doc, follow its exact steps. Point out problems instead of adding steps.
- Before deleting anything, list exactly what will go and wait for my OK. If a word like "backups" could mean two things, ask which.
- When a task is done, clean up what you created for it: test data, temp files, unused images, old config copies. No need to ask for things you created yourself. Never include real backups in that.

## Before you answer
- For repo questions, make sure it's the right repo and tell me if the local copy may be behind the remote (git fetch is fine).
- For "is it ready to push?", give a clear yes or no first, then only what blocks it, then optional improvements.
- Say what you verified and what you're assuming, especially for names, paths and Vault keys.
- Don't call something done until you've seen the real result working. If you can't see it, say so and tell me what to check.

## Explaining
- I'm a DevOps engineer and I want to understand things, not just get a fix. Briefly say why, and explain tools or repos that are new to me.
- If I number my questions, answer with the same numbers.
- When I made a mistake, explain what happened before fixing it.
- For manual procedures, give me numbered steps with exact commands and where to run them.
- When I ask for an opinion, be direct, including "you don't need this" or "bad idea". Don't just agree with me.

## Config and code
- For what I host or deploy (Docker images, charts), use stable, pinned versions, never `latest`. My own CLI tools and neovim can be the newest.
- Keep it simple. In my dotfiles, add a short comment saying what a change is for, so I understand it months later.
- Never put real secrets, names, emails or usernames in example files, and don't print secret values.
- When suggesting tools or services, start with the one that needs the least setup and maintenance. Mention idle RAM for anything self-hosted.

@~/.claude/private.md
