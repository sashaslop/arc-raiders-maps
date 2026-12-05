<p align="center">
  <img src="docs/icon.png" width="128" alt="ARC Raiders Maps icon">
</p>

<h1 align="center">ARC Raiders Maps</h1>

<p align="center">
  Offline interactive maps for <b>ARC Raiders</b> - all 7 maps, every marker, your own routes.<br>
  Native app for <b>macOS</b> · app windows for <b>Windows</b> · free.
</p>

<p align="center">
  <a href="https://github.com/sashaslop/arc-raiders-maps/releases/latest/download/ARC-Raiders-Maps-mac.zip"><b>⬇ Download for Mac</b></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/sashaslop/arc-raiders-maps/releases/latest/download/ARC-Raiders-Maps-windows.zip"><b>⬇ Download for Windows</b></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/sashaslop/arc-raiders-maps/releases">All releases</a>
</p>

<p align="center">
  <img src="docs/screenshots/map.jpg" alt="Dam Battlegrounds with markers, labels, loot zones and two saved routes" width="900">
</p>

## Features

- **All 7 maps** - Dam Battlegrounds, The Spaceport, Buried City, Blue Gate, Stella Montis, Riven Tides, Pendola Pass
- **Every marker** from the MetaForge community map (45,000+): containers, ARC enemies, nature, events, quests, locations - each type can be shown or hidden
- **Labels and loot zones** (abundant / decent loot areas), searchable filters, choices remembered per map
- **Floors** for Spaceport, Blue Gate and Stella Montis (surface / tunnels / bottom floor)
- **My routes** - draw routes on the map, see the distance in meters, rename, change colors, edit points, reverse, duplicate, export and import
- **Never lose a route** - recently deleted (30 days), automatic restore points, and on Mac an automatic backup file every time you open or quit the app
- **Works offline** once installed - map images are stored on your computer
- **Runs in its own window** - a native Mac app for each map (plus a menu app), or Edge/Chrome app windows with icons on Windows
- **Easy marker updates** from MetaForge (one command on Mac, one click on Windows)
- **Update notifications** - the app tells you when a new version is out, with a one-click download for your system
- **Clean, light "glass" design** with a floating sidebar you can hide (press **F**)
- **Coming soon:** trials tips & routes for each week's ARC Raiders trials

<p align="center">
  <img src="docs/screenshots/menu.jpg" alt="Map menu" width="440">
  <img src="docs/screenshots/backups.jpg" alt="Backups and recently deleted" width="440">
</p>
<p align="center">
  <img src="docs/screenshots/stella.jpg" alt="Stella Montis with floor switching" width="440">
</p>

## Install

### macOS (Apple silicon, macOS 13+)

1. Download **[ARC-Raiders-Maps-mac.zip](https://github.com/sashaslop/arc-raiders-maps/releases/latest/download/ARC-Raiders-Maps-mac.zip)** and unzip it.
2. Move the **ARC Raiders Maps** folder to a permanent place, e.g. *Documents*. Keep everything inside it together.
3. First launch: **right-click** an app → **Open** → **Open** (the apps are not from the App Store).
   If macOS says the app *is damaged*, run once in Terminal:
   ```bash
   xattr -dr com.apple.quarantine ~/Documents/"ARC Raiders Maps"
   ```
4. Open **ARC Raiders Maps.app** (menu) or any app in **Map Apps**. Drag them to the Dock if you like.

Intel Mac: run `xcode-select --install` once, then run `native/make_apps.sh` to build the apps for your Mac.

### Windows 10 / 11

1. Download **[ARC-Raiders-Maps-windows.zip](https://github.com/sashaslop/arc-raiders-maps/releases/latest/download/ARC-Raiders-Maps-windows.zip)**.
2. Right-click the zip → **Properties** → tick **Unblock** → OK. Then right-click → **Extract All…** (e.g. into *Documents*).
3. Double-click **Create desktop shortcuts.bat** → shortcuts with map icons appear on the Desktop and in the Start menu.
4. Click a shortcut - the map opens in its own app window (no tabs). It uses Chrome if it's already running, otherwise your default browser (Chrome, Edge or Brave).

Full instructions and troubleshooting are in the `README.txt` inside each zip.

## Using it

| | |
|---|---|
| Show / hide markers | click a type in the sidebar · *All* / *None* per section · search box |
| Hide the sidebar | press **F** or click the tab on its edge |
| Draw a route | **+ New route** (or **R**) → click the map · drag points to move · click a point to remove · Enter to save |
| Recover routes | **Backups & recently deleted** at the bottom of *My routes* |
| Share routes | **Export routes** → send the file → **Import routes** (works between Mac and Windows) |

## Updating the app

When a new version is released, the menu and the map sidebar show an **Update available** banner with a **Download** button for your system.
Unzip it and replace your old `ARC Raiders Maps` folder (on Windows, run *Create desktop shortcuts.bat* again). Routes and settings are kept.

## Updating the markers

New community markers appear on MetaForge all the time. To pull them:

- **Mac:** `cd ~/Documents/"ARC Raiders Maps"/app && python3 build.py`
- **Windows:** double-click **Refresh markers.bat** (needs [Python](https://www.python.org/downloads/), installer option *Add python.exe to PATH*)

## Building from source

```bash
git clone https://github.com/sashaslop/arc-raiders-maps.git
cd arc-raiders-maps/app
pip3 install --user requests pillow
python3 build.py            # downloads markers + map tiles for all maps (~110 MB)
python3 make_thumbs.py      # menu previews
cd ../native && ./make_apps.sh            # macOS apps
cd ../windows && ./make_windows_zip.sh    # Windows package
```

| Folder | What's in it |
|---|---|
| `app/` | the viewer (`map.html`, `routes.js`, `store.js`), map config, icons, data scripts |
| `native/` | the macOS app (`MapViewer.swift`, a small WebKit window) and its build script |
| `windows/` | Windows launchers, shortcut maker, README and zip script |

## Credits & disclaimer

- Map images, marker data, labels and icons come from the **[MetaForge](https://metaforge.app/arc-raiders/map)** community map - thank you to everyone who adds and fixes markers there.
- **ARC Raiders** and its map artwork are © **Embark Studios**.
- This is an unofficial fan project, not affiliated with or endorsed by Embark Studios or MetaForge. If you are a rights holder and want something changed or removed, please [open an issue](https://github.com/sashaslop/arc-raiders-maps/issues).
- Code is MIT-licensed (see [LICENSE](LICENSE)); the map content is not covered by that license.
