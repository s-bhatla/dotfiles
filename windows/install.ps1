# install.ps1: Windows setup. Adds zproj to PowerShell, and installs agent-diff for
# VS Code, vscode-neovim, omp and Claude Code. Each agent-diff step skips a tool you do not have.
# Run in PowerShell: .\windows\install.ps1   You can run it again.
$ErrorActionPreference = 'Stop'

function Log($msg) { Write-Host "[dotfiles] $msg" -ForegroundColor Green }
function Skip($msg) { Write-Host "    skipped: $msg" -ForegroundColor Yellow }
# Native commands do not throw on failure, so check each exit code.
function Check($what) { if ($LASTEXITCODE) { throw "$what failed with exit code $LASTEXITCODE" } }
function Has($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

# --- PowerShell profile: zproj ---
# $PROFILE dot-sources profile.ps1, so edits to it land in the repo.

$line = ". '" + ((Join-Path $PSScriptRoot 'profile.ps1') -replace "'", "''") + "'"
Log "PowerShell profile: $PROFILE"
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Force $PROFILE | Out-Null }
if (!(Select-String -Path $PROFILE -SimpleMatch $line -Quiet)) {
    Add-Content $PROFILE "`n# dotfiles: zproj`n$line"
}
if (!(Has zoxide)) { Write-Host '    zproj needs zoxide: winget install ajeetdsouza.zoxide' -ForegroundColor Yellow }

# --- agent-diff: VS Code review of each omp / Claude Code run ---
# https://github.com/s-bhatla/agent-diff. The VS Code extension and the Neovim mappings come from there.
# Its sh script and omp extension do not run on Windows, so this folder has Windows versions of both.

if (!(Has node)) { throw 'agent-diff: install Node.js first' }
$bin = Join-Path $HOME '.local\bin'
$script = Join-Path $bin 'agent-diff.mjs'
$src = Join-Path ([IO.Path]::GetTempPath()) "agent-diff-$PID"
git clone -q --depth 1 https://github.com/s-bhatla/agent-diff $src; Check 'git clone agent-diff'
try {
    Log "1/5 Script: $script"
    New-Item -ItemType Directory -Force $bin | Out-Null
    Copy-Item (Join-Path $PSScriptRoot 'agent-diff\agent-diff.mjs') $script

    Log '2/5 VS Code extension'
    $hasCode = Has code
    if ($hasCode) {
        Push-Location (Join-Path $src 'vscode')
        try {
            npx --yes --loglevel=error '@vscode/vsce@3' package --skip-license --allow-missing-repository -o ..\agent-diff.vsix | Out-Null
            Check 'vsce package'
        } finally { Pop-Location }
        code --install-extension (Join-Path $src 'agent-diff.vsix') --force; Check 'code --install-extension'
    } else { Skip "the 'code' command is not on PATH" }

    # vscode-neovim sends the arrows of normal mode to Neovim, so the review keys need a Neovim mapping too.
    # Neovim runs each plugin\*.lua file of its site folder at startup. On Windows that is stdpath('data')\site.
    $appName = if ($env:NVIM_APPNAME) { $env:NVIM_APPNAME } else { 'nvim' }
    $dataHome = if ($env:XDG_DATA_HOME) { $env:XDG_DATA_HOME } else { $env:LOCALAPPDATA }
    $nvimSite = Join-Path $dataHome "$appName-data\site\plugin"
    Log "3/5 Neovim mappings for vscode-neovim: $nvimSite\agent-diff.lua"
    if ((Has nvim) -or ($hasCode -and (code --list-extensions) -contains 'asvetliakov.vscode-neovim')) {
        New-Item -ItemType Directory -Force $nvimSite | Out-Null
        Copy-Item (Join-Path $src 'nvim\agent-diff.lua') $nvimSite
    } else { Skip 'neither nvim nor vscode-neovim found' }

    Log '4/5 omp extension'
    $ompAgent = Join-Path $HOME '.omp\agent'
    if (Test-Path $ompAgent) {
        New-Item -ItemType Directory -Force (Join-Path $ompAgent 'extensions') | Out-Null
        Copy-Item (Join-Path $PSScriptRoot 'agent-diff\agent-diff.ts') (Join-Path $ompAgent 'extensions')
    } else { Skip '~\.omp\agent not found' }

    Log '5/5 Claude Code hooks'
    $claude = Join-Path $HOME '.claude'
    if (Test-Path $claude) {
        # Adds the hooks once. Keeps your other hooks. Backs up the old file to settings.json.bak.
        # No double quotes in the JS: Windows PowerShell drops them from native arguments.
        node -e @'
const fs = require('fs');
const [file, script] = process.argv.slice(1);
let s = {};
if (fs.existsSync(file)) {
  fs.copyFileSync(file, file + '.bak');
  s = JSON.parse(fs.readFileSync(file, 'utf8'));
}
// Forward slashes: the command works in cmd and in Git Bash.
const command = (cmd) => [{ hooks: [{ type: 'command', command: `node ${JSON.stringify(script.replace(/\\/g, '/'))} ${cmd}` }] }];
s.hooks ??= {};
for (const [event, groups] of [['UserPromptSubmit', command('snapshot')], ['Stop', command('done')]]) {
  const list = (s.hooks[event] ??= []);
  if (!JSON.stringify(list).includes('agent-diff')) list.push(...groups);
}
fs.writeFileSync(file, JSON.stringify(s, null, 2) + '\n');
'@ (Join-Path $claude 'settings.json') $script
        Check 'Claude Code hooks'
    } else { Skip '~\.claude not found' }
} finally {
    Remove-Item -Recurse -Force $src
}

Log 'Done. Open a new PowerShell for zproj, and reload your VS Code windows for agent-diff.'
