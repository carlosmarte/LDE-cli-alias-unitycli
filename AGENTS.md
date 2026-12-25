# AGENTS.md

Instructions for AI coding agents working in or with this repository.

## What this repo is

A single shell file, `unity.sh`, that defines `uc*` aliases and four small functions around the
Unity CLI (`unity`). There is no build, no tests, and no dependencies. See `README.md` for what
each shortcut does.

## Task: install `unity.sh` into the user's `~/.zshrc`

**Do not download, write, or edit anything until the user has confirmed the plan in step 2.**

### 1. Decide the install path

Default: `/Users/Shared/LDE/cli-aliases/unity.sh`, unless the user names another location. The
directory may not exist yet.

### 2. Ask and confirm

Present the plan in one short message and wait for an explicit yes. State:

1. The source: `https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-unitycli/main/unity.sh`,
   or the local checkout.
2. The destination, and whether an existing file there will be overwritten.
3. That a guarded `source` line will be appended to `~/.zshrc`, unless it already loads the
   destination directly or through a loop over that directory.
4. Any overlap with other alias files. Check with
   `grep -nE 'alias uc[a-z]*=|^uc[a-z]*\(\)' ~/.zshrc "$(dirname "$DEST")"/*.sh`. Whichever file is
   sourced last wins.

If the user declines or does not answer, stop.

### 3. Pull the file

```sh
mkdir -p "$(dirname "$DEST")"
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-unitycli/main/unity.sh -o "$DEST"
```

Copying from a local checkout is fine. If `curl` fails, report it and stop; do not write the
aliases from memory. The file should contain only comments, the `UNITY_CLI_BIN` and
`UC_EVIDENCE_DIR` assignments, `alias uc...` lines, one `unalias` line, and the functions `ucpf`,
`ucef`, `uctf` and `uclcf`. If it contains anything else, stop and show it to the user.

### 4. Wire it into `~/.zshrc`

Check with `grep -nE 'unity\.sh|cli-aliases' ~/.zshrc`. If the destination is not loaded yet, append
(with the real path):

```sh
cat >> ~/.zshrc <<'ZSH'

# LDE-cli-alias-unitycli aliases
[ -f /Users/Shared/LDE/cli-aliases/unity.sh ] && source /Users/Shared/LDE/cli-aliases/unity.sh
ZSH
```

Append only. Do not rewrite other content or touch other shell files unless asked.

### 5. Check the prerequisites

Run `command -v unity || ls -l ~/.unity/bin/unity` and `command -v fzf`. If the CLI is missing, the
aliases load but cannot run. If `fzf` is missing, `ucpf` and `ucef` print a list instead of opening
a picker. Do not install either unless the user asks.

### 6. Verify

```sh
zsh -fc 'source "$1" && alias | grep -cE "^uc" && whence -w ucpf ucef uctf uclcf' _ "$DEST"
```

Expect `69`, followed by four lines ending in `function`. Then tell the user to open a new terminal
and try `ucv` and `ucel`. To verify, run only shortcuts that read, never one from the README's
"These change something" list, nor a build, a test or a live Editor command.

## Task: update or uninstall

Confirm first. To update, repeat steps 3 and 6. To uninstall, remove the block added in step 4 and
delete the destination file.

## Using the shortcuts as an agent

Aliases are not loaded in non-interactive shells. Run the underlying command from the README
tables instead. For the functions, source `unity.sh` in the same command. Ask before installing or
uninstalling an Editor, signing in or out, cleaning or upgrading a project, or closing an Editor.

## Editing `unity.sh`

- Keep the naming matrix: `uc`, then the domain, then the action. Never define `unity` itself.
- Keep each alias on one line, single-quoted, followed by three spaces and a `#` comment.
- Use a function only when an alias cannot do the job, and add its name to the `unalias` line.
- In functions that parse output, pass `--format` explicitly: the CLI's default depends on whether
  stdout is a terminal.
- Do not put a `--` fence in a live Editor alias. It would stop a user's `--project-path` from
  reaching the CLI.
- The file must keep working in zsh and in bash 3.2.
- Check commands and flags against `unity commands --json` or `unity <command> --help`. Live
  Editor commands are not in that manifest; check them with `unity command` against an open Editor.
- Keep the README tables and the alias count in step 6 in sync with the file.
