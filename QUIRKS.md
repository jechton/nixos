# Quirks

Non-obvious parts of this config. Each entry says where it lives, why it exists, and when to remove it. Add an entry when you add a pin, override, or workaround. Delete it when the workaround goes.

## Temporary: remove when upstream catches up

Check these after `update` or `check-updates`.

| What | Where | Why | Remove when |
| --- | --- | --- | --- |
| aseprite disabled | `modules/home/desktop/creative.nix` | Its bundled Skia (m124) fails to compile with clang 23: skcms uses `__builtin_ia32_vcvtph2ps256`, removed in clang 22. No nixpkgs issue yet. | nixpkgs aseprite builds again. |
| hadolint diagnostics off | `modules/home/dev/neovim/languages/docker.nix` | hadolint fails to build on GHC 9.12. | nixpkgs hadolint builds again. |
| nvim-highlight-colors patches | `modules/home/dev/neovim/ui/colors.nix` | `get_css_var_color` skips short-hex expansion, so `--x: #fff` and `var(--x)` never highlight, and it ignores `--x: light-dark(a, b)` definitions. Highlights also skip `TextChangedI`, so they lag until you leave insert mode. | Upstream fixes both. |
| fastmod tests skipped | `modules/home/dev/claude/claude.nix` | Its cargo tests can't find the built binary in the sandbox (`NotFoundError` on `target/.../out/fastmod`), so the build fails. | nixpkgs fastmod builds again. |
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
