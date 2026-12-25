# Unity CLI (unity) shell shortcuts (zsh / bash). Source this file from ~/.zshrc or ~/.bashrc.

# ------------------------------------------------------------------------------
# Unity CLI — Base Variables (export any of these before sourcing to override)
# ------------------------------------------------------------------------------
if [ -z "${UNITY_CLI_BIN:-}" ]; then
  if ! command -v unity >/dev/null 2>&1 && [ -x "$HOME/.unity/bin/unity" ]; then
    UNITY_CLI_BIN="$HOME/.unity/bin/unity"   # default install that is not on PATH yet
  else
    UNITY_CLI_BIN="unity"   # whatever is on PATH
  fi
fi
UC_EVIDENCE_DIR="${UC_EVIDENCE_DIR:-./evidence}"   # where uctf and uclcf write their output

# Aliases below are single-quoted so the variables expand when the alias runs.
# That keeps argument boundaries intact, including paths that contain spaces.
# Nothing here redefines `unity`, so scripts and CI keep working.

# ------------------------------------------------------------------------------
# Naming Matrix (prefix = domain, suffix = action)
#   ucp*   = Project                uce*   = Editor installs
#   ucb*   = Build and batch run    uct*   = Test
#   ucl*   = Live (running) Editor  uck*   = Pipeline package
#   ucs*   = Source control         uca*   = Account and license
#   ucd*   = Diagnostics and docs
#   ucv / ucg / ucup = the CLI itself
#   Common suffixes: l = list, j = JSON, f = function (picker or evidence-writing)
# ------------------------------------------------------------------------------

# ------------------------------------------------------------------------------
# Project (most default to the project in the current directory)
# ------------------------------------------------------------------------------
alias ucpl='"$UNITY_CLI_BIN" projects --all'   # projects registered in the Hub
alias ucplj='"$UNITY_CLI_BIN" projects --all --json'   # the same, as JSON
alias ucpi='"$UNITY_CLI_BIN" projects info'   # details of one project
alias ucpo='"$UNITY_CLI_BIN" open'   # open with the matching Editor: ucpo [name-or-path]
alias ucpq='"$UNITY_CLI_BIN" close --if-saved'   # quit its Editor unless scenes are unsaved: ucpq <project>
alias ucpn='"$UNITY_CLI_BIN" projects create'   # new project: ucpn MyGame --template 3d
alias ucpa='"$UNITY_CLI_BIN" projects add'   # register an existing folder: ucpa <path>
alias ucpv='"$UNITY_CLI_BIN" projects verify'   # integrity check without launching the Editor
alias ucpr='"$UNITY_CLI_BIN" projects require'   # check the required Editor, offer to install it
alias ucpu='"$UNITY_CLI_BIN" projects upgrade'   # move to another Editor: ucpu --to <version>
alias ucps='"$UNITY_CLI_BIN" projects size'   # disk usage by folder
alias ucpcd='"$UNITY_CLI_BIN" projects clean --dry-run'   # cache folders ucpc would delete
alias ucpc='"$UNITY_CLI_BIN" projects clean'   # delete Library, Temp, Logs and similar (asks first)
alias ucpt='"$UNITY_CLI_BIN" templates'   # project templates

# ------------------------------------------------------------------------------
# Editor Installs
# ------------------------------------------------------------------------------
alias ucel='"$UNITY_CLI_BIN" editors --installed'   # installed Editors
alias ucelj='"$UNITY_CLI_BIN" editors --installed --json'   # the same, as JSON
alias ucea='"$UNITY_CLI_BIN" releases --lts'   # LTS releases available to install
alias ucer='"$UNITY_CLI_BIN" editors running'   # running Editors and their projects
alias uced='"$UNITY_CLI_BIN" editors default'   # show or set the default Editor: uced [version]
alias ucei='"$UNITY_CLI_BIN" install'   # install an Editor: ucei <version> -m <module>
alias uceu='"$UNITY_CLI_BIN" uninstall'   # uninstall an Editor: uceu <version>
alias ucem='"$UNITY_CLI_BIN" modules'   # modules of an Editor: ucem <version>
alias ucemi='"$UNITY_CLI_BIN" install-modules'   # add modules: ucemi --editor-version <version> -m <module>

# ------------------------------------------------------------------------------
# Build & Batch Run
# ------------------------------------------------------------------------------
alias ucb='"$UNITY_CLI_BIN" build'   # build: ucb --target <target> or ucb --profile <profile>
alias ucbm='"$UNITY_CLI_BIN" build --target StandaloneOSX'   # macOS build: ucbm -o <path>
alias ucbw='"$UNITY_CLI_BIN" build --target StandaloneWindows64'   # Windows build: ucbw -o <path>
alias ucbx='"$UNITY_CLI_BIN" build --target StandaloneLinux64'   # Linux build: ucbx -o <path>
alias ucbt='"$UNITY_CLI_BIN" build --list-targets'   # valid --target values
alias ucbp='"$UNITY_CLI_BIN" build --list-profiles'   # build profiles in the project
alias ucbr='"$UNITY_CLI_BIN" build run'   # launch the last successful build
alias ucbh='"$UNITY_CLI_BIN" run'   # headless Editor run: ucbh -- -executeMethod Builder.Build

# ------------------------------------------------------------------------------
# Test (starts its own batch Editor, so the project must not be open)
# ------------------------------------------------------------------------------
alias uct='"$UNITY_CLI_BIN" test'   # run tests on the Editor's default platform
alias ucte='"$UNITY_CLI_BIN" test --mode EditMode'   # EditMode tests
alias uctp='"$UNITY_CLI_BIN" test --mode PlayMode'   # PlayMode tests
alias uctr='"$UNITY_CLI_BIN" test --rerun-failed'   # only the tests that failed last time
alias ucta='"$UNITY_CLI_BIN" test --affected'   # only tests reached by uncommitted changes
alias uctc='"$UNITY_CLI_BIN" test --coverage'   # with coverage (needs the Code Coverage package)
alias uctw='"$UNITY_CLI_BIN" watch test'   # re-run affected tests on every file change

# ------------------------------------------------------------------------------
# Live Editor (needs a running Editor with the Pipeline package, see ucki)
# ------------------------------------------------------------------------------
alias ucls='"$UNITY_CLI_BIN" status'   # connected Editors and their state
alias uclsj='"$UNITY_CLI_BIN" status --json'   # the same, as JSON
alias uclw='"$UNITY_CLI_BIN" status --until-ready'   # wait until the Editor is ready
alias uclc='"$UNITY_CLI_BIN" command'   # run an Editor command; lists them without arguments
alias uclq='"$UNITY_CLI_BIN" command --query'   # search Editor commands: uclq screenshot
alias ucle='"$UNITY_CLI_BIN" command script eval'   # run C#: ucle 'return Application.unityVersion;'
alias uclr='"$UNITY_CLI_BIN" recompile'   # recompile scripts and report compile errors
alias uclp='"$UNITY_CLI_BIN" command editor.playmode start'   # enter Play mode
alias uclx='"$UNITY_CLI_BIN" command editor.playmode stop'   # leave Play mode
alias uclg='"$UNITY_CLI_BIN" command console get --tail 50'   # last 50 console entries
alias uclge='"$UNITY_CLI_BIN" command console get --tail 50 --level error'   # errors and exceptions only

# ------------------------------------------------------------------------------
# Pipeline Package (com.unity.pipeline, what the ucl* shortcuts talk to)
# ------------------------------------------------------------------------------
alias uckl='"$UNITY_CLI_BIN" pipeline editors'   # Editors and their Pipeline package status
alias ucki='"$UNITY_CLI_BIN" pipeline install'   # add the package to the project here
alias ucku='"$UNITY_CLI_BIN" pipeline upgrade'   # upgrade the package

# ------------------------------------------------------------------------------
# Source Control
# ------------------------------------------------------------------------------
alias ucs='"$UNITY_CLI_BIN" vcs status'   # changes grouped by meaning, with .meta pairing problems
alias ucsd='"$UNITY_CLI_BIN" vcs doctor'   # check ignore rules, LFS patterns and settings

# ------------------------------------------------------------------------------
# Account & License
# ------------------------------------------------------------------------------
alias ucas='"$UNITY_CLI_BIN" auth status'   # whether you are signed in
alias ucaa='"$UNITY_CLI_BIN" auth accounts'   # stored accounts
alias ucai='"$UNITY_CLI_BIN" auth login'   # sign in (opens the browser)
alias ucao='"$UNITY_CLI_BIN" auth logout'   # sign out
alias ucal='"$UNITY_CLI_BIN" license status'   # license state

# ------------------------------------------------------------------------------
# Diagnostics & Docs
# ------------------------------------------------------------------------------
alias ucd='"$UNITY_CLI_BIN" doctor'   # CLI environment report
alias ucdp='"$UNITY_CLI_BIN" doctor --ci'   # preflight: non-zero exit if builds or tests cannot run
alias ucdl='"$UNITY_CLI_BIN" logs'   # Hub log
alias ucdw='"$UNITY_CLI_BIN" logs --follow'   # follow the Hub log
alias ucdh='"$UNITY_CLI_BIN" cache info'   # download cache location and size
alias ucdo='"$UNITY_CLI_BIN" docs'   # open the scripting reference: ucdo Rigidbody

# ------------------------------------------------------------------------------
# The CLI Itself
# ------------------------------------------------------------------------------
alias ucv='"$UNITY_CLI_BIN" version'   # CLI version and build information
alias ucg='"$UNITY_CLI_BIN" commands --grep'   # find a command: ucg license
alias ucupc='"$UNITY_CLI_BIN" self-update --check'   # check for a CLI update
alias ucup='"$UNITY_CLI_BIN" self-update'   # update the CLI

# ------------------------------------------------------------------------------
# Smart Functions (fzf pickers and evidence capture)
# ------------------------------------------------------------------------------
# Drop same-named aliases from other alias files, or the definitions below fail to parse.
unalias ucpf ucef uctf uclcf 2>/dev/null

# Fuzzy project open: pick a Hub project with fzf and open it. Arguments go to `unity open`.
# Without fzf it prints the project list instead.
ucpf() {
  local project
  if command -v fzf >/dev/null 2>&1; then
    project=$("$UNITY_CLI_BIN" projects --all --format tsv --no-header \
      | awk 'NF' \
      | fzf --height=45% --reverse --delimiter='\t' --with-nth=1,3,2 --header="Select project to open" \
      | cut -f2)
    if [ -n "$project" ]; then
      "$UNITY_CLI_BIN" open "$project" "$@"
    fi
  else
    "$UNITY_CLI_BIN" projects --all
    printf '\nUsage: ucpo <name-or-path> (install fzf for an interactive picker)\n'
  fi
}

# Fuzzy Editor install: pick an LTS release with fzf and install it. Arguments go to `unity install`.
# Without fzf it prints the release list instead.
ucef() {
  local version
  if command -v fzf >/dev/null 2>&1; then
    version=$("$UNITY_CLI_BIN" releases --lts --format tsv --no-header \
      | awk 'NF' \
      | fzf --height=45% --reverse --header="Select Editor to install (version, stream, lts, installed)" \
      | cut -f1)
    if [ -n "$version" ]; then
      "$UNITY_CLI_BIN" install "$version" "$@"
    fi
  else
    "$UNITY_CLI_BIN" releases --lts
    printf '\nUsage: ucei <version> (install fzf for an interactive picker)\n'
  fi
}

# Run tests and keep the evidence: the NUnit report goes to $UC_EVIDENCE_DIR/tests/test-results.xml
# and the full output to $UC_EVIDENCE_DIR/tests/test.log. Returns the CLI's status: 8 means tests
# failed, 6 means the run never reached a verdict and any report there is from an earlier run.
# Usage: uctf [project] --mode EditMode
uctf() {
  local dir
  mkdir -p "$UC_EVIDENCE_DIR/tests" || return 1
  dir=$(cd "$UC_EVIDENCE_DIR/tests" >/dev/null && pwd) || return 1
  (
    set -o pipefail
    "$UNITY_CLI_BIN" test --format human --output "$dir/test-results.xml" "$@" 2>&1 | tee "$dir/test.log"
  )
}

# Timestamped screenshot of the running Editor in $UC_EVIDENCE_DIR/screenshots. Prints the file path.
# Arguments go to `unity command capture screenshot`: uclcf --width 1920 --height 1080
uclcf() {
  local dir file
  mkdir -p "$UC_EVIDENCE_DIR/screenshots" || return 1
  # Absolute, because the Editor resolves relative paths against the project root.
  dir=$(cd "$UC_EVIDENCE_DIR/screenshots" >/dev/null && pwd) || return 1
  file="$dir/$(date +%Y%m%d-%H%M%S).png"
  "$UNITY_CLI_BIN" command capture screenshot --output-path "$file" "$@" >/dev/null && printf '%s\n' "$file"
}
