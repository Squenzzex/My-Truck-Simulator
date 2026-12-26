# My Truck Simulator

Godot 4.x prototype: a stylized low-poly mix of Euro Truck Simulator and My Summer Car. Windows 11 is the first target.

## Install and open

1. Download the repository with **Code → Download ZIP**.
2. Extract the archive to a permanent folder.
3. Install Godot 4.x Standard: https://godotengine.org/download/windows/
4. In Godot Project Manager choose **Import** and select `ROADLIFE/project.godot`.
5. Run with F6/F5. You can also launch `ROADLIFE/ЗАПУСК.bat` if Godot is on PATH.

## Update the game

After the first installation, do not download and extract a new ZIP for every update.

1. Close the game and Godot Editor.
2. Run `UPDATE.bat` from the main project folder.
3. Wait for `git pull --ff-only origin main` to finish. Git downloads only new changes and updates the whole repository without replacing your local project history.

The updater does not overwrite uncommitted local changes. If Git reports a conflict or refuses the fast-forward, stop and resolve the local changes before updating. Godot's standard `user://` save data is stored outside the project folder.

## 3D assets

Run `INSTALL_3D_ASSETS.bat` once from the repository root. It installs:
- A European-style cab-over articulated truck with semitrailer (CC0, Tevy).
- Textured PBR GLB assets for roads, terrain, houses, warehouse, fuel station, street furniture and a car (CC0, Low Poly City Kit).
- Pine and broadleaf tree models (CC0, Nature & Countryside pack).

All visible scenery in the current prototype is instantiated from imported GLB models; remaining box shapes are invisible physics colliders only. Close/reopen Godot after installation and wait for asset import to complete.

## Current prototype

- Small map assembled from imported PBR road, terrain, building, vegetation and street-prop models.
- Imported European cab-over articulated rig and imported GLB environment assets.
- Camera modes: 1 cockpit, 2 rear chase, 3 front view. Tab switches vehicles.
- W/S throttle and reverse, A/D steering, Space brake, E interact.
- Basic cargo delivery, money, refuelling and HUD.
- Improved longitudinal/lateral vehicle movement, transparent glazing and extra model details.

## Status

Early prototype, not a finished game. The trailer hitch is still an approximation; suspension and wheel rotation are not implemented. Runtime validation in Godot is still required; Godot is not installed in the development environment.

See `ROADLIFE/PROJECT_HANDOFF_RU.md` and `ROADLIFE/CHANGELOG_0.3_RU.md` for Russian development notes.
