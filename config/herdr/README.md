# herdr

Deploys to `~/.config/herdr`.

## Plugins

`plugins/` holds the source for locally-authored herdr plugins — currently
just `dev-layout`, a three-pane workspace bootstrapper bound to `prefix+d`
in `config.toml`.

`plugins.json` and `.plugins.lock` are not committed: herdr writes them when
a plugin is linked, and they record this machine's absolute paths. On a new
machine, re-link after deploying:

```sh
herdr plugin link config/herdr/plugins/dev-layout
```

(relative to wherever `~/.config/herdr` ends up, e.g. `~/.config/herdr/plugins/dev-layout`
once deployed).
