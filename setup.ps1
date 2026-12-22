# Git for Windows (Git Bash) + Node.js LTS + Claude Code + Codex CLI, ready to use from Git Bash.
# Run in PowerShell as a normal user. Windows may ask for approval when Git or Node.js installs.
# Safe to run again: anything already installed or configured is left alone.
# https://github.com/seunghyeon1004/claude-codex-windows-setup

& {
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

function Step($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "    OK  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "    !!  $m" -ForegroundColor Yellow }
function Has($c)  { [bool](Get-Command $c -ErrorAction SilentlyContinue) }

function Refresh-Path {
    $m = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $u = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$m;$u"
}
function Add-UserPath($dir) {
    $u = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (-not $u) { $u = '' }
    $parts = $u -split ';' | Where-Object { $_ -ne '' }
    if ($parts -notcontains $dir) {
        [Environment]::SetEnvironmentVariable('Path', (($parts + $dir) -join ';'), 'User')
        Ok "added to user PATH: $dir"
    }
    Refresh-Path
}
function Winget-Install($id) {
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
    Refresh-Path
}
function Find-GitBash {
    $c = @("$env:ProgramFiles\Git\bin\bash.exe",
           "${env:ProgramFiles(x86)}\Git\bin\bash.exe",
           "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe")
    foreach ($p in $c) { if ($p -and (Test-Path $p)) { return $p } }
    return $null
}

# 0. winget
Step 'Checking winget'
if (-not (Has winget)) {
    Warn 'winget not found. Install "App Installer" from Microsoft Store, then run this again.'
    return
}
Ok 'winget found'

# 1. PowerShell script policy (so npm-installed claude/codex also run in PowerShell)
Step 'Allowing local scripts for this user (RemoteSigned)'
try { Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force -ErrorAction Stop; Ok 'done' }
catch { Warn "could not change policy: $($_.Exception.Message)" }

# 2. Git for Windows (includes Git Bash)
Step 'Git for Windows (Git Bash)'
$bash = Find-GitBash
if (-not $bash) { Winget-Install 'Git.Git'; $bash = Find-GitBash }
if ($bash) { Ok "Git Bash: $bash" } else { Warn 'Git Bash not found after install. Install from https://git-scm.com and run again.'; return }

# 3. Node.js LTS (needed for Codex)
Step 'Node.js LTS'
if (-not (Has node)) { Winget-Install 'OpenJS.NodeJS.LTS' }
if (Has node) { Ok "node $(node -v)" } else { Warn 'node not found. Close this window, open a new PowerShell and run the script again.'; return }
Add-UserPath "$env:APPDATA\npm"

# 4. Claude Code (official native installer, npm as fallback)
Step 'Claude Code'
$env:CLAUDE_CODE_GIT_BASH_PATH = $bash
[Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', $bash, 'User')
Ok "CLAUDE_CODE_GIT_BASH_PATH = $bash"
if (-not (Has claude)) {
    $tmp = Join-Path $env:TEMP 'claude-install.ps1'
    try {
        Invoke-RestMethod -Uri 'https://claude.ai/install.ps1' -OutFile $tmp -ErrorAction Stop
        powershell -NoProfile -ExecutionPolicy Bypass -File $tmp
    } catch { Warn "native installer failed: $($_.Exception.Message)" }
    Remove-Item $tmp -ErrorAction SilentlyContinue
}
Add-UserPath "$env:USERPROFILE\.local\bin"
if (-not (Has claude)) {
    Warn 'trying npm install instead'
    npm.cmd install -g @anthropic-ai/claude-code
    Refresh-Path
}
if (Has claude) { Ok 'claude installed' } else { Warn 'claude not found' }

# 5. Codex CLI
Step 'Codex CLI'
if (-not (Has codex)) { npm.cmd install -g @openai/codex; Refresh-Path }
if (Has codex) { Ok 'codex installed' } else { Warn 'codex not found' }

# 6. Git Bash profile (PATH for claude/codex, UTF-8)
Step 'Configuring Git Bash (~/.bashrc, ~/.bash_profile)'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$rc = Join-Path $env:USERPROFILE '.bashrc'
$prof = Join-Path $env:USERPROFILE '.bash_profile'
$block = @'
# >>> win-dev-setup >>>
export PATH="$HOME/.local/bin:$(cygpath -u "$APPDATA")/npm:$PATH"
# <<< win-dev-setup <<<
'@
$old = ''
if (Test-Path $rc) { $old = [IO.File]::ReadAllText($rc) }
if ($old -notmatch 'win-dev-setup') {
    [IO.File]::WriteAllText($rc, ($old.TrimEnd() + "`n`n" + $block + "`n").TrimStart().Replace("`r`n", "`n"), $utf8)
    Ok "updated $rc"
} else { Ok '.bashrc already configured' }
if (-not (Test-Path $prof)) {
    [IO.File]::WriteAllText($prof, "test -f ~/.bashrc && . ~/.bashrc`n", $utf8)
    Ok "created $prof"
}

# 7. Git basics
Step 'Git defaults'
foreach ($kv in @(@('init.defaultBranch', 'main'), @('core.autocrlf', 'true'))) {
    $cur = git config --global --get $kv[0]
    if ($cur) { Ok "$($kv[0]) is already $cur, left as is" }
    else { git config --global $kv[0] $kv[1]; Ok "$($kv[0]) = $($kv[1])" }
}

# 8. Check inside Git Bash
Step 'Checking versions inside Git Bash'
& $bash -lc 'for c in git node npm claude codex; do echo == $c; $c --version 2>&1 | head -1; done'

$missing = @('git', 'node', 'claude', 'codex') | Where-Object { -not (Has $_) }
if ($missing) {
    Warn "not ready yet: $($missing -join ', '). Open a new PowerShell window and run this again."
    return
}
Write-Host "`nAll done. Open 'Git Bash' from the Start menu, then run:" -ForegroundColor Green
Write-Host '   claude     (first run: log in with your Claude account)'
Write-Host '   codex      (first run: sign in with ChatGPT)'
}
