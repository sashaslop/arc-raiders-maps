ARC RAIDERS MAPS - offline interactive maps for Mac
====================================================

All 7 maps: Dam Battlegrounds, The Spaceport, Buried City, Blue Gate,
Stella Montis, Riven Tides, Pendola Pass.
Map images and markers come from MetaForge (metaforge.app) community data.


WHAT'S INSIDE
-------------
  ARC Raiders Maps.app   Menu with all 7 maps. Click one (or press 1-7).
  Map Apps/              One app per map that opens it directly:
                         Dam Battlegrounds, The Spaceport, Buried City,
                         Blue Gate, Riven Tides, Pendola Pass.
                         (Stella Montis is in the menu app.)
  app/                   The maps, markers and icons used by every app.
                         Don't move or rename it.
  native/                Source for rebuilding the apps (only needed on Intel Macs).


INSTALL
-------
1. Unzip and put the "ARC Raiders Maps" folder somewhere permanent,
   e.g. your Documents folder. Keep everything inside it together.
2. First launch of each app: right-click it -> Open -> Open.
   (macOS warns because the apps aren't from the App Store.)
3. If macOS says an app "is damaged and can't be opened", open Terminal
   and run this once (adjust the path if you put the folder elsewhere):

     xattr -dr com.apple.quarantine ~/Documents/"ARC Raiders Maps"

4. Optional: drag any app into your Dock.

Requirements: macOS 13 or newer, Apple-silicon Mac (M1 or newer),
internet connection (the map library and font load online).

Intel Mac? Install Apple's free developer tools once, then rebuild the apps:
     xcode-select --install
     cd ~/Documents/"ARC Raiders Maps"/native && ./make_apps.sh


USING THE MAPS
--------------
- Sidebar: show/hide labels, loot zones and every marker type. Search filters
  the list. Your choices are remembered per map.
- Spaceport, Blue Gate and Stella Montis have floor buttons (e.g. Surface / Tunnels).
- Press F (or click the tab on the sidebar edge) to hide/show the sidebar.
- Click any marker for details.
- Menus: Cmd+R to reload, Cmd + / Cmd - to zoom, Ctrl+Cmd+F for full screen.

ROUTES ("My routes" at the top of the sidebar)
- "+ New route" (or press R), then click the map to add points.
  Drag a point to move it, click a point to remove it, click the line to
  insert a point. Undo = Backspace, Esc = cancel, Enter = save.
- In the list: show/hide, zoom to it, edit, click the color dot to change its color,
  double-click the name to rename, "..." for duplicate / reverse / export / delete.
- "Export routes" saves a file you can send to friends; "Import routes" loads one.
- Routes are saved on your Mac (View menu -> Show Saved Data in Finder) and
  shared by all the map apps.


AUTOMATIC BACKUPS - nothing gets lost by accident
--------------------------------------------------
Open "Backups & recently deleted" at the bottom of My routes. Three safety nets:

1. Recently deleted: deleted routes wait here for 30 days. Click Restore.
2. Restore points: a snapshot of all your routes is saved automatically a few
   seconds after every change, and when you open a map (the last 40 are kept).
   Click Restore to bring back any routes that are missing since then.
3. Backup files: every time you OPEN or QUIT an app, a backup file of all your
   routes (all maps) is saved to:
       Documents > ARC Raiders Maps Backups
   (only when something changed; the newest 50 are kept).
   "Back up now" saves one immediately. To restore, click "Import a backup
   file" and pick one - the file picker opens in that folder.
   (Also: View menu -> Show Route Backups in Finder.)

Restoring never deletes or overwrites your current routes - it only adds back
the ones that are missing. Backup files also work in the Windows version.


UPDATING TO A NEW VERSION
-------------------------
When a new version is out, the menu and the map sidebar show an "Update
available" banner (checked on GitHub at most every 6 hours, needs internet).
1. Click "Download" - the new zip lands in your Downloads folder.
2. Quit the map apps, unzip, and replace your old "ARC Raiders Maps" folder
   with the new one (same place, e.g. Documents).
3. First launch: right-click -> Open again (or the xattr command above).
Your routes, settings and backups are stored outside the app folder, so they
stay. "Later" hides the banner until the next version.


GET NEW MARKERS FROM METAFORGE
------------------------------
In Terminal:
     cd ~/Documents/"ARC Raiders Maps"/app && python3 build.py

If it says "No module named requests", run once:  pip3 install --user requests
Map images missing or patchy? Delete that map's folder in app/tiles and
run build.py again - it re-downloads the images of any map without a folder.


TROUBLESHOOTING
---------------
- "App is damaged / can't be opened": run the xattr command in INSTALL step 3.
- "Map files not found": keep the apps inside the "ARC Raiders Maps" folder,
  next to the "app" folder (don't drag a map app out on its own - put an alias
  in the Dock or on the Desktop instead).
- Black map / no markers: check your internet connection, then View -> Reload.
- Routes missing: open "Backups & recently deleted" (see above).
- Wrong icon in the Dock: remove it from the Dock and drag the app in again.
