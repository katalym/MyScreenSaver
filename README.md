# MyScreenSaver

[Русский](#русский) · [English](#english)

---

## Русский

Скринсейвер Windows и просмотрщик фото/видео (Delphi 13, VCL, 64 бита, без баз данных).
Интерфейс на русском и английском языках.
Версия **3.0.0.5** (задаётся вручную в `MyScreenSaverVersion.rc`, видна в окне настроек, в заголовке окна и в
свойствах файла).
Требования: `C:\Claude\Screensaver\Требования_к_приложению.md`.

### Сборка

```
MyScreenSaver.build.me.bat
```

Результат в этой же папке: `MyScreenSaver.exe` (отдельная программа) и `MyScreenSaver.scr` (скринсейвер).
Чтобы установить скринсейвер: ПКМ на `.scr` → «Установить».

Исходники: `MyScreenSaver_<Имя>.pas` (у форм ещё `.dfm`), например `MyScreenSaver_Viewer.pas`; имя модуля совпадает с именем файла.

Версия задаётся вручную в `MyScreenSaverVersion.rc` (четыре места: `FILEVERSION`, `PRODUCTVERSION` и две строки). Выложить готовые `.exe` и `.scr` на GitHub: `release_to_github.bat` (инструкция —
`release_to_github.md`).

### Режимы запуска

| Параметр | Режим |
|---|---|
| `/s` | скринсейвер (выход по движению мыши, клику или любой «чужой» клавише) |
| `/c` | окно настроек |
| `/p <hwnd>` | предпросмотр в маленьком мониторе окна «Параметры экранной заставки»: одно случайное фото |
| без параметров | отдельный просмотрщик (клавиша **C** — настройки, **F11** — полный экран, **Esc** — выход с вопросом) |

Одновременно работает только один просмотрщик или скринсейвер: если окно просмотрщика уже открыто, запуск `.scr`
(по таймеру Windows) завершается сразу, а второй запуск `.exe` выводит первое окно на передний план. Окно настроек
(`/c`) и предпросмотр (`/p`) этим не блокируются.

В отдельном просмотрщике (`.exe`) указатель мыши скрывается через 1 секунду после остановки и снова появляется при
движении мыши; пока открыто окно (информация, вопрос, настройки), он всегда виден.

### Горячие клавиши

Пробел — пауза · **S** — звук видео включить / выключить (в `.exe` и в скринсейвере — скринсейвер не закрывается, выбор запоминается; пока видео идёт без
звука, внизу экрана всё время написано «Звук выключен»; при включении звука надпись исчезает) · **I** — окно информации о файле · ← — предыдущий (сколько файлов можно пролистать назад — настройка «Назад (←), файлов», по умолчанию 100;
история хранится между запусками) · → — следующий · **F11** — полный экран (только в отдельном просмотрщике `.exe`) · Esc — выход (при открытом окне
информации закрывает только его; в отдельном просмотрщике `.exe` спрашивает «Закрыть приложение?» (кнопки «Выход» / «Продолжить» / «Пауза»: клавиши **Q** / **C** / **P** или **Alt+Q** / **Alt+C** / **Alt+P**, по умолчанию «Выход», Esc = «Продолжить»; у вопросов об удалении файла и очистке кэша кнопки «Да» / «Нет»: **Y** / **N**); пока вопрос открыт,
смена файлов и воспроизведение видео остановлены).

Мышь (только в отдельном просмотрщике `.exe`): **двойной щелчок** — полный экран, как **F11**; **правая кнопка** — меню с теми же действиями (пауза, назад, вперёд,
информация, звук видео, полный экран, настройки, поделиться, удалить файл, открыть список непроигрываемых файлов, открыть папку кэша, выход). В скринсейвере любой щелчок его закрывает.
При переходе компьютера в сон или гибернацию просмотрщик и скринсейвер закрываются сразу, без вопросов.

Окно информации — отдельное окно с заголовком: его можно перетащить на экране и на другой монитор, в следующий раз оно
откроется там же (EXIF, GPS и название места, теги, путь, размер, разрешение…; текст можно выделять и копировать,
двойной щелчок выделяет значение строки) одновременно служит окном действий — под текстом три кнопки (клавиши: **S** — Поделиться, **D** — Удалить, **C** — Закрыть, а также **Alt+S**, **Alt+D**, **Alt+C** — подчёркнутые буквы в названиях кнопок):
- **Поделиться...** — открывает по центру окно, в котором на каждое действие своя кнопка: **E-mail** (MAPI, файл во вложении: «Файл будет вложен в письмо»), **Telegram**,
  **WhatsApp**, **Facebook** (файл копируется в буфер обмена и приложение открывается, останется вставить; справа от кнопки об этом
  написано: «Файл будет скопирован в буфер обмена. Вставьте его (Ctrl+V) в чат …»),
  **Копировать изображение** (только для фото: при показе видео кнопка есть, но недоступна), **Копировать полный путь**,
  **Копировать имя файла**; справа от каждой кнопки коротко написано, что она делает;
- **Удалить** — удалить показанный файл после подтверждения (в корзину; файл на сетевом ресурсе удаляется
  безвозвратно; недоступно для файлов с HTTP/FTP);
- **Закрыть** — закрывает только окно информации (как повторное нажатие **I**), показ продолжается.

Между текстом и кнопками — строка о состоянии кэша (файлов, метаданные, показано, размер, «идёт обновление» /
«актуален») и кнопки **Открыть кэш** (папка с файлами кэша), **Сбросить показанные** (счётчики показов
обнуляются) и **Очистить всё** (кэш файлов и счётчики удаляются, папки сканируются заново; с подтверждением).
Если нажать **I** во время перехода между фото, переход отменяется, и окно показывает фото, которое было на экране.

### Конфигурация и язык

Окно настроек (`/c` или клавиша **C**) — одна форма с вкладками (у кнопок подчёркнуты буквы для **Alt+буква**); над вкладками выбор **языка интерфейса:
Русский (Russian) или English (Английский)** (по умолчанию язык Windows). Кнопка «Сохранить» применяет всё сразу.

- **Медиаколлекции** — коллекции для показа (локальные папки, UNC, HTTP-листинг, FTP; отмеченные используются)
  и исключённые папки / подпапки (файлы в них не показываются; локальные, сетевые и HTTP/FTP-адреса).
- **Фильтры** — что показывать (флажки «Показывать фото» и «Показывать видео»; хотя бы один всегда отмечен),
  видео без звука (по умолчанию включено: звук выключен), пропуск видео, у которых больше пикселей, чем у экрана
  (по умолчанию включено; проверяется при начале воспроизведения), исключение RAW-файлов (ARW, DNG, CR2, CR3, NEF,
  ORF, RAF, RW2 и др.; по умолчанию включено — RAW показываются, только если флажок снят и в Windows есть кодек).
  Группа «Исключить подпапки по шаблону» — регулярные выражения, по одному в строке: подпапка коллекции, имя которой
  подходит под шаблон (без учёта регистра, например `^DNG$` или `.*wedding.*`), и всё внутри неё не показываются.
  По умолчанию: `^dng$` и `^panoramas$`.
- **Показ** — слайд-шоу: время показа, переход между слайдами
  и его длительность, число файлов истории «назад», полный экран в окне просмотрщика (`.exe`; по умолчанию окно с заголовком), активное правило (одно, по умолчанию «случайный файл»; в списке:
  случайный файл, в этот день, рядом с текущим местом, по имени файла и по полному имени — по возрастанию и по убыванию)
  и параметры правил («в этот день», текущее место).
- **Информация** — поля окна информации (клавиша **I**): все встроенные поля (файл, размер, камера, теги XP /
  IPTC / XMP, дата съёмки, GPS, место и т. д.) можно включать и выключать (по умолчанию включены: файл, коллекция,
  расположение, разрешение, длительность, теги XP, теги IPTC/XMP, дата съёмки, GPS, место); «Добавить EXIF-тег...»
  добавляет свой тег по номеру (например `0x010E` описание, `0x013B` автор, `0x9286` комментарий) с необязательным
  названием; такие теги показываются для JPEG после встроенных полей.
- **Наложение** — поля поверх фото и видео: тот же список полей, что и на вкладке «Информация» (включая свои
  EXIF-теги; по умолчанию отмечено только «Файл»), положение (3 × 3 места; по умолчанию снизу справа), шрифт и
  размер в пунктах (по умолчанию Segoe UI, 10) и флажок «Показывать названия полей» (по умолчанию выключен). Текст рисуется на полупрозрачной тёмной плашке отдельным окном, поэтому виден и
  поверх видео; окно информации (клавиша **I**) на время показа скрывает наложение. Название места по GPS
  запрашивается в фоне, наложение обновляется, когда оно получено.

Файл настроек: `%APPDATA%\MyScreenSaver\MyScreenSaver.ini` (INI, UTF-8; в `[General]` ключи `Language=ru|en`,
`HistorySize=100` и др.; исключения в `[Exclude]`: папки `Folder1…`, шаблоны `Pattern1…`). Пароли коллекций хранятся в INI открытым текстом.

### Кэши

Все файлы кэша лежат в `%APPDATA%\MyScreenSaver\` (текст, дописывается в конец; для ключа действует последняя строка).

- `catalog.cache` — список файлов и их дата/GPS. Первая строка — `Version`, номер версии формата и сводка (фото,
  видео, с датой, с GPS), вторая — названия колонок, затем одна строка на файл:
  `F | файл | вид | есть дата | дата | есть GPS | широта | долгота`. При запуске он загружается сразу, и показ идёт
  по правилам без ожидания; в фоне папки пересканируются (новые файлы добавляются, удалённые исчезают, если
  коллекция доступна), даты и GPS читаются в фоне. Если в файле нет версии или она другая, файл удаляется и создаётся
  заново (об этом выводится сообщение). Первый запуск без кэша: пока список строится, показываются случайные фото.
- `shown.cache` — сколько раз показан каждый файл (`файл<TAB>число`). Файл считается показанным, когда он показан
  целиком и показ переходит к другому. Когда показаны все файлы, счётчики сбрасываются в 0 и начинается новый круг.
- `places.cache` — названия мест (по-английски и по-русски) для координат с точностью до 4 знаков: повторные
  запросы в OpenStreetMap не нужны, в том числе после перезапуска.
- `history.cache` — файлы, показанные ранее (для клавиши ←; их число — настройка «Назад (←), файлов»).
- `unplayable.txt` — список файлов, которые не удалось проиграть или показать (видео с ошибкой плеера или не начавшиеся за 6 секунд): по одному пути в строке, без повторов, отсортирован.
  Слишком большие видео (фильтр) и отсутствующие файлы в него не попадают; записи сами не удаляются.

Сбросить кэш можно кнопками в окне информации или удалением файлов.

### Переходы между слайдами (`MyScreenSaver_SlideView.pas`)

Эффекты: нет, **плавное затухание** (cross-fade), **через чёрное**, **сдвиг**, **шторка**, **случайный**
(для каждой смены свой эффект). По умолчанию — плавное затухание, 800 мс (100–3000 мс; не дольше половины
времени показа слайда). Стрелки ← и → задают направление сдвига и шторки (← — назад), при ручном листании
переход не длиннее 250 мс. Перед видео фото затухает до чёрного, а после видео следующее фото проявляется из
чёрного; смена видео на видео — без перехода (окно Windows Media Player нельзя смешивать с картинкой).
В INI: `Transition=none|fade|black|slide|wipe|random`, `TransitionMs=800`.

### Правила выбора (`MyScreenSaver_Rules.pas`)

`random` (по умолчанию), `onthisday` («в этот день» в прошлые годы, дата из EXIF или файла),
`location` (снято в радиусе от текущего места; место задаётся в настройках или определяется по IP).
Правила по порядку (по очереди, по кругу): `filenameasc`, `filenamedesc` (по имени файла), `fullnameasc`, `fullnamedesc` (по полному имени).
Случайный порядок равномерный: сначала показываются файлы, которые показаны меньше всего раз (`shown.cache`), и
следующий круг начинается, только когда показаны все. «В этот день» и «рядом с местом», когда все их файлы уже
показаны, показывают их повторно.
Новое правило — наследник `TMediaRule` + регистрация в `initialization`.

### Языки (`MyScreenSaver_Lang.pas`)

Все тексты интерфейса задаются парой `L('русский', 'English')`. Название места в информации о файле
запрашивается (OpenStreetMap Nominatim) на выбранном языке.

### Ограничения

- Правила, которым нужны дата/GPS, применяются только к локальным и сетевым (UNC) файлам;
  файлы с HTTP/FTP участвуют в случайном режиме (скачиваются в кэш `%TEMP%\MyScreenSaver\cache`).
- HTTP-коллекция — это страница со списком файлов (autoindex); FTP — через Indy.
- Видео воспроизводится через Windows Media Player (`WMPLib.pas`, сгенерирован `tlibimp` из `wmp.dll`).
- Поворот фото учитывается только для JPEG с EXIF Orientation 3/6/8.
- Теги читаются только из JPEG (EXIF XPKeywords, IPTC, XMP `dc:subject`).

---

## English

Windows screensaver and photo/video viewer (Delphi 13, VCL, 64-bit, no database).
The user interface is available in Russian and English.
Version **3.0.0.5** (set by hand in `MyScreenSaverVersion.rc`, shown in the settings dialog, the window title and the
file properties).
Requirements: `C:\Claude\Screensaver\Требования_к_приложению.md` (Russian).

### Build

```
MyScreenSaver.build.me.bat
```

The result is in the same folder: `MyScreenSaver.exe` (standalone program) and `MyScreenSaver.scr` (screensaver).
To install the screensaver: right-click the `.scr` → "Install".

The sources are `MyScreenSaver_<Name>.pas` (forms also have a `.dfm`), for example `MyScreenSaver_Viewer.pas`; the unit name is the
file name.

The version is set by hand in `MyScreenSaverVersion.rc` (four places: `FILEVERSION`, `PRODUCTVERSION` and two strings). To publish the finished `.exe` and `.scr` on GitHub: `release_to_github.bat`
(instruction: `release_to_github.md`).

### Run modes

| Parameter | Mode |
|---|---|
| `/s` | screensaver (exits on mouse move, click or any "foreign" key) |
| `/c` | settings dialog |
| `/p <hwnd>` | preview in the small monitor of the "Screen Saver Settings" dialog: one random photo |
| none | standalone viewer (key **C** — settings, **F11** — full screen, **Esc** — exit after a question) |

Only one viewer or screensaver runs at a time: if the viewer window is already open, starting the `.scr` (by the
Windows timer) ends at once, and a second start of the `.exe` brings the first window to the front. The settings
dialog (`/c`) and the preview (`/p`) are not blocked by this.

In the standalone viewer (`.exe`) the mouse pointer is hidden 1 second after it stopped moving and appears again when
the mouse moves; while a dialog is open (information, a question, the settings) it is always visible.

### Hotkeys

Space — pause · **S** — switch the sound of the videos on / off (in the `.exe` and in the screensaver, which does not end, the choice is remembered;
while a video plays without sound, "Sound is off" is shown at the bottom of the screen all the time and it disappears when the sound is switched on) · **I** — the file information dialog · ← — previous (how many files you can go back through is the setting "Back (←), files", 100 by default; the history
is kept between runs) · → — next · **F11** — full screen (the standalone viewer `.exe` only) · Esc — exit (with the information dialog open it
closes only the dialog; in the standalone viewer `.exe` it asks "Close the application?" (buttons "Quit" / "Continue" / "Pause": keys **Q** / **C** / **P** or **Alt+Q** / **Alt+C** / **Alt+P**, "Quit" is the default, Esc = "Continue"; the questions about deleting a file and clearing the cache have the buttons "Yes" / "No": **Y** / **N**); while the question is open,
the change of files and the playing of a video are stopped).

Mouse (the standalone viewer `.exe` only): a **double click** switches the full screen, like **F11**; the **right button** opens a menu with the same actions (pause, previous, next,
information, video sound, full screen, settings, share, delete file, open the list of unplayable files, open the cache folder, exit). In the screensaver any click ends it.
When the computer goes to sleep or hibernates, the viewer and the screensaver exit at once, without any question.

The information dialog is a window of its own with a caption: it can be dragged over the screen and to another monitor,
and it opens at the same place the next time (EXIF, GPS and place name, tags, path, size, resolution…; the text can be selected and
copied, a double click selects the value of a line) is also the dialog of actions — three buttons under the text (keys: **S** — Share, **D** — Delete, **C** — Close, and also **Alt+S**, **Alt+D**, **Alt+C** — the underlined letters of the captions):
- **Share...** — opens a dialog in the middle with a separate button for every action: **E-mail** (MAPI, the file is attached: "The file will be attached to the e-mail"), **Telegram**,
  **WhatsApp**, **Facebook** (the file is copied to the clipboard and the application is opened, you only have
  to paste; a note at the right of the button says so: "The file will be copied to the clipboard. Paste it (Ctrl+V) into the ... chat"), **Copy image** (photos only: while a video is shown the button is there but disabled), **Copy full path**, **Copy file name**; a short note at the right of every button says what it does;
- **Delete** — delete the shown file after a confirmation (to the Recycle Bin; a file on a network share is
  deleted permanently; not available for HTTP/FTP files);
- **Close** — closes only the information dialog (like pressing **I** again), the slideshow goes on.

Between the text and the buttons there is a line with the state of the cache (files, metadata, shown, size,
"updating" / "up to date") and the buttons **Open Cache** (the folder with the cache files), **Clear shown** (the
counters of shows are reset) and **Clear all** (the file cache and the counters are deleted and the folders are
scanned again; asks first). If you press **I** during a transition between photos, the transition is cancelled
and the dialog is for the photo that was on the screen.

### Configuration and language

Settings dialog (`/c` or key **C**) — one form with tabs (the buttons have underlined letters for **Alt+letter**); above the tabs the **interface language:
Русский (Russian) or English (Английский)** (the Windows language by default). "Save" applies everything at once.

- **Media collections** — the collections to show (local folders, UNC, HTTP listing, FTP; checked ones are used)
  and the excluded folders / subfolders (files in them are not shown; local, network and HTTP/FTP addresses).
- **Filters** — what to show (check boxes "Show photos" and "Show videos"; at least one always stays checked),
  silent videos (on by default: the sound is off), skipping of videos that have more pixels than the screen
  (on by default; checked when a video starts to play), exclusion of RAW files (ARW, DNG, CR2, CR3, NEF, ORF,
  RAF, RW2, etc.; on by default — RAW files are shown only if the box is unchecked and Windows has a codec).
  The group "Exclude subfolders by pattern" takes regular expressions, one per line: a subfolder of a collection whose
  name matches a pattern (ignoring case, for example `^DNG$` or `.*wedding.*`) and everything in it is not shown.
  The defaults are `^dng$` and `^panoramas$`.
- **Play** — the slideshow: display time, slide transition and its
  duration, the number of history files for "back", full screen in the viewer window (`.exe`; a window with a caption by default), the active rule (one, "random file" by default; the list: random
  file, on this day, near the current place, by file name and by full file name — ascending and descending) and the
  rule parameters ("on this day", current place).
- **Information** — the fields of the information dialog (key **I**): all built-in fields (file, size, camera,
  XP / IPTC / XMP tags, date taken, GPS, place, etc.) can be switched on and off (on by default: file, collection,
  location, resolution, duration, XP tags, IPTC/XMP tags, date taken, GPS, place); "Add EXIF tag..." adds an own
  tag by its number (for example `0x010E` description, `0x013B` artist, `0x9286` user comment) with an optional
  caption; such tags are shown for JPEG after the built-in fields.
- **Overlay** — fields over the photos and videos: the same list of fields as on the "Information" tab (including
  own EXIF tags; only "File" is checked by default), the position (3 x 3 places; bottom right by default), the
  font and the size in points (Segoe UI, 10 by default) and the check box "Show the field names" (off by default). The text is drawn on a semi-transparent dark plate by a separate
  window, so it is visible over a video as well; the information dialog (key **I**) hides the overlay while it is
  shown. The place name from GPS is requested in the background, the overlay is updated when it has arrived.

Settings file: `%APPDATA%\MyScreenSaver\MyScreenSaver.ini` (INI, UTF-8; keys `Language=ru|en`, `HistorySize=100`
etc. in `[General]`; the exclusions in `[Exclude]`: folders `Folder1…`, patterns `Pattern1…`). Collection passwords are stored in the INI as plain text.

### Caches

All cache files are in `%APPDATA%\MyScreenSaver\` (text, appended at the end; for a key the last line wins).

- `catalog.cache` — the file list and their date/GPS. The first line is `Version`, the number of the format and a
  summary (photos, videos, with date, with GPS), the second line has the column names, then one line per file:
  `F | file | kind | has date | date | has GPS | latitude | longitude`. It is loaded at start, so playback by rules
  begins at once; in parallel the folders are rescanned (new files are added, removed ones disappear if the
  collection is reachable) and dates and GPS are read in the background. A file without a version, or with another
  one, is deleted and built again (a message tells about it). First start without a cache: random photos are shown
  while the list is being built.
- `shown.cache` — how many times each file was shown (`file<TAB>count`). A file counts as shown when it was shown
  completely and the slideshow goes to another one. When every file has been shown, the counters are reset to 0 and a new round starts.
- `places.cache` — the place names (in English and in Russian) for coordinates of 4 decimals: no repeated requests
  to OpenStreetMap are needed, also after a restart.
- `history.cache` — the files shown before (for the key ←; their number is the setting "Back (←), files").
- `unplayable.txt` — the files that could not be played or shown (videos with a player error or that did not start within 6 seconds): one path per line, no duplicates, sorted.
  Videos skipped only because they are too large (filter) and missing files are not listed; entries are never removed automatically.

The caches can be reset with the buttons of the information dialog or by deleting the files.

### Slide transitions (`MyScreenSaver_SlideView.pas`)

Effects: none, **cross-fade**, **fade through black**, **slide**, **wipe**, **random** (a different effect
for every change). Cross-fade, 800 ms by default (100–3000 ms; never longer than half of the slide time).
The arrow keys ← and → set the direction of the slide and the wipe (← goes back); when you page by hand the
transition is at most 250 ms. A photo fades to black before a video, and the next photo appears from black
after a video; video to video has no transition (the Windows Media Player window cannot be blended with
a picture). In the INI: `Transition=none|fade|black|slide|wipe|random`, `TransitionMs=800`.

### Selection rules (`MyScreenSaver_Rules.pas`)

`random` (default), `onthisday` ("on this day" in previous years, date from EXIF or the file),
`location` (taken within a radius of the current place; the place is set in the settings or detected by IP).
Sequential rules (one after another, wrapping around): `filenameasc`, `filenamedesc` (by file name), `fullnameasc`, `fullnamedesc` (by full file name).
The random order is even: the files that were shown the fewest times (`shown.cache`) come first, and the next round
starts only when all were shown. "On this day" and "near the place" show their files again when all of them were
already shown.
A new rule is a descendant of `TMediaRule` plus a registration in `initialization`.

### Languages (`MyScreenSaver_Lang.pas`)

All interface texts are given as a pair `L('русский', 'English')`. The place name in the file information
is requested (OpenStreetMap Nominatim) in the selected language.

### Limitations

- Rules that need date/GPS apply only to local and network (UNC) files; HTTP/FTP files take part in the
  random mode (they are downloaded to the cache `%TEMP%\MyScreenSaver\cache`).
- An HTTP collection is a page with a file list (autoindex); FTP uses Indy.
- Video is played with Windows Media Player (`WMPLib.pas`, generated by `tlibimp` from `wmp.dll`).
- Photo rotation is applied only to JPEG with EXIF Orientation 3/6/8.
- Tags are read from JPEG only (EXIF XPKeywords, IPTC, XMP `dc:subject`).
