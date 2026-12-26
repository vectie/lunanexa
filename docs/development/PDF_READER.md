# PDF reader in the native workspace

LunaNexa's outer `moon.work` must select the same repaired pdflite source
as MoonLeaf. The unpatched 0.3.6 registry version leaves the inner font
active across PDF graphics state restore (`Q`). This changes decoded text
even in documents that parse successfully. MoonLeaf's test checks both
positioned and sequential text.

Use a sibling checkout of `vectie/moonleaf` at
`02c7d278f5c628dfd68efb11abd8074506245771` or a compatible later revision.
For a fresh checkout of the reader, run these
commands from the LunaNexa root with the existing private repository access.

```sh
git clone --branch workspace/core-zlib-20261226 --single-branch git@github.com:vectie/pdflite.git ../pdflite
test "$(git -C ../pdflite rev-parse HEAD)" = 1b690c791c9c0cfcab43c9d438b5325127b82a84
(cd ../pdflite && moon fmt)
moon check --target native --deny-warn
moon test ../moonleaf/pdf_text --target native --deny-warn
moon run scripts/test-native.mbtx
```

This tag includes the font restoration fix from `041473d`, the compiler
updates previously distributed as `pdflite-workspace.patch`, and the core
zlib migration. Skip the historical patch. Formatting migrates legacy derive
syntax. With an existing modified checkout, use a separate worktree to
reproduce the build and compare sources. Keep local edits and registry
caches intact.

The controller container only needs `core` and `crypt_core` from this checkout
for the PPTX digest dependency. Its allowlist excludes the PDF extraction code.
