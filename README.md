<div align="center">

# One UI-tify

> **Successor to [One UI Translucent Glass (Legacy)](https://github.com/Kiyosenso/oneui-translucent-glass-spicetify):** Coming from the original v1.x Legacy theme, **One UI-tify (v2.0)** brings a complete One UI 9.5 visual & performance overhaul while keeping the signature lag-free translucent glass experience.

**A lag-free, all-in-one One UI-inspired Spotify theme for Spicetify — featuring One UI 9.5 media controls, a centered One UI clock widget with live visualizer, an intertwined arched Row 1, a top-left 3-dot quick menu with a built-in Spotify update blocker, and further optimization for smooth scrolling on Windows and Linux.**

![Version](https://img.shields.io/badge/Version-v2.0-blue?style=flat-square)
![License](https://img.shields.io/github/license/Kiyosenso/oneui-translucent-glass-v2?style=flat-square)
![Stars](https://img.shields.io/github/stars/Kiyosenso/oneui-translucent-glass-v2?style=flat-square)
![Spicetify](https://img.shields.io/badge/Spicetify-Marketplace%20Theme-1DB954?style=flat-square&logo=spotify)
![Performance](https://img.shields.io/badge/Performance-Lag--Free-00C853?style=flat-square)

<br />

![One UI-tify Preview](./preview.jpg)

> ⭐ **Enjoying the theme?** Drop a star on [GitHub](https://github.com/Kiyosenso/oneui-translucent-glass-v2) so more people can discover it in Spicetify Marketplace!

<details>
<summary>More dynamic color previews (adapts automatically to every track)</summary>

![Crimson Mood Preview](./preview-red.jpg)
![Golden Mood Preview](./preview-gold.jpg)

</details>

</div>

---

## 🆕 What's New in v2.0 (Upgrading from Legacy)

| Feature | Details |
| :--- | :--- |
| **One UI 9.5 Media Controls & Bottom Bar** | Redesigned floating frosted-glass player pill with circular One UI 9.5 playback buttons, a smooth 30fps wavy seekbar, and symmetrical **Prev** / **Next** side pills — plus improved cross-platform translucency for Linux & Windows. |
| **Centered One UI Clock & Visualizer** | System clock widget centered cleanly below Row 1 with a Samsung lockscreen-inspired aurora visualizer that reacts to active playback. |
| **Intertwined Arched Row 1** | 8-column arched quick-access cards suspended along a curved string with hover-only marquee scrolling for long titles. |
| **3-Dot Quick Menu + Block Spotify Updates** | Minimal borderless top-left 3-dot menu (`Settings`, `Reload Spotify`, `Fullscreen`, and **Block Spotify Updates** with ready-to-copy PowerShell commands & instructions) that closes cleanly on any outside click or `Esc`. |
| **Further Optimized** | Lighter rendering, reduced hover/animation overhead, no scroll-container blur stutter, and Linux/Windows image & compositor compatibility fixes. |

### v2.0 Feature Showcase

| One UI 9.5 Media Controls & Wavy Seekbar | Centered Clock & Aurora Visualizer |
| :---: | :---: |
| ![One UI 9.5 Media Controls](./assets/feature-playerbar.png) | ![Centered Clock Visualizer](./assets/feature-clock.png) |

| Intertwined Arched Row 1 | 3-Dot Quick Menu + Block Updates |
| :---: | :---: |
| ![Intertwined Arched Row 1](./assets/feature-row1.jpg) | ![3-Dot Quick Menu](./assets/feature-menu.png) |

---

## ✨ Core Highlights

| Feature | Details |
| :--- | :--- |
| **Lag-Free Performance** | Built to run smoothly on low-end laptops and integrated GPUs without scroll stutter, frame drops, or slow app startup. |
| **Dynamic Blurred Backdrop** | Automatically adapts to the currently playing track's album art (`songchange` & `onplaypause`) with cached cover art for instant boot. |
| **One UI Frosted-Glass Pill** | Center-staged floating bottom player bar (`blur(36px) saturate(200%)`) with marquee track info and permanent `+`/`✓` action visibility, flanked symmetrically by an instant **Prev** skip pill on the bottom-left and an instant **Next** skip pill on the bottom-right. |
| **Glassy Header & Traffic Lights** | Borderless `48px` translucent squircle top-bar controls and custom macOS-style window controls on Windows (`Minimize` / `Maximize` / `Close`), leaving full translucent glass across the header. |
| **Seamless Translucent Panels** | Borderless rounded (`24px`) left library bar, middle view, and right Now Playing sidebar with smoked-glass sticky headers, circular cover art, and smooth gradients across playlists, Daily Mixes, and albums. |
| **Extension & Icon Safe** | Never breaks Spotify contrast variables or strips right-sidebar gradients, and plays nicely alongside extensions like Lyssna. |

---

## ⚡ Why It's Lag-Free

Most glassmorphism Spotify themes apply live `backdrop-filter: blur(...)` across huge scrolling sidebars, tracklists, and sticky headers — forcing Chromium to re-blur pixels every single scroll frame and causing noticeable lag. **One UI-tify avoids that completely:**

- **Single Static GPU Backdrop (`#oneui-full-glass-bg`):** Blurs the album artwork once on a fixed `translateZ(0)` layer behind the UI instead of re-blurring on scroll containers.
- **Zero Live Blur on Scroll & Sticky Headers:** The left sidebar, main feed, right Now Playing view, and sticky tracklist headers use lightweight translucent fills (`backdrop-filter: none`) so 1,000+ track playlists scroll smoothly.
- **Event-Driven Script (`~12 KB`):** `theme.js` updates via Spicetify playback & queue events and caches the last cover URL in `localStorage` for instant startup with no heavy background loops or canvas processing.

---

## 📦 Installation

### Method 1 — One-Line PowerShell Install (Windows, No Spicetify Required)
Automatically installs Spicetify (if not already installed), downloads **One UI-tify**, and applies it to Spotify:

```powershell
irm "https://raw.githubusercontent.com/Kiyosenso/oneui-translucent-glass-v2/main/install.ps1" | iex
```

### Method 2 — Spicetify Marketplace
1. Open **Spotify** → **Marketplace** → **Themes**.
2. Set the sort dropdown to **Newest** (or **Last Updated**) or search **`One UI Translucent Glass`**.
3. Click **Install**.

### Method 3 — Manual Install (Windows PowerShell)

```powershell
$themeDir = Join-Path $env:APPDATA "spicetify\Themes\OneUI-Glass"
New-Item -ItemType Directory -Force -Path $themeDir | Out-Null
$base = "https://raw.githubusercontent.com/Kiyosenso/oneui-translucent-glass-v2/main"
Invoke-WebRequest "$base/user.css" -OutFile (Join-Path $themeDir "user.css")
Invoke-WebRequest "$base/color.ini" -OutFile (Join-Path $themeDir "color.ini")
Invoke-WebRequest "$base/theme.js" -OutFile (Join-Path $themeDir "theme.js")
spicetify config current_theme OneUI-Glass color_scheme OneUI-Glass inject_css 1 replace_colors 1 inject_theme_js 1
spicetify apply
```

---

## 🎨 Customization

Edit `user.css` to tweak panel translucency or backdrop intensity, then run `spicetify apply`:

```css
:root {
  --oneui-panel-tint: rgba(18, 18, 24, 0.22); /* lower alpha = more see-through */
}
```

---

## 🔄 After a Spotify or Spicetify Update

When Spotify auto-updates on Windows, it replaces its UI bundle (`Apps\xpui\`), which temporarily unpatches Spicetify. The theme itself uses resilient semantic + `data-testid` selectors and a DOM cover-art fallback so it keeps working across UI updates—just run:

```powershell
spicetify backup apply
```

Or run the one-click restore script from this repo:

```powershell
irm "https://raw.githubusercontent.com/Kiyosenso/oneui-translucent-glass-v2/main/restore.ps1" | iex
```

---

## 📄 License

Released under the [MIT License](./LICENSE).
