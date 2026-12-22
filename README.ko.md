# 윈도우에서 Claude Code와 Codex 한 번에 설치하기

[English](README.md)

PowerShell에 한 줄을 붙여 넣으면 Git Bash에서 `claude`와 `codex`를 바로 쓸 수 있습니다.

```powershell
irm https://raw.githubusercontent.com/seunghyeon1004/claude-codex-windows-setup/main/setup.ps1 | iex
```

관리자 창이 아니라 일반 PowerShell 창에서 실행하세요. Git과 Node.js를 설치할 때 윈도우가 승인을 물을 수 있습니다. 끝나면 시작 메뉴에서 **Git Bash**를 열고 `claude`나 `codex`를 실행해 로그인하면 됩니다.

인터넷에서 받은 스크립트를 실행하는 것이니 [내용을 먼저 읽어 보세요](setup.ps1). 짧은 파일 하나입니다.

## 하는 일

- Git for Windows(Git Bash 포함)와 Node.js LTS를 winget으로 설치합니다.
- Claude Code를 공식 설치 프로그램으로 설치하고, 실패하면 npm으로 설치합니다.
- Codex CLI를 npm으로 설치합니다.
- `CLAUDE_CODE_GIT_BASH_PATH`와 PATH, `~/.bashrc`를 설정합니다.
- PowerShell 스크립트 실행을 현재 사용자에게만 허용합니다(`RemoteSigned`).
- git 기본값(`init.defaultBranch`, `core.autocrlf`)은 비어 있을 때만 채웁니다.

이미 설치된 것은 건너뛰므로 여러 번 실행해도 됩니다.

## 테스트

GitHub Actions의 윈도우에서 올릴 때마다, 그리고 매주 한 번 실제로 설치해 봅니다. Git과 Node.js가 있는 상태와 둘 다 지운 상태에서, PowerShell 5.1과 7로 각각 두 번씩 설치한 뒤 새 Git Bash에서 다섯 가지 도구가 실행되는지 확인합니다.

로그인, 윈도우 10, ARM 기기, winget이나 스크립트 실행을 정책으로 막은 회사 PC는 확인하지 못했습니다.

## 안 될 때

- `winget not found`: Microsoft Store에서 "앱 설치 관리자"를 설치한 뒤 다시 실행하세요.
- 설치 직후 `node not found`: 새 PowerShell 창을 열어 다시 실행하세요.
- PowerShell에서는 되는데 Git Bash에서 `claude`가 안 되면 Git Bash 창을 모두 닫고 새로 여세요.

비공식 프로젝트이며 Anthropic, OpenAI와 관계없습니다. MIT 라이선스입니다.
