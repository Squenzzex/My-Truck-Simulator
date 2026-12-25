# My Truck Simulator / ROADLIFE

Godot 4.x prototype: a stylized low-poly mix of Euro Truck Simulator and My Summer Car. Windows 11 is the first target.

## Open the project

1. Download the repository with **Code → Download ZIP**, or clone it with Git.
2. Install Godot 4.x Standard: https://godotengine.org/download/windows/
3. In Godot Project Manager choose **Import** and select `ROADLIFE/project.godot`.
4. Run with F6/F5. You can also launch `ROADLIFE/ЗАПУСК.bat` if Godot is on PATH.

## Current prototype

- Small procedural map with a main road, side streets, houses with collision bodies, cargo yard, warehouse and fuel station.
- Procedural truck, independent spring-damper trailer and Panamera-inspired sedan.
- Camera modes: 1 cockpit, 2 rear chase, 3 front view. Tab switches vehicles.
- W/S throttle and reverse, A/D steering, Space brake, E interact.
- Basic cargo delivery, money, refuelling and HUD.
- Improved longitudinal/lateral vehicle movement, transparent glazing and extra model details.

## Status

Early prototype, not a finished game. The trailer hitch is still an approximation; suspension and wheel rotation are not implemented. Runtime validation in Godot is still required; Godot is not installed in the development environment.

See `ROADLIFE/PROJECT_HANDOFF_RU.md` and `ROADLIFE/CHANGELOG_0.3_RU.md` for the Russian handoff and development notes.
