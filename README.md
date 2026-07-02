# whale-pptx

Codex skill for creating, editing, inspecting, converting, rendering, and QA-ing editable PowerPoint decks.

## Contents

- `SKILL.md`: main skill instructions.
- `references/`: workflow notes for Granola, PptxGenJS, OpenXML editing, and QA.
- `scripts/`: environment checks and PPTX rendering helpers.
- `agents/`: Codex agent metadata.
- `package.json` / `package-lock.json`: Node dependency metadata.

## Install

Clone this repository into your Codex skills directory:

```powershell
git clone https://github.com/Whale-Waves/whale-ppt-skill.git C:\Users\whale\.codex\skills\whale-pptx
```

Install Node dependencies when using the scriptable PPTX workflow:

```powershell
cd C:\Users\whale\.codex\skills\whale-pptx
npm install
```

Run the environment check:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\whale\.codex\skills\whale-pptx\scripts\env_check.ps1
```
