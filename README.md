# LDE-cli-alias-unitycli

Shell aliases around the [Unity CLI](https://docs.unity.com/) (`unity`), so the daily project,
Editor, build and test commands are a few keystrokes: open and check a project, install an Editor,
build, run tests while keeping the report, and drive a running Editor. Everything lives in a single
file, [`unity.sh`](unity.sh), and works in zsh and bash.

This is the Unity counterpart of
[LDE-cli-alias-xcode](https://github.com/carlosmarte/LDE-cli-alias-xcode) and follows the same
layout.

## Naming matrix

Shortcuts start with `uc` (Unity CLI), then a domain prefix, then an action. Nothing redefines
`unity`, so scripts and CI keep working.

| Prefix | Domain |
|---|---|
| `ucp*` | Project |
| `uce*` | Editor installs |
| `ucb*` | Build and batch run |
| `uct*` | Test |
| `ucl*` | Live (running) Editor |
| `uck*` | Pipeline package |
| `ucs*` | Source control |
| `uca*` | Account and license |
| `ucd*` | Diagnostics and docs |
| `ucv`, `ucg`, `ucup`, `ucupc` | The CLI itself |

Common action suffixes: `l` list, `j` JSON, `f` function (an `fzf` picker or one that writes
evidence files).

## A full pass

```sh
ucel                                   # installed Editors
ucpn MyGame --template 3d --no-cloud   # create a project
cd MyGame
ucpv                                   # integrity check
ucki                                   # add the Pipeline package, needed by ucl*
ucpo --until-ready                     # open it and wait for the Editor

uclr                                   # recompile and report errors
uclp && uclw                           # enter Play mode, wait for the Editor to reconnect
uclcf                                  # timestamped screenshot
uclge                                  # console errors
uclx                                   # leave Play mode
ucpq .                                 # quit the Editor unless scenes are unsaved

uctf --mode EditMode                   # run tests and keep the report
ucbm -o ./Builds/MyGame.app            # macOS build
ucbr                                   # launch it
```

`unity projects create` links a new project to Unity Cloud by default when you are signed in, so
the example passes `--no-cloud`.

### Piping

When stdout is not a terminal the CLI prints tab-separated values. Pass `--json` for JSON:

```sh
ucelj | jq -r '.data.items[].version'
tail -n 200 ./evidence/tests/test.log | clq "Identify the root cause and the minimal fix"
```

`clq` comes from [LDE-cli-alias-claude](https://github.com/carlosmarte/LDE-cli-alias-claude).

## Aliases

`unity` below stands for `$UNITY_CLI_BIN`. Every alias passes extra arguments through.

### Project

| Alias | Runs | What it does |
|---|---|---|
| `ucpl` | `unity projects --all` | Projects registered in the Hub |
| `ucplj` | `unity projects --all --json` | The same, as JSON |
| `ucpi` | `unity projects info` | Details of one project |
| `ucpo` | `unity open` | Open with the matching Editor: ucpo [name-or-path] |
| `ucpq` | `unity close --if-saved` | Quit its Editor unless scenes are unsaved: ucpq &lt;project> |
| `ucpn` | `unity projects create` | New project: ucpn MyGame --template 3d |
| `ucpa` | `unity projects add` | Register an existing folder: ucpa &lt;path> |
| `ucpv` | `unity projects verify` | Integrity check without launching the Editor |
| `ucpr` | `unity projects require` | Check the required Editor, offer to install it |
| `ucpu` | `unity projects upgrade` | Move to another Editor: ucpu --to &lt;version> |
| `ucps` | `unity projects size` | Disk usage by folder |
| `ucpcd` | `unity projects clean --dry-run` | Cache folders ucpc would delete |
| `ucpc` | `unity projects clean` | Delete Library, Temp, Logs and similar (asks first) |
| `ucpt` | `unity templates` | Project templates |

### Editor Installs

| Alias | Runs | What it does |
|---|---|---|
| `ucel` | `unity editors --installed` | Installed Editors |
| `ucelj` | `unity editors --installed --json` | The same, as JSON |
| `ucea` | `unity releases --lts` | LTS releases available to install |
| `ucer` | `unity editors running` | Running Editors and their projects |
| `uced` | `unity editors default` | Show or set the default Editor: uced [version] |
| `ucei` | `unity install` | Install an Editor: ucei &lt;version> -m &lt;module> |
| `uceu` | `unity uninstall` | Uninstall an Editor: uceu &lt;version> |
| `ucem` | `unity modules` | Modules of an Editor: ucem &lt;version> |
| `ucemi` | `unity install-modules` | Add modules: ucemi --editor-version &lt;version> -m &lt;module> |

### Build & Batch Run

| Alias | Runs | What it does |
|---|---|---|
| `ucb` | `unity build` | Build: ucb --target &lt;target> or ucb --profile &lt;profile> |
| `ucbm` | `unity build --target StandaloneOSX` | MacOS build: ucbm -o &lt;path> |
| `ucbw` | `unity build --target StandaloneWindows64` | Windows build: ucbw -o &lt;path> |
| `ucbx` | `unity build --target StandaloneLinux64` | Linux build: ucbx -o &lt;path> |
| `ucbt` | `unity build --list-targets` | Valid --target values |
| `ucbp` | `unity build --list-profiles` | Build profiles in the project |
| `ucbr` | `unity build run` | Launch the last successful build |
| `ucbh` | `unity run` | Headless Editor run: ucbh -- -executeMethod Builder.Build |

### Test

| Alias | Runs | What it does |
|---|---|---|
| `uct` | `unity test` | Run tests on the Editor's default platform |
| `ucte` | `unity test --mode EditMode` | EditMode tests |
| `uctp` | `unity test --mode PlayMode` | PlayMode tests |
| `uctr` | `unity test --rerun-failed` | Only the tests that failed last time |
| `ucta` | `unity test --affected` | Only tests reached by uncommitted changes |
| `uctc` | `unity test --coverage` | With coverage (needs the Code Coverage package) |
| `uctw` | `unity watch test` | Re-run affected tests on every file change |

### Live Editor

| Alias | Runs | What it does |
|---|---|---|
| `ucls` | `unity status` | Connected Editors and their state |
| `uclsj` | `unity status --json` | The same, as JSON |
| `uclw` | `unity status --until-ready` | Wait until the Editor is ready |
| `uclc` | `unity command` | Run an Editor command; lists them without arguments |
| `uclq` | `unity command --query` | Search Editor commands: uclq screenshot |
| `ucle` | `unity command script eval` | Run C#: ucle 'return Application.unityVersion;' |
| `uclr` | `unity recompile` | Recompile scripts and report compile errors |
| `uclp` | `unity command editor.playmode start` | Enter Play mode |
| `uclx` | `unity command editor.playmode stop` | Leave Play mode |
| `uclg` | `unity command console get --tail 50` | Last 50 console entries |
| `uclge` | `unity command console get --tail 50 --level error` | Errors and exceptions only |

### Pipeline Package

| Alias | Runs | What it does |
|---|---|---|
| `uckl` | `unity pipeline editors` | Editors and their Pipeline package status |
| `ucki` | `unity pipeline install` | Add the package to the project here |
| `ucku` | `unity pipeline upgrade` | Upgrade the package |

### Source Control

| Alias | Runs | What it does |
|---|---|---|
| `ucs` | `unity vcs status` | Changes grouped by meaning, with .meta pairing problems |
| `ucsd` | `unity vcs doctor` | Check ignore rules, LFS patterns and settings |

### Account & License

| Alias | Runs | What it does |
|---|---|---|
| `ucas` | `unity auth status` | Whether you are signed in |
| `ucaa` | `unity auth accounts` | Stored accounts |
| `ucai` | `unity auth login` | Sign in (opens the browser) |
| `ucao` | `unity auth logout` | Sign out |
| `ucal` | `unity license status` | License state |

### Diagnostics & Docs

| Alias | Runs | What it does |
|---|---|---|
| `ucd` | `unity doctor` | CLI environment report |
| `ucdp` | `unity doctor --ci` | Preflight: non-zero exit if builds or tests cannot run |
| `ucdl` | `unity logs` | Hub log |
| `ucdw` | `unity logs --follow` | Follow the Hub log |
| `ucdh` | `unity cache info` | Download cache location and size |
| `ucdo` | `unity docs` | Open the scripting reference: ucdo Rigidbody |

### The CLI Itself

| Alias | Runs | What it does |
|---|---|---|
| `ucv` | `unity version` | CLI version and build information |
| `ucg` | `unity commands --grep` | Find a command: ucg license |
| `ucupc` | `unity self-update --check` | Check for a CLI update |
| `ucup` | `unity self-update` | Update the CLI |

## Functions

| Function | What it does |
|---|---|
| `ucpf [open args]` | Pipes the Hub projects into `fzf` and opens the selected one. Without `fzf` it prints the list. |
| `ucef [install args]` | Pipes the LTS releases into `fzf` and installs the selected one. Without `fzf` it prints the list. |
| `uctf [test args]` | Runs `unity test`, writing the NUnit report to `./evidence/tests/test-results.xml` and the full output to `./evidence/tests/test.log`. Returns the CLI's exit status. |
| `uclcf [capture args]` | Saves a screenshot from the running Editor to `./evidence/screenshots/<YYYYmmdd-HHMMSS>.png` and prints the path. |

## Things to know

- **`ucl*` needs a running Editor with the Pipeline package.** `ucki` adds it to the project
  (Unity 6 or later). With several Editors open, add `--project-path <path>`.
- **`ucle`, `uclp`, `uclx`, `uclg`, `uclge` and `uclcf` call commands supplied by that package,**
  not by the CLI, so names can differ between package versions. `uclc` lists what yours has.
- **`uct*` starts its own batch Editor** and refuses a project that is already open.
- **`uctf` exit status:** `0` passed, `8` tests failed, `6` no verdict (a compile error, for
  example). After a `6`, any report in the folder is from an earlier run.
- **`uctr` and `ucta` read an earlier report,** `test-results.xml` in the current directory by
  default. After `uctf`, use `uctf --rerun-failed`, or pass `--output` with the evidence path.
- **`ucpq` is safer than `unity close`,** which discards unsaved work. It adds `--if-saved`.
- **Only the desktop targets (`ucbm`, `ucbw`, `ucbx`) build without setup.** Others need
  `--profile` or `--execute-method`; `ucbt` shows which.
- **These change something:** `ucpn`, `ucpa`, `ucpr`, `ucpu`, `ucpc`, `ucei`, `ucef`, `uceu`,
  `ucemi`, `ucki`, `ucku`, `ucai`, `ucao`, `ucup`, and `uced` with a version. `ucle` runs any C#
  you give it. Builds, tests and evidence functions write files.

Not aliased, because they are rare or better typed in full: `collaboration`, `cloud`, `assets`,
`config`, `context`, `plugin`, `mcp`, `setup`, `skill`, `job`, `ci`, `license activate`,
`license return` and `self-uninstall`. Use `ucg <term>` to find a command.

## Configuration

Set a variable before the file is sourced to override it.

| Variable | Default | Purpose |
|---|---|---|
| `UNITY_CLI_BIN` | `unity` from `PATH`; `~/.unity/bin/unity` if it is not on `PATH` but exists there | The Unity CLI executable. |
| `UC_EVIDENCE_DIR` | `./evidence` | Where `uctf` and `uclcf` write. Relative paths resolve against the current directory. |

## Requirements

- The Unity CLI. Checked against 1.0.1.
- Optional: [`fzf`](https://github.com/junegunn/fzf) for the `ucpf` and `ucef` pickers.

## Install

```sh
mkdir -p /Users/Shared/LDE/cli-aliases
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-unitycli/main/unity.sh \
  -o /Users/Shared/LDE/cli-aliases/unity.sh

# add the shared loader to ~/.zshrc, unless it is already there
grep -qF '>>> LDE cli-aliases loader >>>' ~/.zshrc || cat >> ~/.zshrc <<'ZSH'

# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
ZSH

source ~/.zshrc
```

Or source `unity.sh` straight from a checkout.

### The `~/.zshrc` loader

One loader block in `~/.zshrc` serves every `LDE-cli-alias-*` repo. It sources each `*.sh` file in
`/Users/Shared/LDE/cli-aliases/`, so adding another alias file needs no further `~/.zshrc` edit:

```zsh
# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
```

> [!WARNING]
> - **Add it once.** The block is shared by all `LDE-cli-alias-*` repos. Do not add one per repo.
> - **Remove older single-file lines.** If `~/.zshrc` still has a line such as
>   `[ -f /Users/Shared/LDE/cli-aliases/unity.sh ] && source ...`, delete it, or the file loads twice.
> - **Every `*.sh` file in the folder runs in every new terminal.** Keep only files you trust there,
>   and do not make the folder writable by other users. Other file types are ignored.
> - **Name clashes: the last file wins.** Files load in alphabetical order, so if two define the
>   same name, the later filename takes effect.
> - **Keep the files fast.** A command that runs while a file loads, such as `$(brew --prefix)` or
>   `eval "$(tool init)"`, slows down every new terminal. Put it inside a function instead.
> - **zsh only.** `(N)` is a syntax error in bash. In `~/.bashrc`, use the version below.

```bash
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh; do
  if [ -f "$_lde_alias_file" ]; then source "$_lde_alias_file"; fi
done
unset _lde_alias_file
```

[`AGENTS.md`](AGENTS.md) has the same procedure for a coding agent, with a confirmation step.

**Update:** re-run the `curl` command, then open a new shell.
**Uninstall:** delete the file. Leave the loader in `~/.zshrc`, because other `LDE-cli-alias-*` files use it.

## Verify

```sh
alias | grep -E '^uc'
ucv
ucel
```

## License

[MIT](LICENSE)
