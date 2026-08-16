# Dev Layout Bootstrap

A [Herdr](https://herdr.dev) plugin that arranges the current pane into a
three-pane development workspace: **two stacked panes on the left, one
full-height pane on the right.**

```
+----------+-------------+
| left-top |             |
+----------+   right     |
| left-bot |  (full ht)  |
+----------+-------------+
```

All three panes are plain shells named `left-top`, `left-bottom`, and `right`.
No commands are run automatically — fill each pane in as you like.

## Requirements

- Herdr `0.7.0+`
- Lua `5.4+`

## Install

From this directory:

```sh
herdr plugin link .
```

## Use

```sh
herdr plugin action invoke setup --plugin curtis.dev-layout
```

Run it from the pane you want to become the top-left pane. You can also bind
the `setup` action to a keybinding in your Herdr config.

## Customize

Edit the tweakables at the top of `setup.lua`:

- `RIGHT_WIDTH` — fraction of total width given to the right pane (default `0.5`)
- `LEFT_SPLIT` — fraction of the left column given to the bottom pane (default `0.5`)

To auto-run a command in a pane, add a line after its `rename`, e.g.:

```lua
herdr("pane", "run", right_pane, "nvim .")
```

## Notes

The panes are normal Herdr panes after creation. The plugin does not clean them
up or manage their lifecycle.
