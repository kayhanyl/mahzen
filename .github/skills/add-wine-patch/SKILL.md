---
name: add-wine-patch
description: Add or refresh a Wine patch in engine/patches for Mahzen's CrossOver 26.3 based engine. Use when a Wine source change has to be carried as a patch.
---

# Adding or refreshing a Wine patch

`build-wine.sh` applies `engine/patches/*.patch` in filename order with
`patch -d engine/build/src/sources/wine -p1 --forward`, and records each applied patch as a
stamp file named after it in `engine/build/src/sources/wine/.mahzen-patches/`. A stamped
patch is never applied again. Plan around that.

## Work in a scratch copy, not the build tree

Make and export changes in a separate copy of the Wine tree (for example a git repository
made from a fresh extraction of the source tarball), never in
`engine/build/src/sources/wine` itself: a change left there makes the rebuild fail when
`patch --forward` meets it again.

## New patch

1. In the scratch copy, apply **all** existing patches in order, commit, then make the change.
2. Export the diff relative to the tree root so it applies with `-p1`.
3. Number it **after the highest existing patch** (currently `0100`), e.g. `0101-component-short-description.patch`.
   A lower free number (such as `0004`) would run before patches it may depend on.
4. One logical change per patch; put the reason in the patch header.

## Refreshing an existing patch `NNNN`

1. In the scratch copy, apply only the patches numbered **below** `NNNN`, commit.
2. Apply the old `NNNN`, edit, and export the **complete** diff against the commit from step 1.
   An incremental diff on top of the old patch would not apply on a fresh build.
3. Replace the file and check that every later patch still applies on top of it.

## Rebuild from a fresh tree

Stamps make a refreshed patch look already applied, and a new patch can collide with leftovers.
Before testing, remove `engine/build/src/sources` (the tree and its `.mahzen-patches` stamps);
`fetch.sh` only extracts the tarball when that directory is missing. Then run `./fetch.sh`,
`./build-wine.sh configure` (re-runs configure against the new tree), `./build-wine.sh` and
`./package.sh`, and test the affected game or program in a fresh bottle.

## Credits and licence

If the patch comes from another project, credit it in the README's Credits section.
Patches modify Wine and stay LGPL 2.1+. Note in the PR what was tested and on which macOS version.
