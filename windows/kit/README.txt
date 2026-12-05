=====================================================================
  ARC RAIDERS MAPS for Windows - offline interactive maps
=====================================================================

All 7 maps: Dam Battlegrounds, The Spaceport, Buried City, Blue Gate,
Stella Montis, Riven Tides and Pendola Pass - with every marker, labels,
loot zones, floors, filters, search, and your own saved routes.
Map images and markers come from MetaForge (metaforge.app) community data.

You need: Windows 10 or 11, Microsoft Edge (built into Windows) or Google
Chrome, and an internet connection (the map library and font load online).


---------------------------------------------------------------------
 1. INSTALL (2 minutes)
---------------------------------------------------------------------
 1. BEFORE unzipping: right-click the zip > Properties > tick "Unblock"
    (bottom of the General tab, if it's there) > OK.
    This stops Windows from blocking the launchers later.
 2. Right-click the zip > "Extract All..." and extract it to a permanent
    place, e.g. your Documents folder. Do NOT run anything from inside the
    zip without extracting - it won't work.
 3. Open the extracted "ARC Raiders Maps" folder and double-click
    "Create desktop shortcuts.bat".
    -> You get shortcuts with map icons on your Desktop and in the Start menu:
       "ARC Raiders Maps" (menu with all 7 maps) and one per map.
 4. Done. Double-click a shortcut to open that map in its own window.

 Keep everything inside the "ARC Raiders Maps" folder together. If you move
 the folder later, run "Create desktop shortcuts.bat" again.


---------------------------------------------------------------------
 2. WHAT'S IN THE FOLDER
---------------------------------------------------------------------
 ARC Raiders Maps.bat          Opens the menu with all 7 maps.
 Map Launchers\                One launcher per map (opens it directly).
 Create desktop shortcuts.bat  Makes Desktop + Start menu shortcuts with icons.
 Refresh markers.bat           Downloads the newest markers from MetaForge.
 app\                          The maps themselves. Don't rename or move it.
 README.txt                    This file.

 The .bat launchers and the shortcuts do the same thing - use whichever
 you like. The shortcuts look nicer (they have icons and can be pinned).

 WHICH BROWSER OPENS THE MAPS? (picked automatically, every time)
 Maps always open as their own app window - no tabs, no address bar.
   1. If Google Chrome is already running, the map uses Chrome
      (so a second browser doesn't start - the lightest option).
   2. Otherwise your default browser is used, if it's Chrome, Edge or Brave.
   3. Otherwise Microsoft Edge (built into Windows).
 Want a specific browser always? See "The map opens in a normal browser tab"
 in TROUBLESHOOTING (browser.txt).


---------------------------------------------------------------------
 3. USING THE MAPS
---------------------------------------------------------------------
 - Drag to move, mouse wheel to zoom, click a marker for details.
 - Left sidebar: show/hide labels, loot zones and every marker type.
   "All" / "None" per section, "Show all" / "Hide all" at the top.
   Type in the box to filter the list. Choices are remembered per map.
 - Spaceport, Blue Gate and Stella Montis have floor buttons
   (Surface / Tunnels etc.) at the top of the sidebar.
 - Press F (or click the small tab on the sidebar's edge) to hide or show
   the sidebar.
 - From the menu window, "<- All maps" goes back to the map list.
 - Ctrl + / Ctrl - to zoom the whole page, Ctrl+0 to reset, F11 full screen,
   Ctrl+R to reload.


---------------------------------------------------------------------
 4. ROUTES  ("My routes" at the top of the sidebar)
---------------------------------------------------------------------
 Create:  click "+ New route" (or press R), then click on the map to add
          points. The bar at the top shows points and distance in meters.
            - drag a point to move it
            - click a point to remove it
            - click the line to insert a point between two others
            - Backspace = undo, Esc = cancel, Enter = save
          Type a name and click "Save route".
 Manage:  in the route list:
            (dot)  click to change color      ●  show / hide
            ⌖      zoom to the route          ✎  edit the points
            double-click the name to rename it
            ...    rename, duplicate, reverse direction, export, delete
 Share:   "Export routes" saves a .json file (to your Downloads folder).
          "Import routes" loads one - from you, a friend, or the Mac version.

 IMPORTANT: routes are stored inside your browser (Edge or Chrome).
   - Use the same browser every time (the launchers/shortcuts already do).
   - Clearing your browser's "cookies and site data" deletes them - and the
     restore points below. Keep a backup FILE (see next section).


---------------------------------------------------------------------
 5. AUTOMATIC BACKUPS - getting deleted routes back
---------------------------------------------------------------------
 Click "Backups & recently deleted" at the bottom of My routes:

 1. Recently deleted - deleted routes wait here for 30 days. Click Restore.
 2. Restore points - saved AUTOMATICALLY a few seconds after every change and
    every time you open or close a map (the last 40 are kept). Click Restore
    to bring back routes that are missing since then.
 3. Backup files - click "Download backup file" to save ALL your routes
    (every map) as one file in your Downloads folder. Keep it somewhere safe
    (e.g. OneDrive or a USB stick). A yellow reminder appears in My routes
    when your last backup file is more than 7 days old.
    To restore: "Import a backup file" (or "Import routes") and pick it.

 Restoring never deletes or overwrites your current routes - it only adds
 back the ones that are missing. Backup files from the Mac version work too.

 Why no automatic backup FILES on Windows? Web browsers are not allowed to
 save files on their own, so the restore points (1 and 2) are automatic and
 the file (3) is one click.


---------------------------------------------------------------------
 6. UPDATING TO A NEW VERSION
---------------------------------------------------------------------
 When a new version is out, the menu and the map sidebar show an "Update
 available" banner (checked on GitHub at most every 6 hours, needs internet).
 1. Click "Download" - the browser downloads the new Windows zip.
 2. Close the map windows. Right-click the zip > Properties > Unblock > OK.
 3. Extract it and replace your old "ARC Raiders Maps" folder with the new one
    (same place, e.g. Documents).
 4. Run "Create desktop shortcuts.bat" again.
 Your routes stay: they live in your browser, not in the folder (use the same
 browser as before). "Later" hides the banner until the next version.


---------------------------------------------------------------------
 7. GETTING NEW MARKERS FROM METAFORGE
---------------------------------------------------------------------
 One-time setup: install Python from https://www.python.org/downloads/
 and in the installer TICK "Add python.exe to PATH".

 Then double-click "Refresh markers.bat" whenever you want the newest
 community markers. The first time it also installs a small helper package
 ("requests") automatically. It takes about a minute. Re-open the map
 windows afterwards.

 (Manual way, in Command Prompt:
    cd "%USERPROFILE%\Documents\ARC Raiders Maps\app"
    py build.py          or:  python build.py )


---------------------------------------------------------------------
 8. TROUBLESHOOTING
---------------------------------------------------------------------
 "Windows protected your PC" (blue SmartScreen box) when running a .bat
   -> Click "More info" > "Run anyway". It appears because the files came
      from the internet. To stop it for good: delete the folder, right-click
      the zip > Properties > tick "Unblock" > OK, and extract again.

 A black window flashes and nothing opens / "Could not find ..."
   -> You probably ran it from inside the zip. Extract the zip first
      (right-click > Extract All...) and run it from the extracted folder.
   -> Make sure the "app" folder is still next to the launchers.

 The map opens in a normal browser tab, or in the "wrong" browser
   -> To always use one browser, create a file named browser.txt inside
      app\windows\  containing the full path to that browser, for example:
        C:\Program Files\Google\Chrome\Application\chrome.exe
        C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe
      It's used from the next launch on (no need to recreate shortcuts).

 The window opens but the map is black / no markers / no sidebar
   -> Check your internet connection (the map library loads online), then
      press Ctrl+F5 in the map window.
   -> Use Edge or Chrome. Very old browsers are not supported.
   -> Antivirus or a company network can block the map library
      (cdnjs.cloudflare.com). Try another network, or allow that site.

 Markers show, but the map picture is missing or patchy
   -> Some map image files are missing. Delete that map's folder inside
      app\tiles\ (e.g. app\tiles\dam) and run "Refresh markers.bat" - it
      re-downloads a map's images when its folder is missing.

 "Create desktop shortcuts.bat" fails / says scripts are disabled
   -> Some work/school PCs block PowerShell. Use the .bat launchers instead
      (ARC Raiders Maps.bat and the Map Launchers folder): right-click one >
      "Send to" > "Desktop (create shortcut)". Or make a shortcut by hand:
      right-click Desktop > New > Shortcut, and paste (one line, with your
      own path; spaces must be written as %20):
        "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --app="file:///C:/Users/YOURNAME/Documents/ARC%20Raiders%20Maps/app/index.html"

 Shortcuts stopped working after moving the folder
   -> Run "Create desktop shortcuts.bat" again from the new location.

 I deleted a route by mistake
   -> My routes > "Backups & recently deleted" > Recently deleted > Restore.

 My routes are gone
   -> First try "Backups & recently deleted" > Restore points > Restore.
   -> If that list is empty too, browser data was cleared or you opened the
      map in a different browser (routes live inside the browser you used).
      Import your last backup file: "Import a backup file".
      (That's why the occasional backup file is a good idea.)

 "Export routes" / "Download backup file" seems to do nothing
   -> Look in your Downloads folder, or at the browser's download icon. If
      the browser asks where to save, choose a place and click Save.

 Refresh: "Python was not found"
   -> Install Python from python.org with "Add python.exe to PATH" ticked.
   -> If Windows opens the Microsoft Store instead: Settings > Apps >
      Advanced app settings > App execution aliases > turn OFF
      "python.exe" and "python3.exe", then install from python.org.
   -> Restart the PC after installing, then try again.

 Refresh: errors about pip, SSL, certificates or "connection"
   -> Check your internet / VPN / proxy and try again later. The maps you
      already have keep working - nothing is deleted when a refresh fails.

 The sidebar disappeared
   -> Press F, or click the orange "Filters" tab on the left edge.

 Text or icons are too small/large
   -> Ctrl + and Ctrl - in the map window (Ctrl+0 resets).

 Still stuck? Delete the folder, extract the zip again, and run
 "Create desktop shortcuts.bat". Your routes are not affected (they live in
 the browser), but export them first to be safe.


---------------------------------------------------------------------
 Map data (c) MetaForge community contributors. ARC Raiders (c) Embark
 Studios. Unofficial fan project, for personal use.
---------------------------------------------------------------------
