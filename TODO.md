# TODO + ресерч-заметки

Внутренний файл форка. Проверять пункты по мере выхода новых версий Spotify / апстрима.

## Clean 6.7.7 · Spotify 9.2.10 (921003040)

Сравнение с [SideloadLabs 7.6.0](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/tree/741d761).
Это выборочный перенос, не слияние веток. В IPA остались классы SettingsListViewController,
Element_List и ProgressBar.Slider. У Player_CommonImpl.SPTPlayerServiceImplementation
есть `provideStateObservable`, а `addPlayerObserver:` и `seekTo:` находятся у SPTEsperantoPlayer.
Поэтому караоке и SponsorBlock используют один наблюдатель. Наличие методов в IPA не
гарантирует, что конкретная учётная запись получает нужные данные.

Снимок из `conf9.2` уже в бандле под именем `resolveconfiguration_9_2.bnk`.
Версия 9.2.10 выбирает этот ресурс. Два отдельных пути 9.2 проверяются тестами URL.
Атрибуты аккаунта из текстовых файлов в сборку не включаются.

**Проверить на iPhone:**

- В разделе резервных копий экспортировать JSON, поменять один фильтр главной,
  восстановить копию и перезапустить. Проверить, что фильтр вернулся, а вход сохранён.
- Найти «шафл», «караоке», «скрыть лишние» и «sponsor block» в настройках EeveeSpotify.
  Проверить открытие соответствующего раздела, возврат и очистку строки.
- На главной скрыть одну подборку, перезапустить Spotify и обновить ленту.
  Убедиться, что быстрый доступ и личные миксы сохранились. Проверить сброс фильтра.
- В караоке с синхронизацией по словам нажать часы, выставить +0,3 с, открыть другой
  трек и вернуться. Сдвиг должен быть только у первого трека. Нажатие на число — сброс.
- На подкасте с разметкой включить SponsorBlock, изменить категорию, отключить его
  и перейти к музыке. Не должно остаться полосок и самопроизвольных перемоток.

**Кандидаты на следующий перенос (в эту сборку не входят):**

1. [Сопоставление треков, #417](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/pull/417).
   Добавить тесты для названий с несколькими скобками, feat. и диакритикой; не смешивать
   концертные, студийные версии и ремиксы.
2. [Двойное нажатие и скрытие карточки авторов, #428](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/pull/428).
   В Clean нет исходных PlayerGestures и PlayerDeclutter, поэтому переносить как отдельные
   настройки и проверить конфликты с жестами караоке и SponsorBlock.
3. [Анимированная обложка экрана блокировки, #350](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/pull/350).
   Отделить от Liquid Glass и проверить расход батареи и переключение треков.

## Что ещё надо сделать

1. **Локализационный долг, ~20 языков.**
   ru / ja / fa закрыты (коммиты `f6117be`, `9e75729`). Остальные языки не переведены
   по форк-ключам: SponsorBlock (action_*, categories*, skipToast*, managing*...),
   амолед, приватность-тумблеры, иконки, recorder. Объём: от 25 (pl) до 140 (ko/bg/de-CH) ключей.
   Список недостающих ключей на язык:
   ```bash
   grep -rhoE '"[a-z][a-zA-Z0-9_]*"\.localized' Sources/EeveeSpotify/Settings/ \
     | sed 's/"//g; s/\.localized//' | sort -u > /tmp/ui_keys.txt
   python3 - <<'EOF'
   import re, glob
   ui = [l.strip() for l in open("/tmp/ui_keys.txt") if l.strip()]
   for f in sorted(glob.glob("layout/Library/Application Support/EeveeSpotify.bundle/*.lproj/Localizable.strings")):
       have = set(re.findall(r'^(\w+) = ', open(f, encoding="utf-8").read(), re.M))
       miss = [k for k in ui if k not in have]
       if miss: print(f.split("/")[-2], len(miss), miss[:5])
   EOF
   ```
   Путь в подсказках брать из локализованного `miscellaneous = ...` каждого языка.

2. **Spotify 9.2+: remote-config путь.**
   На 9.2 конфигурация едет через `remote-config-resolver/v3/configuration`;
   `rewriteRemoteConfigurationData` теперь применяет тот же список замен и тот же
   бандл-снапшот (при «Overwrite configuration»), что bootstrap/customize.
   Осталось проверить на устройстве по логу `[RemoteConfig] Rewrote`: если клиент
   применяет только bootstrap/customize, фичам на free нужен другой канал.

3. **Musixmatch: апстрим выпилил целиком** (e3dc64d, ~35 файлов).
   Проверить, жив ли источник вообще (токен-флоу мог умереть). Если мёртв — порт удаления,
   иначе в настройках висит нерабочий источник текстов.

4. **(опционально) DJ hardening** — см. ресерч ниже, п. «Что можно закрепить».

## AI DJ на free — ресерч-заметки

**Эмпирика:** на этом форке (Spotify 9.1.90, free-аккаунт) AI DJ появился сам и работает:
лента, голос, интерактив. Считался server-side Premium-фичей — фактически нет.

**Почему работает (разобрано по коду):**
- Внутреннее имя AI DJ у Spotify — **«endless»**: модули `ios-endless-djmusic-impl`,
  `ios-endless-djsettings-impl`, `ios-endless-aidjinteractivity-impl`.
- Твик подменяет серверную remote-configuration (bootstrap/customize) на **бандл-снапшот
  Premium-аккаунта**: `resolveconfiguration_9_1_76.bnk` (для 9.1.76+; выбирает
  `BundledConfigurationPolicy`). Снапшот несёт DJ-флаги **включёнными**:
  - `enable_backend_personas = true`, `enable_language_selection = true`,
    `enable_mic_permission_dialog_pause/declined_narration = true`
    (`interactivity_timeout`, `market_for_disclaimer` — enum, дефолт)
  - в legacy-снапшоте ещё: `enable_npv_scroll_card = true`, `show_your_dj_nudge = true`,
    `ios-endless-djmusic-impl.interactivity_container_entrypoint` (enum).
- Preserve-лист (`ServerSidedFeaturePolicy.liveConfigurationAssignmentScopes`) scopes
  `endless` не содержит → флаги доходят целиком. Product state форсится в Premium →
  точки входа (карточка на доме/NPV, настройки) открываются.
- Т.е. DJ приехал «пассажиром» со снапшотом, отдельного кода в твике нет.
- **Сервер фид free-токену не режет** (проверено только эмпирически, на устройстве).
  Класс как у color-lyrics (гейт клиентский); противоположность download'ам
  (там сервер отвечает NOT_ALLOWED).

**Проверяемое предсказание:** выключить «Overwrite configuration» в настройках патчинга
(patchType ≠ .requests тоже) и перезапустить — DJ должен исчезнуть.

**Открытые вопросы (вот тут ресерч):**
- Какой endpoint отдаёт DJ-ленту/голос? Поймать на устройстве: включить debug-лог,
  нажать DJ, искать в `eeveespotify_debug.log` строку `[NET] resume task=...` /
  response-патчи. Кандидаты по смыслу: `particulate`, `sonic`, `dj-*` на spclient.
- Сервер не гейтит по tier'у ИЛИ аккаунт/рынок попал в бесплатную DJ-когорту?
  (Spotify раскатывал DJ на новые рынки; веб-поиск при разборе падал 403 — повторить.)
  Различить: если когорта — DJ живёт и без «Overwrite configuration».
- Гейтится ли DJ-интерактив (микрофон/обратная связь) отдельно от самой ленты?
  В снапшоте есть `is_interactivity_allowed_for_es_mx` — похоже, рыночные флаги.

**Что можно закрепить (если решим, что фича стабильная):**
- Перенести endless-флаги в `propertyReplacements` (modifyAssignedValues) — тогда DJ
  переживает перегенерацию снапшота и расхождения версий. Осторожно: рыночные флаги
  (`is_interactivity_allowed_*`, `market_for_disclaimer`) не форсить.
- Для 9.2+: п.2 выше (применять снапшот в remote-config-resolver) — без этого DJ
  на 9.2 может отвалиться.

**Риски / что убьёт фичу:**
- Spotify добавит tier-check на фид (как сделал с download'ами) — в любой момент.
- Переименование `endless`-модулей в новой версии → снапшот перестаёт матчиться.
- Переход на 9.2+ без порта remote-config-пути.

**Как читать .bnk:** парсер — `Tests/ResolveConfigurationSnapshot/test.py`
(field 1 = assignment_id, field 3 = AssignedValue; внутри: f1 = PropertyID
(scope f1 / name f2), f3 = BoolValue (значение f1), f5 = EnumValue).
