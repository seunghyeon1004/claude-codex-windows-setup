# 윈도우에서 Claude Code와 Codex 한 번에 설치하기

[English](README.md)

PowerShell에 한 줄을 붙여 넣으면 Git Bash에서 `claude`와 `codex`를 바로 쓸 수 있습니다.

```powershell
irm https://raw.githubusercontent.com/seunghyeon1004/claude-codex-windows-setup/main/setup.ps1 | iex
```

관리자 창이 아니라 일반 PowerShell 창에서 실행합니다. Git과 Node.js를 설치할 때 윈도우가 허용할지 물을 수 있습니다. 끝나면 시작 메뉴에서 **Git Bash**를 열고 `claude`나 `codex`를 실행해 로그인하면 됩니다.

인터넷에서 받은 스크립트를 실행하는 일이니 [내용을 먼저 읽어 보기 바랍니다](setup.ps1). 짧은 파일 하나입니다.

## 하는 일

- Git for Windows(Git Bash 포함)와 Node.js LTS를 winget으로 설치합니다.
- Claude Code를 공식 설치 프로그램으로 설치하고, 실패하면 npm으로 설치합니다.
- Codex CLI를 npm으로 설치합니다.
- `CLAUDE_CODE_GIT_BASH_PATH`와 PATH, `~/.bashrc`를 설정합니다. `~/.bash_profile`이 없으면 `~/.bashrc`를 불러오는 파일로 새로 만듭니다.
- 현재 사용자에 한해 로컬 PowerShell 스크립트 실행을 허용합니다(`RemoteSigned`).
- git 기본값(`init.defaultBranch`, `core.autocrlf`)은 비어 있을 때만 채웁니다.

이미 설치된 것은 건너뛰므로 여러 번 실행해도 됩니다.

## 테스트

커밋을 푸시할 때마다, 그리고 매주 한 번 GitHub Actions의 윈도우에서 실제로 설치해 봅니다. Git과 Node.js가 이미 있는 상태와 둘 다 지운 상태를 PowerShell 5.1과 7에서 각각 시험합니다. 매번 두 번 연달아 설치한 뒤 새 Git Bash를 열어 `git`, `node`, `npm`, `claude`, `codex`가 모두 실행되는지 확인합니다.

로그인, 윈도우 10, ARM 기기, winget이나 스크립트 실행을 정책으로 막은 회사 PC는 확인하지 못했습니다.

## 안 될 때

- `winget not found`: Microsoft Store에서 "앱 설치 관리자"를 설치한 뒤 다시 실행합니다.
- 설치 직후 `node not found`: 새 PowerShell 창을 열어 다시 실행합니다.
- `claude`가 PowerShell에서는 되는데 Git Bash에서는 안 되면 Git Bash 창을 모두 닫고 새로 엽니다. 그래도 안 되면 이 저장소의 `verify.sh`를 `bash -l verify.sh`로 실행하고, 나온 내용을 이슈에 올려 주면 됩니다.

## 되돌리기

```powershell
npm uninstall -g @openai/codex
Remove-Item "$HOME\.local\bin\claude.exe", "$HOME\.local\share\claude" -Recurse -Force
[Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', $null, 'User')
```

그다음 `~/.bashrc`에서 `# >>> win-dev-setup >>>`와 `# <<< win-dev-setup <<<` 사이를 지웁니다. 스크립트가 만든 `~/.bash_profile`에는 `~/.bashrc`를 불러오는 내용만 있으니 지워도 됩니다. Git과 Node.js는 윈도우 설정에서 제거합니다.

비공식 프로젝트이며 Anthropic이나 OpenAI와 관계없습니다. MIT 라이선스입니다.
