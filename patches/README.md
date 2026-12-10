# nabu device-tree patches

Patches kept here because the fix belongs to another repo, but the change is
part of the nabu device bring-up and has to survive a `repo sync`.

Android has no build-system hook for patching an app's Java sources, so the
device sources `vendorsetup.sh`, which `build/envsetup.sh` loads for every
shell:

```
$ source build/envsetup.sh
including device/xiaomi/nabu/vendorsetup.sh
```

`vendorsetup.sh` runs `patches/apply.sh -q` in a child process, so the patches
are in place before anything is built. It is idempotent and silent once the
patches are applied; if a patch no longer applies it prints a `WARNING` but
does not abort the environment setup.

Manual use is still possible:

```sh
device/xiaomi/nabu/patches/apply.sh        # apply, with per-patch output
device/xiaomi/nabu/patches/apply.sh -q     # quiet when already applied

# or, to keep the commit metadata
git -C packages/apps/Launcher3 am \
    ../../device/xiaomi/nabu/patches/launcher3/*.patch
```

After a `repo sync` that resets `packages/apps/Launcher3`, just `source
build/envsetup.sh` again (which every build does anyway) to restore them.

## launcher3/0001-launcher3-fix-dock-qsb-overlap.patch

Fixes the dock ("hotseat") search bar overlapping the dock icons — the
`bug1_dock栏错位` report.

Root cause: `DeviceProfile.getHotseatLayoutPadding()` gated the taskbar case on
`mEnableTaskbar` (the `enable_taskbar` Lineage setting), while
`getQsbOffsetY()` and `getHotseatBarBottomPadding()` only check
`isTaskbarPresent()`. On a tablet with the taskbar switched off this reserved
no space for the dock search bar even though it is laid out at the top of the
hotseat, so the search bar overlapped the icon row and the icons were clipped
by the hotseat bounds.

The patch makes the padding follow `isTaskbarPresent()` like the other two
users, and drops the now unused field.

Verified on nabu (1600x2560, 340dpi), with `enable_taskbar=0`:

```sh
adb shell dumpsys activity top | grep -E "Hotseat\{|getHotseatLayoutPadding"
```

before: `getHotseatLayoutPadding().top: 0.0px`, icon container `270,13-2290,308`
after:  `getHotseatLayoutPadding().top: 155.0px`, icon container `278,168-2282,308`

with the search bar occupying `0..134px`, i.e. no more overlap.

## translations/*/0001-translations-zh-rCN.patch

Simplified Chinese (`values-zh-rCN`) additions for the parts of the ROM that
ship untranslated or newly added strings, verified against the English
resource names and format specifiers (`%1$s`, `%d`, `%%`, `\uXXXX`):

| patch | scope |
|---|---|
| `packages_apps_Settings` | Bluetooth audio codec, "Manage app if unused" preconditions, Personal Context, face unlock, ICCID, SIM toolkit, window blurs |
| `frameworks_base` | SystemUI (dynamic island, USB mode picker, status bar labels, memory boost, kg widgets) and framework-res (restart prompts, sleep mode) |
| `packages_apps_Launcher3` | icon shape editor, folder/recents styles, drawer style, overview gestures, quickspace, category labels |
| `packages_apps_Updater` | update status, changelog, preferences |
| `packages_apps_ThemeStore` | theme store UI, icon packs, theme creator |
| `packages_apps_OmniStyle` | header packs |

Note: many apps ship their Chinese in `values-zh` instead of `values-zh-rCN`
(for example the Sandbox app, 203/203 translated) — those need no patch.

Apps that are not built for nabu (TV, Car, Dialer, Gallery2, AOSP DeskClock,
InfinitySuite, PersonalContext, the various test apps) were left alone.
