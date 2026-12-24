# PDF reader in the native workspace

LunaNexa's outer `moon.work` must select the same repaired pdflite source
as MoonLeaf. The unpatched 0.3.6 registry version leaves the inner font
active across PDF graphics state restore (`Q`). This changes decoded text
even in documents that parse successfully. MoonLeaf's test checks both
positioned and sequential text.

Use a sibling checkout of `vectie/moonleaf` containing
`pdf_text/extract_test.mbt`. For a fresh checkout of the reader, run these
commands from the LunaNexa root with the existing private repository access.

```sh
git clone git@github.com:vectie/pdflite.git ../pdflite
git -C ../pdflite checkout --detach 041473d89e9439450b7f48dde522257608b3cece
git -C ../pdflite apply --check "$PWD/docs/development/pdflite-workspace.patch"
git -C ../pdflite apply "$PWD/docs/development/pdflite-workspace.patch"
(cd ../pdflite && moon fmt)
moon check --target native --deny-warn
moon test ../moonleaf/pdf_text/extract_test.mbt --target native --deny-warn
moon run scripts/test-native.mbtx
```

The revision includes the font restoration fix and explicit trait calls.
The companion patch updates APIs for Moon 0.1.20261126 and removes unused
imports from packages shipped without their upstream tests. Formatting
migrates legacy derive syntax. For an existing checkout, preserve local edits
and use `git -C ../pdflite apply --reverse --check "$PWD/docs/development/pdflite-workspace.patch"`
to check whether the updates are already present before applying anything.
The controller image uses a separate build context with a narrower set of
MoonLeaf packages. It does not include the PDF extraction package.
