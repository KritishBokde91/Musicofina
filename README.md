<p align="center">
  <img src="assets/images/logo/musicofina_logo.png" alt="Musicofina Logo" width="110" />
</p>

<h1 align="center">Musicofina</h1>

<p align="center">
  An atmospheric, dark-themed Flutter music player inspired by Spotify and elevated with frosted-glass pill navigation, physics-based motion, live album-art color extraction, and a 60fps audio-reactive visualizer.
</p>

---

## Key Highlights

- **18 Functional Screens**: Complete end-to-end music experience from animated splash & mood onboarding to discovery, library management, immersive playback, and studio tools.
- **Real Bundled Audio Library**: 14 Creative Commons tracks (`assets/audio/`) with full playback, seek, skip, shuffle, repeat (`Off` / `All` / `One`), queue reordering, and background-aware `AudioContext` focus.
- **Live Album-Art Color Extraction**: `ColorExtractor` decodes and scores cover-art pixels to dynamically tint Now Playing gradients, Mini-Player borders, Home ambient aura, and Equalizer curves.
- **Physics & 60fps Motion**: Damped harmonic spring buttons (`SpringSimulation`), radial heart-burst micro-interactions, Hero album-art transitions, and an EMA-smoothed multi-mode visualizer (`Bars`, `Wave`, `Orb`).
- **Responsive Adaptive Shell**: `LayoutBuilder` switches seamlessly between a floating frosted-glass pill dock on mobile (`<= 600 dp`) and a glassmorphic navigation rail + bottom bar on tablet/desktop (`> 600 dp`).

---

## Screen-by-Screen Guide & Real-Device Screenshots

> Captured on a physical Android device (`1080 × 2392`).

### 1. Entry, Onboarding & Adaptive Shell

- **Splash Screen (`SplashScreen`)**: Animated logo reveal with elastic spring scale, pulsing emerald/cyan radial glow, and automatic routing to Onboarding (first launch) or `MainShell`.
- **Onboarding Welcome (`OnboardingScreen`)**: Full-bleed atmospheric photography with frosted-glass brand pill, skip shortcut, and 3-page parallax introduction.
- **Onboarding Mood Picker (`OnboardingScreen` — Page 3)**: Interactive sonic mood chips (`Ambient`, `Electronic`, `Lo-Fi`, `Focus`, `Acoustic`, `Chill`) that personalize the user's listening profile.
- **Adaptive Root Shell (`MainShell`)**: Uses `LayoutBuilder` to host the floating frosted-glass pill bottom navigation bar + docked `MiniPlayer` on mobile, or an extended/compact `NavigationRail` on tablet and desktop.

| Onboarding Welcome | Sonic Mood Picker |
| :---: | :---: |
| <img src="docs/screenshots/01_onboarding_welcome.png" width="240" alt="Onboarding Welcome" /> | <img src="docs/screenshots/02_onboarding_moods.png" width="240" alt="Onboarding Moods" /> |

---

### 2. Home, Discovery & Moods

- **Home (`HomeScreen`)**: Time-of-day greeting (`Good Morning` / `Afternoon` / `Evening` / `Late Night`), quick-access pills for Sleep Timer and Settings, an editorial **THE MISTY MOUNTAINS** Hero Featured Mix card, a responsive 2–4 column **Quick Picks** grid, **Jump Back In** recent rotation, **Curated For You** playlists, **Popular Albums**, and **Featured Artists**.
- **Search (`SearchScreen`)**: Instant live filtering across tracks, artists, albums, and genres; removable recent search chips; and vibrant **Browse Moods & Genres** cards.
- **Genre Detail (`GenreDetailScreen`)**: Collapsing gradient header for the selected mood/genre with a one-tap **Play Mix** pill and filtered tracklist.

| Home | Search | Genre Detail |
| :---: | :---: | :---: |
| <img src="docs/screenshots/03_home.png" width="230" alt="Home Screen" /> | <img src="docs/screenshots/07_search.png" width="230" alt="Search Screen" /> | <img src="docs/screenshots/08_genre_detail.png" width="230" alt="Genre Detail Screen" /> |

---

### 3. Library, Playlists, Albums & Artists

- **Your Library (`LibraryScreen`)**: Filter chips (`All`, `Playlists`, `Albums`, `Artists`), `Recent` / `A–Z` sort toggle, **Create Playlist** dialog, pinned **Liked Songs** card, and full collection list.
- **Liked Songs (`LikedSongsScreen`)**: Dedicated saved-tracks view with inline search filter, play-all button, and animated heart toggles.
- **Playlist Detail (`PlaylistDetailScreen`)**: Collapsing parallax artwork header tinted with extracted palette colors, **Play All** and **Shuffle** pills, and tracklist with active equalizer indicator.
- **Album Detail (`AlbumDetailScreen`)**: Full album showcase with dynamic backdrop, release year & genre metadata, artist link, and tracklist.
- **Artist Profile (`ArtistProfileScreen`)**: Atmospheric artist banner, spring-animated **Follow / Following** toggle, monthly listener count, bio, **Popular Tracks**, and **Discography**.

| Your Library | Liked Songs | Playlist Detail | Album Detail | Artist Profile |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/09_library.png" width="175" alt="Library Screen" /> | <img src="docs/screenshots/10_liked_songs.png" width="175" alt="Liked Songs Screen" /> | <img src="docs/screenshots/04_playlist_detail.png" width="175" alt="Playlist Detail Screen" /> | <img src="docs/screenshots/17_album_detail.png" width="175" alt="Album Detail Screen" /> | <img src="docs/screenshots/12_artist_profile.png" width="175" alt="Artist Profile Screen" /> |

---

### 4. Immersive Playback & Studio Tools

- **Now Playing (`NowPlayingScreen`)**: Opened via Hero album-art transition from the `MiniPlayer`; features dynamic multi-stop ambient gradients, tap-to-cycle 60fps `AudioVisualizer` (`Bars`, `Wave`, `Orb`), interactive seekbar, spring-animated Play/Pause/Skip/Shuffle/Repeat controls, heart-burst micro-interaction, and quick pills for **Lyrics**, **EQ**, and **Sleep**.
- **Up Next Queue (`QueueScreen`)**: Live queue manager with currently playing indicator, drag-to-reorder (`ReorderableListView`), swipe-to-remove, and **Clear** action.
- **Lyrics & Liner Notes (`LyricsScreen`)**: Time-synchronized scrolling lines matched to playback position, with tap-to-seek on any timestamp.
- **Studio Equalizer (`EqualizerScreen`)**: 5-band frequency sliders (`60 Hz` – `14 kHz`), preset chips (`Flat`, `Balanced`, `Bass Boost`, `Vocal`, `Electronic`, `Late Night`), and a $C^1$-continuous Cubic Bezier frequency-response curve.
- **Sleep Timer (`SleepTimerScreen`)**: Functional countdown timer (`5m`, `15m`, `30m`, `45m`, `60m`, or `Stop at end of current track`) with glowing progress ring that automatically pauses playback.

| Now Playing | Up Next Queue | Lyrics & Sync | Studio Equalizer | Sleep Timer |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/13_now_playing.png" width="175" alt="Now Playing Screen" /> | <img src="docs/screenshots/14_queue.png" width="175" alt="Queue Screen" /> | <img src="docs/screenshots/15_lyrics.png" width="175" alt="Lyrics Screen" /> | <img src="docs/screenshots/16_equalizer.png" width="175" alt="Equalizer Screen" /> | <img src="docs/screenshots/05_sleep_timer.png" width="175" alt="Sleep Timer Screen" /> |

---

### 5. Listener Profile & Settings

- **Listener Profile (`ProfileStatsScreen`)**: Listening insights with minutes listened, tracks played, liked count, **Top Genres** distribution bars, and **Favorite Artists** shortcuts.
- **Settings (`SettingsScreen`)**: Persistent preferences via `SharedPreferences` — Dynamic Album Art Colors, High-Contrast Mode, Visualizer Style (`Bars` / `Wave` / `Orb`), Smooth Crossfade, Gapless Playback, Replay Onboarding, and Asset Credits & Licenses viewer.

| Listener Profile | Settings |
| :---: | :---: |
| <img src="docs/screenshots/11_profile_stats.png" width="240" alt="Profile Stats Screen" /> | <img src="docs/screenshots/06_settings.png" width="240" alt="Settings Screen" /> |

---

## How Musicofina Improves on Spotify's UI & Layout

1. **Floating Glassmorphic Pill Navigation & Adaptive Shell**: Replaces Spotify's flat opaque bottom bar with a translucent frosted-glass pill dock on mobile (`<= 600 dp`) and transitions via `LayoutBuilder` to a sleek navigation rail + bottom bar on tablet/desktop (`> 600 dp`).
2. **Editorial Full-Bleed Hero Mix**: Replaces repetitive top carousels with a cinematic atmospheric Hero card featuring frosted pill actions and dynamic aura.
3. **Live Album-Art Color Extraction**: Decodes and scores cover-art pixels in `ColorExtractor` to tint Now Playing gradients, Mini-Player borders, and Equalizer curves per track.
4. **Physics-Based Micro-Interactions & 60fps Visualizer**: Uses damped harmonic spring simulations (`SpringSimulation`) on controls, radial particle bursts on likes, and an EMA-smoothed multi-mode visualizer (`Bars`, `Wave`, `Orb`).
5. **Integrated Studio Tools**: Built-in 5-band Cubic Bezier Equalizer, functional Sleep Timer, time-synced Lyrics/Liner Notes, and year-round Listening Insights.

---

## Packages Used (`pubspec.yaml`)

- **`material_ui`**: Core Material UI framework for the current Flutter SDK.
- **`provider`**: Lightweight reactive state management (`PlayerProvider`, `LibraryProvider`) with `Selector` to prevent unnecessary rebuilds and keep animations at 60fps.
- **`audioplayers`**: Cross-platform audio playback engine for bundled MP3s (play, pause, seek, skip, shuffle, repeat, and background-aware `AudioContext` focus).
- **`shared_preferences`**: Persists onboarding completion, liked tracks, followed artists, and user settings locally.
- **`flutter_animate`**: Declarative staggered list reveals and entrance transitions.
- **`animations`**: Material motion transition primitives.

---

## Setup & Run

1. **Ensure Flutter is installed** (`Flutter 3.50+` / `Dart 3.14+`).
2. **Fetch dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the app**:
   ```bash
   flutter run
   ```
4. **Run static analysis & tests**:
   ```bash
   flutter analyze
   flutter test
   ```

---

## Additional Documentation

- **[DESIGN.md](DESIGN.md)** — Full Spotify UI/psychology analysis, 18-screen user flows, and animation math/algorithms.
- **[CREDITS.md](CREDITS.md)** — Attribution and Creative Commons / Unsplash / OFL licenses for all bundled audio, images, and fonts.
