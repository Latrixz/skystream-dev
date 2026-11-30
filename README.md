<div align="center">

# SkyStream Dev

A community build of [SkyStream](https://github.com/akashdh11/skystream) with watch parties, profiles, sync and a lot of TV polish.

[![Download](https://img.shields.io/github/v/release/Latrixz/skystream-dev?style=for-the-badge&label=Download&color=1f6feb)](https://github.com/Latrixz/skystream-dev/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/Latrixz/skystream-dev/total?style=for-the-badge&color=2ecc71)](https://github.com/Latrixz/skystream-dev/releases)
[![Telegram](https://img.shields.io/badge/Telegram-csasian-26A5E4?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/csasian)
[![License](https://img.shields.io/badge/License-GPL--3.0-f39c12?style=for-the-badge)](LICENSE)

<img src="screenshots/dev/home.png" width="820" alt="Home, with a source's categories">

</div>

> **SkyStream Dev is a modified version of SkyStream, made by [Akash (akashdh11)](https://github.com/akashdh11).** The app, its design and its extension engine are the work of Akash and the project's contributors; this build adds the features below. It installs next to the original, and problems with it should be reported to us, not to the original project.

> **The app comes without any video sources.** It plays what the extensions you install provide. Please don't make or use extensions that break the law where you live.

## What this build adds

### 👥 Watch party

Watch in step with friends, each on their own device and from their own source. Nothing is streamed between you: only play, pause and position are shared.

<p align="center"><img src="screenshots/dev/watch-party-chat.png" width="820" alt="The chat panel beside the video"></p>

- **Start from the title's page, the player or Home**; friends join with a 6-character code or by scanning a QR code
- **Stays in step by itself**: small differences are evened out unnoticeably, and it waits for someone whose video stalls
- **Everyone gets the host's video**: when a source offers several versions of an episode, the party opens the same one for everybody, and lets you line yours up when it isn't available
- **Chat** in a see-through panel beside the video, and messages that float across it
- **Reactions**, quick phrases for TV remotes, and a way to hide someone's messages
- Join late, rejoin after a restart, and "Still watching?" when everyone has fallen asleep
- The host decides whether everyone can control playback

| | |
|:---:|:---:|
| <img src="screenshots/dev/watch-party.png" width="420" alt="The party window"> | <img src="screenshots/dev/watch-party-joining.png" width="420" alt="Joining a party"> |
| <img src="screenshots/dev/watch-party-messages.png" width="420" alt="Messages over the video"> | <img src="screenshots/dev/watch-party-phone.png" width="200" alt="Chat on a phone"> |

### 🙂 Profiles

Everyone has their own Continue Watching, bookmarks and tracker accounts, with a 3D profile picture and an optional 4-digit PIN.

<p align="center"><img src="screenshots/dev/profiles.png" width="640" alt="Who's watching?"></p>

### 🔄 Sync between your devices

Continue Watching, bookmarks, profiles and your API keys follow you between phone, TV, Mac and PC. Add a device by scanning a QR code or with a 6-digit PIN. No account needed.

| | |
|:---:|:---:|
| <img src="screenshots/dev/sync.png" width="420" alt="Sync on a computer"> | <img src="screenshots/dev/sync-tv.png" width="420" alt="Sync on a TV"> |

### 📥 Downloads that save streams

Episodes that only stream (HLS) can be saved too, with pause and resume. Downloads go gently, so sites don't block you halfway.

### 📺 Made for TV remotes

- The remote moves cleanly row by row, with a clear focus ring
- **Light graphics** for TV boxes and slower PCs (automatic), for smoother scrolling
- **Volume levelling**: quiet episodes come up to a normal level

### 🧩 Better with CloudStream sources

- Browse a source's own **categories**, with its filters, sorting and search
- HD/4K badges, results as you type, full lists for every row, and a nicer source picker
- A source's own links play before backups from other sources
- `cloudstreamrepo://` links open in the app

### And also

- **Trakt, AniList, MyAnimeList and Simkl** sign-in, per profile
- **Check for updates** in Settings, beside the check at launch
- A Pink theme, subtitle fixes, DNS fixes, and many smaller things

Everything SkyStream itself offers is here too: live TV, Nuvio plugins and Stremio add-ons, subtitles from OpenSubtitles, SubDL and SubSource, intro skipping, external players, and 40+ languages. See the [original project](https://github.com/akashdh11/skystream) for the full list.

## Install

Get the latest version from **[Releases](https://github.com/Latrixz/skystream-dev/releases/latest)**.

| Device | File |
|:--|:--|
| **Android phone** | `skystream-dev-android-arm64-v8a-….apk` (older phones: `armeabi-v7a`) |
| **Android TV / TV box** | `skystream-dev-android-armeabi-v7a-….apk` |
| **Windows** | `skystream-dev-windows-x64-setup-….exe` (or the `.zip`, without installing) |
| **Mac** (Apple silicon and Intel) | `skystream-dev-macos-universal-….dmg` |
| **iPhone / iPad** | `skystream-dev-ios-unsigned-….ipa` |

<details>
<summary><b>Android and Android TV</b></summary>

Open the APK and tap **Install**. You may need to allow installing from your browser or file manager. It installs beside the original SkyStream.
</details>

<details>
<summary><b>Windows</b></summary>

Run the setup file; it installs for your account and needs no administrator. With the `.zip`, extract all of it to a folder first, then run `skystream.exe` there. If Windows warns about an unknown publisher, choose **More info → Run anyway**.
</details>

<details>
<summary><b>Mac</b></summary>

Open the `.dmg` and drag SkyStream Dev to Applications. The app isn't notarized, so the first time go to **System Settings → Privacy & Security** and click **Open Anyway**. If macOS says it's damaged, run this once in Terminal:

```bash
xattr -cr "/Applications/SkyStream Dev.app"
```
</details>

<details>
<summary><b>iPhone and iPad</b></summary>

The `.ipa` is unsigned and has to be sideloaded with [Sideloadly](https://sideloadly.io/) or [Impactor](https://impactor.khcrysalis.dev/) and your own Apple ID. Afterwards, trust your Apple ID under **Settings → General → VPN & Device Management**.
</details>

<details>
<summary><b>Linux</b></summary>

We don't publish Linux builds. Build it from source, or use the [original SkyStream](https://github.com/akashdh11/skystream/releases).
</details>

## Add sources

In **Settings → Extensions** you can add SkyStream, CloudStream, Nuvio and Stremio extensions. For Asian dramas, movies and anime there's our own CloudStream repository, [CloudStream Asian](https://github.com/Latrixz/cloudstream-asian): enter the short code `csasian`, or

```
https://raw.githubusercontent.com/Latrixz/cloudstream-asian/main/repo.json
```

## Privacy

- **Sync** keeps your Continue Watching, bookmarks and profiles on our sync server under your sync code. API keys are encrypted on your device first, so the server can't read them. Syncs nobody has used for 6 months are deleted. It is off until you start it, and you can stop it anytime.
- **Watch party** sends the room what is playing and where, your profile's name and picture, and what you say in chat. All of it is deleted with the room, ten minutes after the last person leaves. It is off until you start or join one.

## Community and help

Questions, requests and problems: **[t.me/csasian](https://t.me/csasian)**, or [open an issue](https://github.com/Latrixz/skystream-dev/issues) here.

## Build from source

```bash
git clone https://github.com/Latrixz/skystream-dev.git
cd skystream-dev
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Desktop builds need a JDK 17 or newer. Details are in [CONTRIBUTING.md](docs/CONTRIBUTING.md). The servers are in [`sync-worker`](sync-worker) and [`party-worker`](party-worker), so you can run your own.

## Credits

- **[SkyStream](https://github.com/akashdh11/skystream)** by **[Akash (akashdh11)](https://github.com/akashdh11)** and [its contributors](https://github.com/akashdh11/skystream/graphs/contributors). If you like this app, please give the original a star.
- [CloudStream](https://github.com/recloudstream/cloudstream), whose extensions the app can run.
- Metadata from [TMDB](https://www.themoviedb.org/). This product uses the TMDB API but is not endorsed or certified by TMDB.

## License

[GNU General Public License v3.0](LICENSE) (GPL-3.0-only), as the original. SkyStream Dev has been modified from SkyStream since November 2026; this repository is its source.
