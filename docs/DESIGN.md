# Design

Target: **Plasma 6.8.3, KDE Frameworks / kpackagetool6 from Tumbleweed, Qt 6.12.1, Wayland**.
Reference source: `plasma-desktop` tag `v6.8.3`, `applets/taskmanager/`, and
`plasma-workspace` tag `v6.8.3`, `libtaskmanager/`.

## 1. Packaging

- Pure-QML KPackage, plugin ID `io.github.elegast707.parabolictasks`. No C++, nothing to compile.
- It does **not** shadow `org.kde.plasma.taskmanager`. Since Plasma 6.6 the stock applet is built
  with `plasma_add_applet`, so its QML is compiled into a plugin and can't be overridden.
- `X-Plasma-Provides: org.kde.plasma.multitasking`, so it shows up under "Show Alternatives…" on
  the stock task manager.

## 2. QML modules

| Module | Public? | Used for |
|---|---|---|
| `QtQuick`, `QtQuick.Layouts`, `QtQuick.Controls` | Qt | everything |
| `org.kde.plasma.plasmoid`, `org.kde.plasma.core`, `org.kde.plasma.components` | Plasma | applet root, config, labels |
| `org.kde.kirigami` | KF | icons, units, theme |
| `org.kde.ksvg` | KF | not used yet; maybe later for theme-drawn indicators |
| `org.kde.taskmanager` | libtaskmanager (plasma-workspace) | `TasksModel`, `VirtualDesktopInfo`, `ActivityInfo`, `ScreencastingRequest` |
| `org.kde.plasma.extras` | Plasma | context menu (`PlasmaExtras.Menu`) – later PR |
| `org.kde.pipewire` | kpipewire | Wayland window thumbnails – later PR |
| `org.kde.kcmutils` | KF | config pages |

**Not used:** `org.kde.plasma.private.taskmanager` (no longer present on Plasma 6.8.3) and
`plasma.applet.org.kde.plasma.taskmanager`. The latter is the stock applet's own compiled module
(`Backend`: jump lists, "Places", "Recent documents", parent-PID lookup). It is linked into the
stock applet's plugin and isn't meant for other packages. As a result, those three context menu
sections will be missing unless we later decide to add a small C++ plugin.

`org.kde.taskmanager` is public but KDE doesn't promise it's stable for third parties. `main.qml`
therefore creates the `TasksModel` at runtime with `Qt.createQmlObject` inside `try/catch`. If the
module is missing or renamed, the widget shows a readable error and logs it, instead of going blank.

`TaskManagerView.qml` is the only file that imports `org.kde.taskmanager` (plus `Task.qml`,
`ContextMenu.qml` and `code/TaskTools.js`, which it loads). `main.qml` loads it with
`Qt.createComponent` and shows `errorString()` if that fails.

Logic reused from the stock applet (GPL-2.0-or-later, credited in file headers): `TaskTools.js`
(activate/minimize logic, task frame SVG prefixes), parts of `LayoutMetrics.js`, `MouseHandler.qml`
(drag to reorder, dropping URLs on tasks), and the `ContextMenu.qml` structure.

## 3. Zoom formula

Notation:

- `S` = base icon size (px), `g` = spacing, `step = S + g`
- `M` = max zoom (1.0–2.5), `R` = spread in icon widths (default 2.5)
- `c` = cursor position along the panel axis, in the widget's **base-layout coordinates**
- `p_i = (i + 0.5) · step` = base centre of icon *i*
- `a` ∈ [0, 1] = hover amount, animated (see §4)

Distance is measured in icon widths from the cursor, not by index:

```
d_i   = (p_i − c) / step
f(d)  = (1 + cos(π · d / R)) / 2     if |d| < R, else 0        (raised cosine)
s_i   = 1 + (M − 1) · a · f(d_i)
```

Why a raised cosine instead of a Gaussian: it is exactly zero beyond `R`, so icons outside the spread
don't move at all and the total growth is bounded. Near the centre it looks practically the same as
a Gaussian with σ ≈ R/2.5.

`c` comes straight from a single `HoverHandler` on the row, with no `Behavior`, so the curve
tracks the cursor continuously and slides smoothly between icons.

## 4. Easing in/out

`a` is the only animated value: `Behavior on a { NumberAnimation { duration: animationDuration; easing.type: Easing.OutCubic } }`.
When the cursor enters, `a` goes to 1. When it leaves, `a` goes to 0 while `c` keeps its last value,
so the curve shrinks in place instead of snapping. There is no launch/bounce animation.

## 5. Sharp icons, GPU-friendly

Each icon is rendered at its **maximum** size `S·M` and scaled down by `scale = s_i / M` (≤ 1). Zooming
then never upscales a bitmap, so there's no blur. Only `scale`, `x`/`y` and `z` change during hover.
No `Layout` reflow happens, and implicit sizes stay constant.

The scale origin is the edge facing the screen edge, so icons grow away from the screen:
`BottomEdge → Item.Bottom`, `TopEdge → Item.Top`, `LeftEdge → Item.Left`, `RightEdge → Item.Right`.
For vertical panels the same maths runs along y.

### Placement across the panel (implemented in 0.1.0)

```
indicatorRoom = dotSize + 2·2                 (dotSize = max(3, round(S/14)))
roomAcross    = thickness − indicatorRoom − 2
S_thick       = min(S_config, roomAcross)                      // never larger than the panel
M             = limitZoomToPanel ? clamp(roomAcross / S_thick, 1, M_config) : M_config
edgeRoom      = max(indicatorRoom, (thickness − S·M) / 2)      // screen edge → icon base
```

The indicator dots sit in the `indicatorRoom` strip at the screen edge and don't move or scale.
If the panel gives the widget less length than it asked for, `S` and the spacing shrink by
`length / preferredLength`. `preferredLength` is computed from `S_thick`, not from the shrunk size,
so there is no layout loop.

## 6. Layout mode "Icons overlap" (default)

- The widget's length is fixed at `N·step + 2·padEnd`, where `padEnd = (M − 1)·S/2`. That end
  padding keeps the first and last icon from being clipped by the panel edge on a "fit content"
  panel. It is constant and does not change during hover.
- Icon *i* sits at a fixed position `padEnd + i·step`. During hover only `scale = s_i/M` and
  `z = s_i` change, so the hovered icon draws on top. Layout never changes.

## 7. Layout mode "Dock widens"

Positions come from one pure function of `c`, so there's no feedback between layout and hover.
`c` is measured in base-layout coordinates, which never move, so moving icons can't shift the
cursor's input position.

```
w_i   = S·s_i + g                                     (zoomed slot width)
X_i   = Σ_{j<i} w_j                                   (zoomed slot start, before anchoring)
k, t  : c lies in base slot k at fraction t = (c − k·step)/step
c'    = X_k + t·w_k                                   (where the cursor would land in the zoomed row)
shift = c − c'
x_i   = reserve + X_i + shift                         (final slot start)
```

This anchors the expansion around the cursor. The point under the cursor stays under it, and the
row grows to both sides: left by `L(c) = c' − c`, right by `E(c) − L(c)`. Here `E(c) = Σ (w_i − step)`.
The mapping is continuous across slot boundaries (`X_k + w_k = X_{k+1}`), so there's no jump.

**Reserved length.** A Plasma applet can't grow past the length it requested, and changing the
requested length during hover would make a centred "fit content" panel re-centre, which moves
everything under the cursor (the "running away" effect). The widget therefore requests a constant
length `N·step + 2·reserve` up front, where

```
reserve = max over c of max(L(c), E(c) − L(c))
```

is computed numerically (sampling `c`) whenever `N`, `S`, `g`, `M` or `R` change, never during hover.
Analytically, `E_max ≈ (M−1)·S·R` and each side needs about half of that. With defaults
(S = 44, g = 4, M = 1.6, R = 2.5) the simulation gives `E_max = 66 px` and `reserve ≈ 33 px` per
side. When not hovering, that reserve shows up as empty space at both ends of the dock. The README
explains this.

The cursor is clamped to `[0, N·step]` so the zoom stays on the end icons when the pointer is in
the reserved margin.

Switching modes only changes which position/length bindings are active. It applies live with no
restart.

## 8. Clipping

On Wayland a panel is a layer-shell surface, so nothing an applet draws outside the panel window is
visible (a KDE developer confirmed this on plasma-devel; see also KDE bug 475147). We don't
work around it with extra windows. Consequences:

- Across the panel, the zoomed icon `S·M` must fit inside the panel thickness. Rule of thumb:
  `thickness ≥ S·M + 2·margin`, e.g. an 80 px panel for 44 px icons at 1.6×.
- Along the panel, the end padding (§6) or the reserve (§7) keeps zoomed icons inside the widget.
- To verify in the MVP on a **floating** panel: does a zoomed icon get cut at the visible panel
  background, or can it extend into the floating gap? This decides the recommended thickness.

## 9. Testing without Plasma

`tests/mocks/` contains tiny QML stand-ins for `org.kde.plasma.plasmoid`, `org.kde.plasma.core`,
`org.kde.kirigami` and `org.kde.taskmanager` (a `ListModel` with the `TasksModel` methods the
widget calls, logging every request). `tests/tst_view.qml` loads the real view against them and
checks, with any QML warning counting as a failure:

- slot geometry and `preferredLength` never change while hovering ("Icons overlap" invariant);
- the hovered icon has the maximum zoom and the highest `z`, and the falloff is symmetric;
- halfway between two icons both get the same zoom (continuous tracking);
- on leave the curve shrinks in place (cursor kept, `hoverAmount` → 0);
- clicks, middle-click, Shift+click and drag-reorder call the right `TasksModel` methods.

One difference from the real model: the mock's `move()` re-creates delegates, while the real
`TasksModel` emits `rowsMoved` and keeps the dragged delegate. The drag test accounts for this.

## 10. Features and PR plan

1. Scaffolding (this PR).
2. MVP: launchers + running tasks (`TasksModel`), click to activate/minimize, middle-click for a
   new instance, active/running indicators, drag to reorder, parabolic zoom in "Icons overlap"
   mode, horizontal panels.
3. "Dock widens" mode.
4. Context menu (without jump lists/places/recent docs, see §2), tooltips, PipeWire thumbnails.
5. Remaining settings: current desktop/screen/activity filters, grouping, sort mode, spacing.
6. Vertical panels.
