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

## 3D vehicle assets

Run `INSTALL_3D_ASSETS.bat` once after updating. It downloads three CC0 GLB models into `ROADLIFE/assets/vehicles`: a detailed tractor cab, a dry-van semitrailer and an executive sedan. Close and reopen Godot after installation so the editor imports them. The models are from 3DAssets.dev and are released under CC0 1.0.

## Current prototype

- Small procedural map with a main road, side streets, houses with collision bodies, cargo yard, warehouse and fuel station.
- Imported CC0 3D tractor, dry-van semitrailer and executive sedan models; primitive vehicle bodies have been removed.
- Camera modes: 1 cockpit, 2 rear chase, 3 front view. Tab switches vehicles.
- W/S throttle and reverse, A/D steering, Space brake, E interact.
- Basic cargo delivery, money, refuelling and HUD.
- Improved longitudinal/lateral vehicle movement, transparent glazing and extra model details.

## Status

Early prototype, not a finished game. The trailer hitch is still an approximation; suspension and wheel rotation are not implemented. Runtime validation in Godot is still required; Godot is not installed in the development environment.

See `ROADLIFE/PROJECT_HANDOFF_RU.md` and `ROADLIFE/CHANGELOG_0.3_RU.md` for Russian development notes.
