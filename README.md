# csync

Sync your Claude Code config and project history across machines.

If you use Claude Code on multiple machines (say, your laptop and a remote dev server), you've probably noticed there's no built in way to keep your settings, memory, and project context in sync. csync fixes that. It's a small bash script that wraps rsync to selectively sync your `~/.claude` directory over SSH.

## What it syncs

**Always synced** (global config):
Your CLAUDE.md files, settings, plugins, commands, hooks, history, and plans. Everything that makes Claude Code feel like *your* setup.

**Selectively synced** (you pick):
Project specific data lives in `~/.claude/projects/`. You choose which projects to sync through a simple config file. Only those project histories, memory files, and session data get transferred.

**Never synced** (stays local):
Auth tokens (`.claude.json`), debug logs, editor state, and caches. These are machine specific and would cause problems if shared.

## Setup

You'll need two things: SSH access to your remote machine configured in `~/.ssh/config`, and rsync installed on both ends (it ships with macOS and most Linux distros).

**Install:**

```bash
git clone https://github.com/Atif252/csync.git
cd csync
bash install.sh
```

This copies the script to `~/bin`, adds it to your PATH if needed, and creates a default config at `~/.csync.conf`.

**Configure your SSH host:**

Make sure you have an entry in `~/.ssh/config` for your remote machine:

```
Host dev
    HostName 52.xx.xx.xx
    User ubuntu
    IdentityFile ~/.ssh/your-key.pem
```

Then edit `~/.csync.conf` and set the host:

```bash
HOST=dev
```

**Add projects to sync:**

```bash
# See what projects you have
ls ~/.claude/projects/

# Add the ones you want synced
csync add -Users-yourname-projects-my-app
csync add -Users-yourname-projects-my-api
```

## Usage

```bash
# Push your local config to the remote machine
csync push

# Pull remote changes back to your laptop
csync pull

# See what would be synced without actually doing it
csync status

# Auto sync whenever files change (macOS, needs fswatch)
csync watch

# Manage your project list
csync projects              # show configured projects
csync add <project-name>    # add a project
csync remove <project-name> # remove a project
```

## How it works

csync builds a targeted rsync command with include/exclude filters based on your config. When you run `csync push`, it:

1. Reads your `~/.csync.conf` to find the SSH host and project list
2. Syncs all global config files (CLAUDE.md, settings, plugins, etc.)
3. Syncs only the project directories you've listed
4. Skips auth tokens, debug logs, and caches
5. Uses `--update` so it only overwrites files if the source is newer

The `watch` command uses `fswatch` to monitor your `~/.claude` directory and automatically pushes changes as they happen. Install it with `brew install fswatch` on macOS.

## A note on project paths

Claude Code stores project data in path encoded directories. A project at `/Users/alice/code/my-app` gets stored as `~/.claude/projects/-Users-alice-code-my-app/`.

If your local and remote machines have different home directories (which they will), you'll need to create a symlink on the remote so Claude Code can find the project data. For example, if your Mac uses `/Users/alice` and your server uses `/home/alice`:

```bash
# On the remote machine
sudo mkdir -p /Users/alice
sudo chown alice:alice /Users/alice
ln -s /home/alice/code /Users/alice/code
```

Now when you clone repos under `/Users/alice/code/` on the remote, Claude Code will look in the same path encoded directory and find your synced project history.

## Config reference

The config file lives at `~/.csync.conf`:

```bash
# SSH host from ~/.ssh/config
HOST=dev

# Projects to sync (path encoded names from ~/.claude/projects/)
PROJECTS=(
  -Users-alice-code-my-app
  -Users-alice-code-my-api
)
```

You can edit this file directly or use `csync add` and `csync remove`.

## Why not just rsync everything?

You could run `rsync -av ~/.claude/ dev:~/.claude/` and call it a day. But the `~/.claude` directory can grow to over a gigabyte with debug logs, file history, and dozens of project directories you don't need on the remote. csync gives you control over what gets transferred so syncs stay fast and you only move what matters.

## Requirements

Works on macOS and Linux. Needs `bash`, `rsync`, and `ssh`. The `watch` command additionally needs `fswatch` (macOS: `brew install fswatch`, Linux: install from your package manager).

## License

MIT
