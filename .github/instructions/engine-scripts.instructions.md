---
applyTo: "engine/**/*.sh"
---

# Engine build scripts

- Shebang `#!/bin/zsh` and `set -euo pipefail`. Quote paths that can contain spaces, and use
  `$HOME`, not `~`, inside quotes (`"$HOME/Library/Application Support/Mahzen"`): tilde
  does not expand inside double quotes.
- Check syntax with `zsh -n`. ShellCheck does not parse zsh glob qualifiers such as `(N)`.

## Versions

Most pins are variables at the top of `fetch.sh`, but not all of them. Known exceptions:

- `package.sh` downloads DXMT itself, with the version (`v0.80`) in its URL;
- `deps.sh` hard-codes the versions written into its pkg-config files (`pc sdl2 2.32.10`,
  `pc gnutls 3.8.3`, ...) and into the gnutls header it generates.

Downloads and extractions are cached by file/directory name, not by version. To bump a
dependency: change every place that names the version (search the scripts for it), delete
its cached archive in `engine/build/dl/` and its extracted tree in `engine/build/src/` or
`engine/build/tools/`, then re-run `fetch.sh` and the later scripts. When adding a new pin,
prefer a variable in `fetch.sh` over another hard-coded copy.

## Downloads and re-runs

- `fetch.sh` downloads through `fetch()`: skipped if the file exists, written to `.part`,
  then moved. `package.sh` still downloads DXMT with a plain `curl -o`; new downloads should
  go through `fetch()` in `fetch.sh` instead.
- `fetch.sh` and `build-wine.sh` skip work that is already done (existing archives and trees,
  per-patch stamps, an existing `Makefile`).
- `deps.sh`, `build-dxvk.sh` and `package.sh` deliberately rebuild their output from scratch
  (`rm -rf` first). Keep that clean-rebuild behaviour; don't add partial-state shortcuts there.
- Never require `sudo`. Fail with a clear message when an input (such as `WINE_SRC`) is missing.
