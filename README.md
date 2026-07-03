# claude-statusline

A [Claude Code](https://claude.com/claude-code) status line that shows the model
plus your current-session (5h) and weekly (7d) usage limits:

```
[Opus 4.8] session: 12% (resets in 3h 41m) | weekly: 46% (resets in 4d 2h)
```

`rate_limits` are provided by Claude Code only on Pro/Max plans, and only after
the first API response of a session. Before that (or on other plans) it degrades
gracefully to the session cost:

```
[Opus 4.8] usage pending... | $0.00 this session
```

## Requirements

- [`jq`](https://jqlang.github.io/jq/) (`apt install jq` / `brew install jq`)

## Install

Clone somewhere stable and run the installer. It symlinks the script into
`~/.claude/` (so `git pull` updates it live) and patches `~/.claude/settings.json`:

```bash
git clone https://github.com/ppeble/claude-statusline.git ~/dev/ppeble/claude-statusline
cd ~/dev/ppeble/claude-statusline
./install.sh
```

Start a new Claude Code session to see it.

## Manual install

If you'd rather not run the script, symlink (or copy) it yourself:

```bash
ln -sfn "$PWD/statusline.sh" ~/.claude/statusline.sh
```

then add this to `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "~/.claude/statusline.sh",
  "padding": 1
}
```

## Update

```bash
cd ~/dev/ppeble/claude-statusline && git pull
```

The symlink means the new version takes effect immediately, no reinstall needed.
