# ZIA Connect - Branding and icons

Date: 2026-12-12
Status: **BLOCKED.** The approved source asset is not in the project.

## 1. Source asset check

| Path | Result |
| --- | --- |
| `assets/branding/zia_connect_icon_source.png` | **Does not exist.** The `assets/branding` folder does not exist. |

`assets/icons/` and `assets/images/` are empty. The current launcher icons in
`android/app/src/main/res/mipmap-*/ic_launcher.png` are the Flutter template
icons.

## 2. Candidate files found in the project root

Two images exist, both dated 2026-06-18, and both were inspected visually:

| File | Size | Content |
| --- | --- | --- |
| `ziaconnect.app icon.png` | 1254 x 1254 | Rounded emerald square with a white Z, gold wing, gold flight path, white control tower, terminal front and runway. No text. Suits a launcher icon. |
| `ziaconnect.logo.png` | 1024 x 1024 | White background, emerald and gold mark as above, with "ZIA CONNECT" and "YOUR JOURNEY BEGINS HERE". Suits splash and web branding. |

Both match the selected identity (deep emerald, refined gold, white Z, control
tower, terminal, airplane, golden flight path). They are **not** in the expected
path, and the master prompt says not to substitute another design.

### How each file maps to the selected concept

Selected concept: deep emerald field, refined gold accents, white ZIA lettering,
control tower, terminal architecture, airplane, golden flight path, location
pin, emerald and gold wave details.

| Concept element | `ziaconnect.app icon.png` | `ziaconnect.logo.png` |
| --- | --- | --- |
| Deep emerald field | Full rounded-square emerald background with a lighter centre glow | Emerald mark on a white field; the emerald is in the artwork, not the background |
| White Z | Large white Z with a gold top stroke | Large emerald Z with a gold top stroke |
| Control tower | White tower on the left | Emerald tower on the left |
| Terminal architecture | White terminal front with window mullions, below the Z | Emerald terminal front, same shape |
| Airplane | Gold aircraft at the top right, climbing | Emerald aircraft at the top right |
| Golden flight path | Gold arc sweeping around the Z to the aircraft | Gold arc in the same position |
| Location pin | **Not present** | **Not present** |
| Emerald and gold waves | The white and gold sweeping band under the Z plays this role | The emerald and gold sweeping band under the Z, same role |
| ZIA CONNECT lettering | Absent | Present, with the tagline "YOUR JOURNEY BEGINS HERE" |

**Conclusion:** both files are the same mark. The app-icon file is the compact
emerald version for small sizes. The logo file is the full lockup for splash
and web use. They are consistent with the selected concept, except that neither
file contains a location pin.

Recommended use, if you approve these files:

- Launcher and adaptive icon: `ziaconnect.app icon.png`, because it has no small
text and a full-bleed emerald field.
- Adaptive background: emerald `#064D30`; foreground: the Z, tower, terminal and
  aircraft with the safe-area padding.
- Splash screen: `ziaconnect.logo.png` on white, or the app icon on emerald.
- Web favicon and app icons: the app-icon file, reduced.
- Master artwork: keep both files unchanged at full resolution.

## 3. Work stopped

- No icon was generated, converted or installed.
- No launcher, adaptive, splash, favicon or iOS asset was changed.
- `pubspec.yaml` was not changed.
- No tool such as `flutter_launcher_icons` was added.

## 4. Needed to continue

One of these:

1. Confirm that `ziaconnect.app icon.png` and `ziaconnect.logo.png` are the
   approved artwork, and approve their use as the icon masters.
2. Or supply the selected artwork at `assets/branding/zia_connect_icon_source.png`.

After that, the planned work is:

- Android launcher icon set (48 to 192 px) and an adaptive icon
  (foreground with safe-area padding, emerald background colour).
- Master artwork kept at full resolution.
- iOS `AppIcon.appiconset` set.
- Splash screen from the full logo, on the emerald brand colour.
- Web favicon and application icons.
- A check that no template icon remains.

## 5. Brand colours in the app

`lib/core/constants/app_colors.dart` holds the emerald and gold palette used by
the theme. The icon work must use the same values. No colour was changed in this
pass.

## 6. Verification status

| Item | State |
| --- | --- |
| Android launcher icon | NOT IMPLEMENTED (blocked) |
| Adaptive icon | NOT IMPLEMENTED (blocked) |
| Splash branding | NOT IMPLEMENTED (blocked) |
| Web favicon | NOT IMPLEMENTED (blocked) |
| iOS icon assets | NOT IMPLEMENTED (blocked) |
