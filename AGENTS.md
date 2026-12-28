# AGENTS.md

This file contains working rules for coding agents in this repository.

## Documentation and comments

- Write English documentation in English and maintain a corresponding Simplified Chinese translation. Follow the existing `README.md` and `README_zh_CN.md` naming convention for package documentation.
- Do not add a translation for `AGENTS.md`.
- Write Nix comments in English. Explain non-obvious packaging choices, upstream workarounds, and compatibility constraints near the relevant code.
- Write comments to explain why a choice is needed rather than restating the code, and keep them current when the implementation changes.
- Unless stated otherwise, `.` means the directory containing the file. Do not use `./` in comments to mean the repository root. Shell commands inside code blocks may still use `./`.
- Minimize dashes in comments and prose. Prefer commas, colons, or separate sentences. When a dash is needed, use the ASCII hyphen `-`, not an em dash, en dash, or `--` in prose. Preserve commands, paths, generated content, and upstream patch text as written.
- Do not manually wrap lines in Markdown documentation. Preserve formatting required by code blocks and tables.

## Coding conventions

- Format Nix code in the repository's `nixfmt` RFC 166 style, matching the existing package definitions. Run `nixfmt` on changed Nix files when available, and do not reformat unrelated code.
- Pass dependencies to package expressions as explicit function arguments. Avoid top-level `with pkgs;`; when `with` is needed, keep it narrowly scoped as in the existing Python dependency lists.
- Use `finalAttrs` rather than `rec` when a derivation refers to its own attributes. Use `inherit` for unchanged local values where it matches the surrounding code.
- Keep builds pure and reproducible. Every fetched source must be pinned to a specific version, revision, or tag and include its hash. Do not rely on impure evaluation or fetch unpinned inputs in package definitions.
- Write Bash scripts with `#!/usr/bin/env bash`, `set -euo pipefail`, two-space indentation, `lower_snake_case` variable and function names, quoted expansions, and arrays for argument lists. Write errors to stderr and exit nonzero. Update scripts must handle repeated runs safely and report failures instead of leaving silent partial updates.
- Keep JavaScript shims in CommonJS style with `"use strict"`, double quotes, semicolons, and a trailing newline, and use two-space indentation in JavaScript and JSON files. Check changed JavaScript with `node --check`.
- Do not edit generated files by hand. Regenerate `flake.lock` through Nix after an intentional input change, and let package update scripts rewrite version, source, and hash fields. Review generated changes before treating them as final.

## Workflow

1. Inspect the relevant package, its update script, and its documentation before making changes. Preserve existing user changes and do not stage unrelated work.
2. Edit package definitions and scripts rather than modifying the installed system. Installations, removals, and system activation require explicit user authorization. Obtain explicit user confirmation before each risky Git operation, including committing, pushing, creating a branch intended for push, creating a tag, deleting a branch or tag, rewriting history, or discarding user changes. A single confirmation covers multiple operations only if the user explicitly specifies their scope. For example, “commit and push” authorizes both operations, but not creating a new branch or tag. If the scope is unclear, ask before proceeding.
3. Leave commits and pushes to the user unless explicitly requested. Before drafting or creating a commit, inspect recent `git log` and reuse the repository's established types and scopes instead of inventing new ones; package removals use `fix!(<scope>)`, and the DeepSeek Harness packages used the `dsh` scope. Write English Conventional Commit messages without attribution trailers, keep them concise instead of restating the diff, and do not manually wrap subject or body lines.
4. Keep changes scoped to the task. Stage only task files when needed, such as for a requested commit or to make new files visible to a Git-based flake. Explain any staging performed.
5. Review the diff and run checks appropriate to the change. Report the commands run, failures, and checks not performed. Do not claim a package works solely because it evaluates or builds.

## Package maintenance

- Keep package definitions under `pkgs/by-name/<first-two-letters>/<name>/` and register added or removed packages in `default.nix` and both root READMEs.
- Keep each package's English and Chinese README aligned with its actual version, supported platforms, usage, and limitations. Update both when these change.
- Pin fetched sources and hashes. When updating a package, inspect its `update.sh` before running it: update scripts may access the network and modify files. Review all resulting changes and verify the new source and hash.
- Document temporary patches, dependency relaxations, binary compatibility workarounds, and unusual source choices next to the implementation. Record the reason, supporting evidence or upstream link when available, how to verify the behavior, and when the workaround can be removed.
- Respect each package's declared platform and license restrictions. Do not broaden support or change license metadata without evidence.
- Prefer targeted Nix evaluation and builds for affected packages. Run `nix-instantiate --parse` on changed Nix files, `bash -n` and `shellcheck` when available on changed shell scripts, and `node --check` on changed JavaScript. Check relevant documentation or metadata. Use `nix flake check` when appropriate, but report build or runtime checks that were not performed.
- Do not run the repository-wide `check-updates.sh` as a read-only check: it executes package update scripts and may change files.
