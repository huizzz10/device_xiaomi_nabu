#!/usr/bin/env bash
#
# Sourced by build/envsetup.sh (see source_vendorsetup) for every shell that
# sets the build environment up, so the nabu device-tree patches are in place
# before anything is built.
#
# The patch script is executed, not sourced: it sets `set -euo pipefail`, which
# must not leak into the caller's interactive shell.

nabu_patches="$(gettop)/device/xiaomi/nabu/patches"

if [ -x "$nabu_patches/apply.sh" ]; then
    "$nabu_patches/apply.sh" -q || echo \
        "nabu: WARNING: could not apply device-tree patches, run $nabu_patches/apply.sh manually" >&2
fi
