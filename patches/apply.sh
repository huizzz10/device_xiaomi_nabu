#!/usr/bin/env bash
#
# Re-apply the device-tree patches to the repos they patch.
# Android's build system has no hook for patching an app's sources or its
# resources, so this runs on demand; device/xiaomi/nabu/vendorsetup.sh calls it
# automatically when build/envsetup.sh is sourced.
#
# Idempotent: a patch that is already applied is skipped.
#
# Usage: device/xiaomi/nabu/patches/apply.sh [-q]

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP="$(cd "$HERE/../../../.." && pwd)"

quiet=0
case "${1:-}" in
    -q|--quiet) quiet=1 ;;
esac

apply() {
    local repo="$1"
    shift
    local patch
    if [ ! -d "$TOP/$repo/.git" ]; then
        echo "skip (repo not checked out): $repo"
        return 0
    fi
    for patch in "$@"; do
        [ -f "$patch" ] || continue
        if git -C "$TOP/$repo" apply --reverse --check "$patch" >/dev/null 2>&1; then
            [ "$quiet" -eq 1 ] || echo "skip (already applied): ${patch#"$HERE"/}"
        else
            git -C "$TOP/$repo" apply "$patch"
            echo "applied: ${patch#"$HERE"/}"
        fi
    done
}

# repo (relative to the build root)    patch directory (relative to this one)
while read -r repo dir; do
    [ -n "$repo" ] || continue
    apply "$repo" "$HERE/$dir"/*.patch
done <<'TABLE'
packages/apps/Launcher3  launcher3
packages/apps/Launcher3  translations/packages_apps_Launcher3
packages/apps/Settings   translations/packages_apps_Settings
frameworks/base          translations/frameworks_base
packages/apps/Updater    translations/packages_apps_Updater
packages/apps/ThemeStore translations/packages_apps_ThemeStore
packages/apps/OmniStyle  translations/packages_apps_OmniStyle
TABLE
