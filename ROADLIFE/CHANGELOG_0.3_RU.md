# 0.3-dev

- Ввод обрабатывается через _input: Tab не зависит от GUI-фокуса.
- Коллайдеры при переключении транспорта меняются через set_deferred.
- Управление использует продольную и боковую скорость; боковое скольжение постепенно гасится.
- Ускорение и торможение перенастроены.
- У грузовика три оси (6 колёс).
- Стёкла кабины и седана полупрозрачные.
- Добавлены детали грузовика, седана и задней части прицепа.

Runtime-проверка в Godot 4.x ещё не выполнена.

## Wheel animation
- Added rolling animation for truck, sedan and trailer wheels.
- Wheel rotation speed follows each vehicle's longitudinal movement, including reverse.
- This is a visual animation; suspension and full trailer-joint physics remain future tasks.
