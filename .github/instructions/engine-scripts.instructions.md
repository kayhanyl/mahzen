---
applyTo: "engine/**/*.sh"
---

# Engine build scripts

- Shebang `#!/bin/zsh` and `set -euo pipefail`. Quote paths that can contain spaces
  (`~/Library/Application Support/...`).
- Versions are pinned in variables at the top of `fetch.sh`. Downloads and extractions are
  cached by file/directory name, not by version, so a version bump is not one line:
  1. change the variable in `fetch.sh`;
  2. update any other place that hard-codes the version (e.g. the `pc sdl2 ...` line in `deps.sh`);
  3. delete the cached archive in `engine/build/dl/` and the extracted tree in
     `engine/build/src/` or `engine/build/tools/` for that dependency;
  4. re-run `fetch.sh` and the later scripts.
- Downloads go through `fetch()` (cached in `engine/build/dl`, written to `.part` then moved).
- A step that is already done must be skipped, not redone, so scripts can be re-run after a failure.
- Print what is happening before long steps; fail with a clear message when an input is missing.
