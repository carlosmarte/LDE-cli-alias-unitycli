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
3. That the shared loader block (step 4) will be appended to `~/.zshrc`, unless it is already
   there. It sources every `*.sh` file in the directory, not only `unity.sh`, so list any other
   `*.sh` files already present.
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

All `LDE-cli-alias-*` repos share one loader block, which sources every `*.sh` file in
`/Users/Shared/LDE/cli-aliases/`. First check what is already there:

```sh
grep -nE 'unity\.sh|cli-aliases' ~/.zshrc
```

- **The loader, or another loop over that directory, is present:** do not add it again.
- **A line sources only `unity.sh`:** with the loader, the file would load twice. Ask the user
  whether to remove that line, and remove nothing else.
- **No loader:** append it:

```sh
grep -qF '>>> LDE cli-aliases loader >>>' ~/.zshrc || cat >> ~/.zshrc <<'ZSH'

# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
ZSH
```

**Warnings. Tell the user about any that apply:**

- **Add it once.** Never add a second loader or a per-repo `source` line for this directory.
- **Every `*.sh` file in the directory runs in every new terminal.** Name any file there that you
  did not install, and do not make the directory writable by other users.
- **Name clashes: the last file wins.** Files load in alphabetical order.
- **Keep the files fast.** Commands that run while a file loads slow down every new terminal.
- **zsh only.** `(N)` is a syntax error in bash. For `~/.bashrc`, use the bash version in
  `README.md`.

If the user chose a destination outside that directory, the loader will not find it. Append a
guarded line for that file instead: `[ -f "/their/path/unity.sh" ] && source "/their/path/unity.sh"`.

Append only, apart from an older line the user agreed to remove. Do not rewrite or reorder other
content in `~/.zshrc`, and do not touch `~/.zprofile`, `~/.bashrc`, or any other shell file unless
the user asks.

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

Confirm first. To update, repeat steps 3 and 6. To uninstall, delete the
destination file. Leave the loader in `~/.zshrc`, because other
`LDE-cli-alias-*` files use it. Remove only a line that sources `unity.sh` by name, if there is one.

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
