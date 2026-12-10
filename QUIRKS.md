# Quirks

Non-obvious parts of this config. Each entry says where it lives, why it exists, and when to remove it. Add an entry when you add a pin, override, or workaround. Delete it when the workaround goes.

## Temporary: remove when upstream catches up

Check these after `update` or `check-updates`.

| What | Where | Why | Remove when |
| --- | --- | --- | --- |
| Heroic 3.0 beta AppImage | `modules/home/desktop/gaming.nix` | Wanted 3.x before nixpkgs ships it. Wrapped with `appimageTools.wrapType2`, desktop entry and icons copied out by hand. Bump `version` and `hash` by hand. | nixpkgs `heroic` is 3.x. Swap back to `pkgs.heroic`. |
| xwayland-satellite pinned to a git commit | `modules/system/niri.nix` | 0.8.2 drops Steam's context and top-bar menus. Fix is merged upstream (#494) but unreleased. | nixpkgs ships a release past 0.8.2. |
| udiskie tests off | `modules/home/desktop/noctalia.nix` | `test_cache::test_is_valid` fails in the nixpkgs build. | The nixpkgs build passes. |
| hadolint diagnostics off | `modules/home/dev/neovim/languages/docker.nix` | hadolint fails to build on GHC 9.12. | nixpkgs hadolint builds again. |
| noctalia restart on resume | `modules/system/noctalia-resume.nix` | noctalia's curl pool goes stale after suspend, so plugin requests hang. | noctalia fixes its HTTP client upstream. |
| noctalia restart once online | `modules/home/desktop/noctalia.nix` (`noctalia-wait-network`) | Google Calendar OAuth refresh races DNS at login and never retries. | noctalia retries the refresh. |

## Permanent: deliberate choices

| What | Where | Why |
| --- | --- | --- |
| ktlint pinned to 1.0.1 | `modules/home/dev/neovim/languages/kotlin.nix` | Matches the projects' Gradle plugin. Newer ktlint reformats their code. |
| Claude Code from `llm-agents` input | `modules/home/dev/claude/claude.nix` | Rebuilt daily. nixpkgs lags a week or more. |
| Custom Catppuccin cursors | `modules/home/theming.nix` | Rebuilt with Stylix colors in place of the mocha palette. |
| yt-dlp with Node as JS runtime | `modules/home/media/mpv.nix` | YouTube extraction needs a JS runtime. |
| Own `nvim.desktop` | `modules/home/desktop/neovim-entry.nix` | Nautilus can't launch `Terminal=true` entries. |
| noctalia as a systemd user service | `modules/home/desktop/noctalia.nix`, `modules/home/desktop/niri/startup.nix` | Lets a switch restart it and the resume fix bounce it. Its niri spawn entry is removed. |
| noctalia validator warnings | `modules/home/desktop/noctalia.nix` | The build sandbox can't see local `jechton/*` plugins. The warning is harmless. |
| `docs/` is gitignored | `.gitignore` | Research notes stay local. This file lives at the root so it's tracked. |
