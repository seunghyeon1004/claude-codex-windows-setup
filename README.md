# claude-codex-windows-setup

[![test](https://github.com/seunghyeon1004/claude-codex-windows-setup/actions/workflows/test.yml/badge.svg)](https://github.com/seunghyeon1004/claude-codex-windows-setup/actions/workflows/test.yml) [한국어](README.ko.md)

One paste in PowerShell, and `claude` and `codex` both run from Git Bash on Windows.

```powershell
irm https://raw.githubusercontent.com/seunghyeon1004/claude-codex-windows-setup/main/setup.ps1 | iex
```

Use a normal PowerShell window, not an administrator one. Windows may ask for approval when Git or Node.js installs. When it finishes, open **Git Bash** from the Start menu and run `claude` or `codex` to sign in.

You are running a script from the internet, so [read it first](setup.ps1). It is one short file.

## What it does

| Step | Skipped when |
| --- | --- |
| Allows local PowerShell scripts for your user (`RemoteSigned`) | never, but it changes nothing if already set |
| Installs Git for Windows with winget | Git Bash is already there |
| Installs Node.js LTS with winget | `node` is on PATH |
| Installs Claude Code with Anthropic's installer, or npm if that fails | `claude` is on PATH |
| Points `CLAUDE_CODE_GIT_BASH_PATH` at your Git Bash | never |
| Installs Codex CLI with npm | `codex` is on PATH |
| Adds both tools to PATH for Windows and for Git Bash (`~/.bashrc`, and a `~/.bash_profile` that loads it if you have none) | already added |
| Sets `init.defaultBranch=main` and `core.autocrlf=true` | you already have your own value |

You can run it again at any time.

## How it is tested

GitHub Actions runs the real installer on Windows on every push and once a week, so a change upstream shows up here first. It starts from two states, a machine that already has Git and Node.js and one where both were removed, in both Windows PowerShell 5.1 and PowerShell 7. Each run installs, installs again, then opens a new Git Bash login shell and checks that `git`, `node`, `npm`, `claude` and `codex` all start.

Not covered: signing in, Windows 10, ARM machines, and company PCs where winget or script execution is blocked by policy.

## If something goes wrong

- **`winget not found`**: install "App Installer" from the Microsoft Store, then run it again.
- **`node not found`** right after installing: open a new PowerShell window and run it again.
- **`claude` works in PowerShell but not in Git Bash**: close every Git Bash window and open a new one. If it still fails, run `bash -l verify.sh` from this repo and open an issue with the output.

## Undo

```powershell
npm uninstall -g @openai/codex
Remove-Item "$HOME\.local\bin\claude.exe", "$HOME\.local\share\claude" -Recurse -Force
[Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', $null, 'User')
```

Then delete the block between `# >>> win-dev-setup >>>` and `# <<< win-dev-setup <<<` in `~/.bashrc`. If the script created `~/.bash_profile`, it holds only the lines that load `~/.bashrc`, and you can delete it. Git and Node.js uninstall from Windows Settings.

Unofficial. Not affiliated with Anthropic or OpenAI. MIT licensed.
