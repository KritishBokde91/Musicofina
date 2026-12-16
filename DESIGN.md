# Musicofina — UI/UX, Psychology & Architecture Design Document

## 1. Analysis of Spotify's UI

### Navigation
- **Shallow 3-tab root (`Home`, `Search`, `Your Library`)** paired with a **persistent docked Mini-Player** above the bottom navigation bar.
- **Why it works**: Keeps primary destinations within one thumb tap and preserves playback context everywhere.
- **Musicofina Improvement**: Replaces the flat, opaque bottom bar with a **floating frosted-glass pill navigation bar** (inspired by atmospheric minimalist UI references) on narrow viewports (`<= 600 dp`) and transitions seamlessly via `LayoutBuilder` into an **adaptive glassmorphic navigation rail** on tablet/desktop (`> 600 dp`), keeping thumb reach effortless on mobile and screen real estate balanced on large displays.

### Layout & Visual Hierarchy
- **Home**: 2-column compact "Quick Picks" grid at the top, followed by horizontal carousels ("Jump back in", "Made for you").
- **Hierarchy**: Album art is the primary anchor; track title is high-contrast white, artist/metadata is muted gray.
- **Musicofina Improvement**: Introduces a **full-bleed Hero Featured Mix card** with scroll-linked parallax and dynamic album-art ambient aura, reducing the visual clutter of dozens of identical square carousels and giving the top of Home an editorial, cinematic focal point.

### Color Use
- Spotify uses near-black (`#121212`) surfaces with a single brand accent (`#1DB954`) and subtle top-down radial gradients on playlists/Now Playing.
- **Musicofina Improvement**: Deep obsidian canvas (`#090A0F`) with **live album-art color extraction** (`ColorExtractor`) that tints the Now Playing backdrop, Hero card aura, and equalizer glow in real time—creating a bespoke mood for every track while maintaining WCAG-compliant text contrast.

### Typography
- Spotify uses Circular (geometric sans-serif) with tight tracking on headings.
- **Musicofina Improvement**: Pairs **Space Grotesk** (600 weight, 30–36 px) for editorial headings and hero titles with **Inter** (400–600 weight, 12–24 px) for crisp UI legibility, tabular-feeling timers, and track metadata.

### Motion & Personalization
- Spotify's transitions are mostly standard platform pushes and basic modal sheets, with static progress bars.
- **Musicofina Improvement**: Every key transition uses **physics-based spring simulations**, **Hero album-art morphing**, **staggered list reveals**, and a **60fps audio-reactive FFT-style visualizer** so the interface feels alive and physically responsive to touch and sound.

---

## 2. Psychology Behind the Design

| Design Choice | Psychological Mechanism | Impact on User | How Musicofina Applies & Improves It |
|---|---|---|---|
| **Persistent Mini-Player + One-Tap Play** | **Zeigarnik Effect & Friction Reduction** | Eliminates dead ends; keeps the active "listening loop" visible and controllable in < 200 ms. | Frosted-glass floating mini-player with live mini-visualizer bars, swipe-to-skip, and Hero morph into Now Playing. |
| **Quick-Pick Grid + Time-of-Day Greeting** | **Hick's Law & Contextual Priming** | Reduces choice paralysis by surfacing 4–6 familiar anchors immediately on launch. | Dynamic greeting ("Good Morning / Afternoon / Evening / Late Night") paired with a 2-column quick-pick grid + 1 editorial Hero Mix. |
| **Dynamic Album-Art Color Extraction** | **Emotional Contagion & Mood Congruence** | Colors prime emotional state (warm amber for acoustic, electric cyan/violet for synthwave) before a note is heard. | Multi-stop radial ambient gradients extracted directly from each track's cover art pixels, smoothly cross-fading on track change. |
| **Micro-Interactions (Heart Burst, Spring Play Button)** | **Operant Conditioning & Tactile Feedback** | Makes liking/saving feel rewarding rather than administrative, increasing library curation. | Underdamped spring scale-bounce on Play/Pause and Like buttons with radial particle burst. |
| **Variable-Ratio Discovery (Mood Pills & Related Mixes)** | **Dopamine-Driven Exploration** | Makes browsing feel like discovery rather than searching a spreadsheet. | Visual Genre/Mood cards with bespoke gradients and instant "Play Mix" triggers. |
| **Listening Stats & Top Genres** | **Self-Expression & Identity Reinforcement** | Users feel seen and understood by their music app (the "Wrapped" effect year-round). | Always-available Profile & Listening Insights screen with animated counters and genre distribution. |

---

## 3. Screen Architecture (18 Functional Screens)

1. **SplashScreen** — Animated brand mark reveal with spring physics and ambient glow; routes to Onboarding (first launch) or MainShell.
2. **OnboardingScreen** — 3-page parallax atmospheric showcase with floating glassmorphic pills, mood preference selection, and smooth entry into the app.
3. **MainShell** — Responsive adaptive container (`LayoutBuilder`): floating pill bottom nav + mini-player on mobile (`<= 600 dp`), adaptive navigation rail + docked bar on tablet/desktop (`> 600 dp`).
4. **HomeScreen** — Personalized greeting, Hero Featured Mix with parallax & dynamic aura, 2-column Quick Picks, Recently Played carousel, and Curated Playlists/Albums with staggered reveals.
5. **SearchScreen** — Live instant filtering across tracks, artists, albums, and playlists, recent search chips, and animated Genre/Mood Browse grid.
6. **GenreDetailScreen** — Mood/genre-filtered tracks and playlists with one-tap "Play Mix" header.
7. **LibraryScreen** — Filterable personal library (All, Playlists, Albums, Artists), sort controls, Liked Songs pinned card, and Create Playlist dialog.
8. **LikedSongsScreen** — Dedicated Liked Songs view with dynamic header, shuffle-play pill, inline filter, and heart toggle.
9. **PlaylistDetailScreen** — Collapsing parallax header with extracted palette, Play/Shuffle pills, staggered tracklist, and add/remove track actions.
10. **AlbumDetailScreen** — Album showcase with dynamic backdrop, release metadata, tracklist with live equalizer indicator, and "More by Artist".
11. **ArtistProfileScreen** — Atmospheric artist banner, spring-animated Follow toggle, monthly listeners, Top Tracks, Discography, and Bio.
12. **NowPlayingScreen** — Immersive full-screen player via Hero album-art transition: dynamic multi-stop gradient, 60fps smoothed visualizer, interactive scrubber, spring controls, and quick pills for Lyrics/Queue/EQ/Sleep Timer.
13. **QueueScreen** — Live "Up Next" manager with current track highlight, drag-to-reorder (`ReorderableListView`), swipe-to-remove, and clear queue.
14. **LyricsScreen** — Time-synchronized scrolling lyrics & liner notes synced to playback position, with tap-to-seek.
15. **EqualizerScreen** — 5-band interactive equalizer (60 Hz – 14 kHz) with preset chips and smooth Catmull-Rom/cubic bezier frequency curve (`CustomPainter`).
16. **SleepTimerScreen** — Functional countdown sleep timer (15m, 30m, 45m, 60m, End of Track) with circular progress ring that pauses playback automatically.
17. **ProfileStatsScreen** — Listening insights with animated counters, top genres bar, favorite artists, and recent history.
18. **SettingsScreen** — Persistent preferences (`SharedPreferences`): Crossfade, Gapless Playback, Dynamic Album Colors, Visualizer Style, High-Contrast Mode, Reset Onboarding, and Asset Credits viewer.

---

## 4. Animation Math & Algorithms

### A. Damped Harmonic Oscillator (Spring Physics)
Used for the Play/Pause button press, Like heart burst, and card press micro-interactions:
$$x(t) = 1 - e^{-\zeta \omega_0 t} \left(\cos(\omega_d t) + \frac{\zeta}{\sqrt{1 - \zeta^2}} \sin(\omega_d t)\right)$$
where $\omega_0 = \sqrt{k / m}$ is the natural frequency, $\zeta = c / (2\sqrt{mk})$ is the damping ratio ($\zeta < 1$ for underdamped bounce), and $\omega_d = \omega_0 \sqrt{1 - \zeta^2}$. Implemented via Flutter's `SpringSimulation(SpringDescription(mass: 1, stiffness: 320, damping: 18), ...)`.

### B. Exponential Moving Average (EMA) FFT-Style Visualizer Smoothing
To render a fluid 60fps audio-reactive visualizer without jitter:
$$h_i[t] = \alpha \cdot \text{target}_i[t] + (1 - \alpha) \cdot h_i[t - 1]$$
where $\text{target}_i[t]$ combines multi-harmonic sine envelopes modulated by playback state and track BPM/energy, and $\alpha \in [0.18, 0.32]$ acts as a low-pass smoothing filter (fast attack, smooth decay).

### C. Cubic Bezier Equalizer Frequency Curve
Given 5 band gain points $P_0 \dots P_4$, control points for each segment $(P_i, P_{i+1})$ are computed as:
$$C_{1,i} = \left(\frac{x_i + x_{i+1}}{2}, y_i\right), \quad C_{2,i} = \left(\frac{x_i + x_{i+1}}{2}, y_{i+1}\right)$$
ensuring $C^1$-continuous horizontal tangents at every band node for a silky studio-grade EQ curve.

### D. Scroll-Linked Parallax & Scale Interpolation
For collapsing headers and Hero cards:
$$p = \text{clamp}\left(\frac{\text{offset}}{H_{\max} - H_{\min}}, 0.0, 1.0\right)$$
Background image translates by $-0.35 \cdot \text{offset}$ while scaling by $1.0 + 0.08 \cdot (1 - p)$ on overscroll, creating depth separation between foreground typography and background photography.

### E. Album Art Dynamic Color Extraction
Images are decoded and downsampled to a $24 \times 24$ RGBA buffer via `dart:ui`. Pixels are scored by saturation and luminance ($S \cdot (1 - |L - 0.5|)$) so near-black/near-white pixels are ignored, yielding a vibrant primary accent and a deep muted backdrop tint.
