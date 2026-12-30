![EeveeSpotify](Images/banner.png)

# EeveeSpotify Reincarnated Clean

**Release:** `6.7.7` · **Spotify:** `9.2.10` (build `921003040`) · **iOS:** `16.1+` for this Spotify build

[Download packages](https://github.com/nodzen/EeveeSpotifyReincarnatedClean/releases/latest) · [Build locally](#build-locally) · [Common issues](common_issues.md) · [Telegram](https://t.me/ESRClean)

Clean is an independent iOS tweak maintained by [Nodzen](https://github.com/nodzen).
It keeps Spotify’s native interface and adds controls for the Home feed,
playback, lyrics and privacy. Changes from
[SideloadLabs](https://github.com/SideloadLabs/EeveeSpotifyReincarnated) are
ported selectively. The two projects have separate version numbers.

> [!NOTE]
> The 9.2.10 build was checked locally against the app binary, the packaged
> resources and automated tests. It has not been verified on a physical iPhone.
> Releases contain the tweak, **not the Spotify app or an IPA**.

## What’s new in 6.7.7

- **Settings backup.** Open **EeveeSpotify → Settings backup** to export a JSON
  file. Import checks the file and asks for confirmation before applying it.
  Restart Spotify after restoring. The Clean format covers appearance, Home
  filters and their titles, shuffle, karaoke layout, clean links, analytics
  and rating prompts. It excludes tokens, accounts, service URLs, diagnostic
  settings and per-track history.
- **Fewer repeated lyrics requests.** After two misses, Clean pauses identical
  lookups for 60 seconds. Changing the provider, metadata or options starts a
  separate lookup. Timeouts do not count as missing lyrics.

This release also includes the 6.7.6 changes: settings search, selective Home
filters, per-song karaoke timing and updated SponsorBlock playback observation
for Spotify 9.2. The build now preserves the app’s minimum iOS version.

## Using Clean

Open Spotify settings and select **EeveeSpotify**. Search by section, option
or provider name. A result opens the page containing the matching setting.

| Feature | Where to find it |
| --- | --- |
| Home filters | **Home** → hide selected sections, podcast/video recommendations or shelves by title. Filters are off by default. Restart Spotify and refresh Home after changes. |
| Karaoke timing | In full-screen word-synced lyrics, tap the clock. Adjust in 0.1 s steps up to ±5 s. **+** advances the text; tap the number to reset. Clean remembers up to 200 adjusted songs. |
| SponsorBlock | Choose podcast segment categories, manual or automatic skipping, and progress-bar markers. Coverage depends on community submissions. |
| Appearance | **Customization** → AMOLED theme, lyrics colors and cover-art options. **App icon** offers alternate icons. |
| Privacy | **Miscellaneous** → clean shared links, limit analytics and suppress rating prompts. |
| Playback | **Patching** → True Shuffle. **Experiments** contains the optional audio recorder. |

### Lyrics

Choose a source in **Lyrics**. Spicy Lyrics supports word-level timing,
LRCLIB and PetitLyrics offer synchronized lyrics where available, and Genius
provides plain text. Musixmatch requires your own token. Provider availability
and matching accuracy vary by song and region.

Enable **Genius fallback** to try plain text when your first choice fails.
**Hide on error** removes an unavailable lyrics card instead of leaving it empty.
Sharing a Spotify token with Spicy Lyrics is optional and off by default.

### Limits

Clean does not include Pixie or native offline music downloads. Playlist
sync for local files is a separate feature. Audio quality, remote Jam,
Spotify Connect and AI features depend on the account, device and Spotify’s
servers. The tweak cannot guarantee access to them.

## Packages

Choose **one** file from [Releases](https://github.com/nodzen/EeveeSpotifyReincarnatedClean/releases):

| Jailbreak environment | Package suffix |
| --- | --- |
| Rootless | `_iphoneos-arm64.deb` |
| RootHide | `_iphoneos-arm64e-roothide.deb` |

Choose by jailbreak environment, not by the phone’s processor. For a local
IPA build, supply your own compatible app package and sign the result yourself.

## Build locally

Use macOS with Xcode and the iOS SDK. The package script expects GNU Make,
`dpkg`, `ldid` and Theos at `~/theos` and/or `~/theos-roothide`. Override
these with `THEOS_ROOTLESS` and `THEOS_ROOTHIDE` if needed.

```sh
./Tests/run.sh                  # Swift suites and configuration snapshot checks
./build-debs-local.sh           # Run tests and build both packages
./build-debs-local.sh rootless  # Or choose one: rootless / roothide
```

Packages are written to `Outputs/DEBS/`. For a local IPA build:

```sh
./setup-build-ipa.sh --skip-run   # First run: install or verify dependencies
./build-ipa-local.sh /path/to/Spotify_v9.2.10.ipa
```

The IPA is written to `Outputs/IPAS/`. Set `EEVEE_DEBUG=1` for a separate
diagnostic build with a `-debug` suffix. Logs and configuration captures
can contain account or playback metadata. Do not attach them to public issues.

<details>
<summary>GitHub Actions alternative</summary>

In your fork, open **Actions → Create IPA Packages → Run workflow**. Provide
direct URLs for your own compatible IPA and the tweak package. Select
**artifacts** to download the result from the completed workflow run, not
from the Releases page. Do not use public links for private files.

</details>

The [version map](version-update-locations.txt) describes the older targets
and how Spotify 9.1 and later select their hooks. A shared hook family does
not mean every Spotify version has been tested.

## Credits and license

Based on [whoeevee](https://github.com/whoeevee)’s original work,
[Skye](https://github.com/Meeep1)’s revival and the
[SideloadLabs project](https://github.com/SideloadLabs/EeveeSpotifyReincarnated).
Thanks to [jaydenjcpy](https://github.com/jaydenjcpy),
[Ryuk](https://github.com/faroukbmiled), [Mod4](https://github.com/M0d-4),
[estrogencat](https://github.com/estrogencat) and the
[community contributors](contributors.json).

Recent adaptations include [settings backup](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/commit/a25e253),
[settings search](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/pull/426),
[SponsorBlock](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/pull/410),
[window selection](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/pull/316)
and [lyrics retries](https://github.com/SideloadLabs/EeveeSpotifyReincarnated/pull/429).

[GPL-3.0](LICENSE). Independent project, not affiliated with or endorsed by Spotify.
Use at your own risk.
