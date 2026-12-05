## What this changes

## How to test on your machine

```bash
git fetch origin && git checkout <branch>
./install.sh
systemctl --user restart plasma-plasmashell
```

## What to paste back if it breaks

```bash
journalctl --user -b -t plasmashell --no-pager | grep -iE 'parabolictasks|qml' | tail -n 50
```

## Checklist
- [ ] `CHANGELOG.md` updated
- [ ] `KPlugin.Version` in `package/metadata.json` bumped if user-visible
