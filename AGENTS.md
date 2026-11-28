# Repository Guidelines

## Project structure

This repository configures a macOS workstation. Start with `mise.toml` for tool versions, Homebrew packages and casks, dotfile links, macOS defaults, and LaunchAgents. Keep provisioning in mise and leave Nix out of the setup. The `caps-lock-to-escape` LaunchAgent runs `hidutil` at login. Edit that entry when changing the keyboard mapping.

Shell startup files such as `.zshrc` live at the repository root. Tool settings and assets live under `.config/<tool>/`, including the Ghostty background image. Put executable helpers in `.local/bin/`. Keep repository instructions in this file, which `CLAUDE.md` imports. Edit `.config/agents/AGENTS.md` for rules that apply across repositories.

## Editing conventions

Follow the tool’s native file format and match the surrounding indentation. For example, `.local/bin/jj-pr` uses two spaces inside shell conditionals. Give new commands descriptive lowercase names with hyphens.

When adding, moving, or removing a managed file, check its mapping in `[dotfiles]`. Keys are home-directory destinations and values identify repository sources. Directory mappings can already cover new files. For example, `symlink-each` links individual helpers from `.local/bin/`.

## Bootstrap and verification

- On a fresh checkout, review `mise.toml` and run `mise trust`.
- Preview changes with `mise bootstrap --dry-run`. Add `--skip repos` when the checkout has uncommitted changes.
- To apply links and macOS settings, use `mise bootstrap --yes --force-dotfiles --skip packages,tools,task`. Inspect existing destinations first because forcing links can replace local files.
- Run `mise bootstrap --yes` for full workstation setup.

There is no application build or automated test suite. Check the dry-run output for the expected destinations. Run each changed helper directly with representative input and verify the result before committing.

## Commits and pull requests

Use Jujutsu (`jj`) to review and commit changes. Recent subjects often start with a lowercase action and use “since” to explain why the change helps. In a pull request, describe the workstation behavior that changes and report the command and result used to verify it. Include a screenshot for visible changes.
