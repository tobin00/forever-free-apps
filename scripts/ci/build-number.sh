#!/usr/bin/env bash
# The build number every builder uses: how many commits lead to HEAD.
#
# Store builds can come from GitHub Actions, Codemagic or a Mac on the shelf
# (docs/native.md). A per-provider counter would collide the moment two of
# them uploaded; the commit count is the same wherever the same commit is
# built, and it only grows -- which is all Play and App Store Connect ask.
set -euo pipefail
if [ "$(git rev-parse --is-shallow-repository)" = "true" ]; then
  git fetch --quiet --unshallow
fi
git rev-list --count HEAD
