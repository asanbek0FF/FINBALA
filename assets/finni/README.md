# Фини в FINBALA

Вставьте сцену [Finni.tscn](scenes/Finni.tscn) в сцену приложения. Корень персонажа типизирован как `FinniCharacter`. В нейтральной позе он стоит на локальном уровне Y = 0, смотрит вдоль +Z и имеет высоту около 3.6 единицы. У демо собственные свет, камера, фон и интерфейс. Основную сцену FINBALA я оставил на существующем персонаже, чтобы подключение Фини можно было проверить независимо от комнат и маршрутов уроков.

## Файлы

- [Редактируемая модель Blender](blender/finni_rigged.blend)
- [Игровая модель GLB](models/finni_rigged.glb)
- [Демонстрационная сцена](demo/FinniDemo.tscn)
- Студийные рендеры [анфас](blender/finni_studio.png), [три четверти](blender/finni_three_quarter.png) и [профиль](blender/finni_side.png)
- [Список 69 клипов](animations/clips.json) с длительностью, цикличностью и назначением
- [Резервная копия исходного GLB](source/finni_original.glb)

## Скульпт и риг

Исходный GLB состоит из 29 отдельных деталей и содержит цвет в вершинах. Его координаты используют Z как вертикаль. В Blender сохраняется Z вверх, а экспорт glTF переводит вертикаль в Y. Риг использует две skinned-сетки и два PBR-материала. Отдельные перья головы, крыльев и хвоста объединены в гладкие оболочки. Лапы соединены со стопами, клюв разделён на две половины. Цельный контур стопы сохраняет вид фото, а зоны трёх пальцев на стопу сгибаются отдельными костями. Веки и стилизованный узор рта разработаны под форму фото. Фотореференс показывает анфас, поэтому глубина, профиль, поведение при деформациях и свет восстановлены вручную по имеющимся данным.

В Blender включите Overlays и Pose Mode, чтобы увидеть кольца. `Root` управляет всем персонажем, `Pelvis` — центром тяжести. Кости `Chest`, `Head`, `Shoulder_*`, `Wing_*_01`, `Wing_*_02` и `Wing_*_Tip` дают независимое FK. В Object Properties рига можно плавно менять параметры `Leg_IK_L/R` и `Wing_IK_L/R`: 0 соответствует FK, 1 — IK. Цели `CTRL_Foot_*`, `CTRL_Wing_*` и полюса `CTRL_Knee_*`, `CTRL_WingPole_*` редактируются в Pose Mode. При переключении для сохранения текущей позы вручную совместите IK-цель с концом цепи. Параметр `Gaze_L/R` переключает глаз на `CTRL_Gaze_*`. У сетки `Face` в Shape Keys 33 формы. Нижний клюв можно повернуть костью или открыть морфом. Для одной анимации используйте один из этих способов.

При сборке позы, в которых стопа ушла бы под пол, корректируются двухзвенным расчётом цепи ноги. Слои NLA в исходнике заглушены для нейтрального открытия. В NLA Editor включайте по одному одноимённому треку на риге и на `Face`, если у клипа есть мимика. Скрипт экспортирует вычисленные позы деформирующих костей и морфы. Редакторские контроллеры, студийные лампы, фон и камера остаются в Blender-файле.

## Godot API

```gdscript
@onready var finni: FinniCharacter = $Finni

func greet() -> void:
    finni.set_emotion(&"happy", 0.85)
    finni.follow_camera(true)
    finni.wave(&"right")
    finni.speak("Привет! Сегодня мы изучаем финансы.")
```

`play_animation()`, `set_locomotion()` и `jump()` управляют базовой анимацией. `set_locomotion(0…2)` смешивает idle → walk → run на месте. Для перемещения приложения двигайте корень сцены. `jump()` запускает все три стадии. `sit` и отдельные стадии прыжка удерживают последнюю позу до переключения. `play_animation(&"stand_up")`, `play_animation(&"wake_up")` и `play_animation(&"jump_land")` возвращаются к idle. `set_animation_speed()` задаёт скорость микшера.

`look_at_target(Vector3)` принимает мировую точку. Есть `look_at_object(Node3D)`, `clear_look_target()`, `follow_cursor()`, `follow_camera()` и `set_eye_direction(side, Vector2)`. `blink(true)` выполняет двойное моргание, `wink(side)` — одностороннее. `set_wing_pose(side, Vector3)` и `set_wing_tip(side, Vector3)` принимают радианы вокруг осей персонажа. Стороны `left` / `right` соответствуют обозначениям `L` / `R` модели. `set_expression(name, 0…1)` задаёт вес морфа, `set_mouth_open(0…1)` управляет клювом, `reset_pose()` возвращает нейтральную позу.

`speak(text, recording, cues)` принимает необязательный `AudioStream` и точные метки `{"time": 0.4, "duration": 0.12, "viseme": &"viseme_A"}` в секундах. PCM WAV даёт амплитуду из сигнала. Слова без меток разбиваются на приближённые виземы. Текст без записи использует системный TTS, если среда и установленный голос его предоставляют. Для этого включён параметр Audio → General → Text to Speech в проекте. Демо воспроизводит короткое синтезированное русское приветствие из комплектного WAV и проверяет синхронизацию с ним. Сигналы сцены — `animation_started`, `animation_finished`, `emotion_changed`, `speech_started`, `speech_finished`.

В AnimationTree работают StateMachine, BlendSpace1D, аддитивное дыхание и четыре OneShot-слота. Фильтр жестов оставляет локомоцию ног в базовом слое. Реакция поверх жестов ослабляет вторичные движения. Взгляд, выражение, моргание и речь сводятся отдельно. `animation_quality` регулирует частоту обновления и вторичные движения. `pause_offscreen` останавливает обновление позы за пределами кадра, при этом речь доигрывает. Для кликов по персонажу включите `physics_object_picking` у Viewport либо вызывайте `react_to_touch()` напрямую.

## Сборка и проверка

Команды запускаются из корня проекта. `blender` и `godot` можно заменить полными путями к исполняемым файлам.

```powershell
blender --background --factory-startup --python-exit-code 1 --python assets/finni/blender/build_finni.py -- --render
blender --background --python-exit-code 1 assets/finni/blender/finni_rigged.blend --python assets/finni/tests/verify_blender.py
godot --headless --path . --editor --import
godot --headless --path . --script res://assets/finni/tests/finni_smoke.gd
godot --path . --resolution 1000x700 --script res://assets/finni/tests/render_check.gd
godot --path . res://assets/finni/demo/FinniDemo.tscn
```

Blender-тест перепроверяет сохранённый риг, манифест, экспорт, нормализацию весов, деформации и переключение IK. Godot-тест проходит все клипы, проверяет кривые циклов, структуру импорта, сигналы и одновременную работу слоёв. Графический тест запускается с обычным драйвером и проверяет, что смена позы меняет фактически отрисованный кадр. Android и iOS требуют замеров на целевых устройствах.

