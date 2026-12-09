---
name: add-wine-patch
description: Add, renumber or refresh a Wine patch in engine/patches for Mahzen's CrossOver 26.3 based engine. Use when a Wine source change has to be carried as a patch.
---

# Adding a Wine patch

1. Make the change in a clean checkout of the CrossOver 26.3 Wine tree that `fetch.sh`
   unpacks (`engine/build/src/sources/wine`), with all existing patches applied first.
2. Export it with `git format-patch` (or `diff -u` from the tree root) so it applies with
   `patch -p1` from the Wine source root, the way `build-wine.sh` applies it.
3. Name it `NNNN-component-short-description.patch`, using the next free number. Keep one
   logical change per patch and put the reason in the patch header.
4. If the patch comes from another project, credit it in the README's Credits section.
   Patches modify Wine and stay LGPL 2.1+.
5. Rebuild with `./build-wine.sh` and `./package.sh`, and test the affected game or program
   in a fresh bottle. Note in the PR what was tested and on which macOS version.
