# Celopedia plugin

The folder submitted to the Claude plugin directory. It holds only the plugin manifest, the icon and a copy of `skills/`.

`skills/` here is a mirror of the top-level `skills/`; CI fails when they differ. After changing the skill, refresh the mirror:

```
rsync -a --delete skills/ plugin/skills/
```
