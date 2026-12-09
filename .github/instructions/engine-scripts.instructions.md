---
applyTo: "engine/**/*.sh"
---

# Engine build scripts

- Shebang `#!/bin/zsh` and `set -euo pipefail`. Quote paths that can contain spaces
  (`~/Library/Application Support/...`).
- Versions are pinned in variables at the top of `fetch.sh`; a version bump changes one line.
- Downloads go through `fetch()` (cached in `engine/build/dl`, written to `.part` then moved).
- A step that is already done must be skipped, not redone, so scripts can be re-run after a failure.
- Print what is happening before long steps; fail with a clear message when an input is missing.
