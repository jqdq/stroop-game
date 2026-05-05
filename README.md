# Godot × Stroop — Project Setup Guide

Dual-task platformer for a CogSci hackathon. Player navigates a platformer while
responding to Stroop stimuli. Wrong or missed responses cost lives. Correct responses
restore a life.

---

## Godot concepts

### Nodes

Everything in Godot is a **node** — a single object with a specific type and purpose.
Different node types do different things: `Sprite2D` displays an image, `Timer` counts
down time, `CollisionShape2D` defines a physical boundary, `CharacterBody2D` moves
through the world with physics. Think of nodes as typed building blocks.

Each node has **properties** (edited in the Inspector panel on the right) and
optionally a **script** (GDScript, Godot's Python-like language) that defines its
behaviour.

### The scene tree

Nodes are arranged in a **tree** — every node has a parent and can have children.
The tree defines ownership, draw order, and how transforms (position, rotation, scale)
propagate. A child node moves with its parent.

You view and edit the tree in the **Scene panel** on the top left. The root node of
the tree is what defines what kind of scene it is.

### Scenes

A **scene** is a saved tree of nodes — stored as a `.tscn` file. Scenes are
reusable: you can **instance** (place a copy of) a scene inside another scene.
Editing the original `.tscn` updates all instances automatically.

This is the main organizational unit in Godot. In this project each major object —
player, heart pickup, Stroop overlay, HUD — is its own scene, instanced into a root
`World.tscn`.

### Scripts

Attach a **GDScript** file to any node to give it behaviour. The script extends the
node's type:

```gdscript
extends CharacterBody2D
```

Key built-in functions called automatically by the engine:

- `_ready()` — runs once when the node enters the scene tree (like `__init__`)
- `_process(delta)` — runs every rendered frame; `delta` is time since last frame in seconds
- `_physics_process(delta)` — runs every physics tick (fixed 60 Hz); use this for movement
- `_input(event)` — runs when any input event occurs (key press, mouse click, etc.)

You never call these yourself — you define what happens when the engine calls them.

### Signals

**Signals** are Godot's event system. A node emits a signal when something happens;
other nodes connect to it and react. This keeps scenes decoupled — the emitter
doesn't need to know who's listening.

```gdscript
# Define a signal
signal lives_changed(count: int)

# Emit it
emit_signal("lives_changed", 3)

# Connect to it (from another node)
some_node.lives_changed.connect(_on_lives_changed)
```

Compare to Python's observer/callback pattern. Most built-in node types come with
signals already defined — `Timer` has `timeout`, `Area2D` has `body_entered`, etc.

### TileMap

A **TileMapLayer** is a node that lets you paint a grid-based level using tiles from
a **TileSet** — a palette of tile images with optional collision shapes attached.

- **TileSet** — the palette: defines what tiles exist and what collision shapes they have
- **TileMapLayer** — the canvas: stores which tile is placed at which grid position

You edit both in the bottom panel when a TileMapLayer is selected. Collision on tiles
is defined once in the TileSet and applies everywhere the tile is painted.

### Collision system

Godot has three main physics body types:

- `StaticBody2D` — immovable, other objects collide with it (walls, ground)
- `CharacterBody2D` — moved manually via script with `move_and_slide()`
- `Area2D` — detects overlap without physical response; used for triggers and pickups

Every body has a **collision layer** (what it is) and a **collision mask** (what it
detects). Both must match between two objects for any interaction to occur.

### Autoload (singleton)

An **autoload** is a script registered globally — instantiated once at startup and
accessible by name from any other script. Used for game-wide state that needs to
persist across scene changes (lives, score, settings). In this project `GameState`
is an autoload.

Register under: Project → Project Settings → Autoload.

### CanvasLayer

A **CanvasLayer** renders its children in screen space rather than world space —
meaning it ignores the camera entirely and always appears at a fixed position on
screen. Used for HUDs, overlays, and menus.

Setting its **Process Mode to Always** means it keeps running even when
`get_tree().paused = true` pauses everything else — essential for the Stroop overlay.

---

## Scene structure

```
World.tscn
├── TileMapLayer          ← level geometry
├── Character.tscn        ← player (CharacterBody2D)
├── Stroop.tscn           ← Stroop overlay (CanvasLayer)
├── UI.tscn               ← lives display (CanvasLayer)
└── Heart.tscn            ← pickup, placed via TileSet scene collection
```

---

## Step 1 — World.tscn

Scene → New Scene → root node `Node2D` → save as `scenes/World.tscn`.

Attach `scripts/World.gd`. Leave the script mostly empty for now — children and
signal wiring are added in later steps as each scene is created.

---

## Step 2 — TileMapLayer

Add a `TileMapLayer` node as a child of World.

**Create the TileSet:**
1. Select the TileMapLayer → Inspector → Tile Set → New TileSet
2. Bottom panel → TileSet tab → add atlas source → pick your tile image
3. Godot will ask about auto-detecting tiles — confirm
4. Select each solid tile → Physics tab → press F to fill collision rectangle
5. TileSet Inspector → Physics Layers → Add Element (Layer 1 = `world`)

**Collision on TileMapLayer:**
- Layer = `world` (layer 1), Mask = none

**Paint the level:**
- Bottom panel → TileMap tab → select a tile → paint ground and platforms in the viewport
- Right-click to erase

---

## Step 3 — Character.tscn

Scene → New Scene → root node `CharacterBody2D` → save as `scenes/Character.tscn`.

**Children:**
- `Sprite2D` — assign character texture in Inspector
- `CollisionShape2D` — Inspector → Shape → New RectangleShape2D, resize to fit sprite
- `Camera2D` — Inspector → Position Smoothing → enable

**Collision on CharacterBody2D:**
- Layer = `player` (layer 2), Mask = `world` (layer 1)

**Add to group:** Node tab (top right) → Groups → type `player` → Add

Attach `scripts/Character.gd`.

**Instance into World:** open `World.tscn` → right-click Node2D root →
Instantiate Child Scene → pick `Character.tscn`.

---

## Step 4 — Test it out

Godot will prompt you to select a main scene the first time you press F5 — pick
`World.tscn`. It will be saved automatically in Project Settings.

At this point:
- Player should appear and fall with gravity
- Movement and jumping should work with arrow keys
- Camera should follow the player
- Platforms should be solid

Fix anything that's wrong before continuing.

---

## Step 5 — GameState.gd + GameOver.tscn

**GameState** is a global autoload — it holds lives and handles scene transitions.

Create `scripts/GameState.gd` first, then register it:

> Project → Project Settings → Autoload → add `scripts/GameState.gd`, name = `GameState`

Also set up collision layer names while you're in Project Settings:

> General → Physics → 2D → Layer Names:
> - Layer 1: `world`
> - Layer 2: `player`
> - Layer 3: `pickup`

**GameOver.tscn:** Scene → New Scene → root node `Control` → save as
`scenes/GameOver.tscn`. Add a centered `Label` with whatever text you want.

Make sure the path in `GameState.lose_life()` matches exactly:
`res://scenes/GameOver.tscn`

---

## Step 6 — UI.tscn

Scene → New Scene → root node `CanvasLayer` → save as `scenes/UI.tscn`.

**Children:**
- `Label` — position in a corner, will display live count

Attach `scripts/UI.gd`. The script reads the initial life count from `GameState`
and connects to the `lifes_changed` signal to update the label reactively.

**Instance into World:** open `World.tscn` → Instantiate Child Scene → pick `UI.tscn`.

---

## Step 7 — Stroop.tscn

Scene → New Scene → root node `CanvasLayer` → save as `scenes/Stroop.tscn`.

**Inspector → Process Mode = Always** — required so timers keep running when
`get_tree().paused = true`.

**Children:**
- `ColorRect` named `Bg` — Anchor = Full Rect, semi-transparent dark color
- `Label` named `Text` — centered, large font, mark as unique (`%Text`)
- `Timer` named `TimeLeft` — response window, Wait Time = 4.0, mark as unique
- `Timer` named `TimeToNext` — interval between stimuli, mark as unique

Attach `scripts/Stroop.gd`. The script:
- Schedules stimuli at random 3–10s intervals via `TimeToNext`
- On trigger: picks a mismatching color name and ink color, shows the overlay,
  pauses the tree, starts the response window
- Player presses R / G / B matching the **ink color** (not the word)
- Correct → emits `winStroop`, tree unpauses
- Wrong or timeout → emits `loseStroop`, tree unpauses

**Instance into World** and wire signals in `World.gd _ready()`:
- `loseStroop` → `GameState.lose_life`
- `winStroop` → `GameState.gain_life`

---

## Step 8 — Heart.tscn

Scene → New Scene → root node `Area2D` → save as `scenes/Heart.tscn`.

**Children:**
- `Sprite2D` — assign heart/star texture
- `CollisionShape2D` — Inspector → Shape → New CircleShape2D, slightly larger than sprite
- `Timer` named `RespawnTimer` — One Shot = on, Wait Time = 8.0

**Collision on Area2D:**
- Layer = `pickup` (layer 3), Mask = `player` (layer 2)

Attach `scripts/Heart.gd`. On player overlap: calls `GameState.gain_life()`,
hides itself, starts `RespawnTimer`. On timer timeout: reappears.

**Place in the level** via TileSet scene collection source — add `Heart.tscn` as a
scene source in the TileSet, then paint heart tiles in the TileMap editor.
