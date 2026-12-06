# ⚡ Paolo Custom RSI Cloud & RVOL for MetaTrader 5 (MT5)

![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue.svg)
![Language](https://img.shields.io/badge/Language-MQL5-orange.svg)
![Version](https://img.shields.io/badge/Version-1.00-green.svg)
![License](https://img.shields.io/badge/License-MIT-purple.svg)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

An institutional-grade, multi-buffer Relative Strength Index (RSI) featuring **Full-Cycle Momentum Breakout Signals**, **Dynamic Cloud Fills**, **Relative Volume (RVOL) Telemetry**, **Adaptive Zero-Overlap HUD**, and **Non-Repainting Bar-Close Alerts**.

### 🌟 Key Features

* **🚀 Full-Cycle Momentum Breakout Signals (Pullback Filtered)**:
  * 🟢 **Buy Signal (▲ Lime Arrow anchored in Top Zone (level 92))**: Triggered **the exact moment Overbought (>= 70) is confirmed**, but ONLY if the market previously came from a full cycle in **Oversold (<= 30)**. Pullbacks from overbought to 50 returning to 70 are strictly ignored!
  * 🔴 **Sell Signal (▼ Red Arrow anchored in Top Zone (level 92))**: Triggered **the exact moment Oversold (<= 30) is confirmed**, but ONLY if the market previously completed a full cycle from **Overbought (>= 70)**.
* **🌍 Native Bilingual Engine (EN / FR)**: Dynamic auto-detection of MetaTrader terminal language (`TerminalInfoString`). Automatically switches HUD telemetry, directional tags (`▲ Strong / ▲ Surge`), and signal alerts between English and French.
* **☁️ Dynamic RSI Clouds (Drawing Fill)**:
  * 🟢 **Bullish Cloud**: Expands from 50 up to RSI level.
  * 🔴 **Bearish Cloud**: Compresses from 50 down to RSI level.
  * ⚪ **Neutral Corridor (45–55)**: Gray baseline area designed to filter out ranging market chop and false breakouts.
  * ⚡ **Extreme Zones**: Dedicated highlight fills for Overbought (> 70) and Oversold (< 30).
* **🎨 Multi-Color Dynamic Curve**: Smooth 5-color gradient transitioning according to momentum states (Overbought, Bullish, Neutral, Bearish, Oversold).
* **📊 Integrated RVOL Engine (Volume + Momentum)**:
  * Real-time calculation of Relative Volume against customizable rolling benchmarks.
  * Status tagging in HUD: `▲ Strong`, `▲ Surge`, `▼ Failure`, `▼ Contrac`.
* **🔔 Non-Repainting Bar-Close Alerts**:
  * Evaluated strictly on bar completion (`rates_total - 2`) to eliminate false signals and repaint bugs.

---

### 📥 Installation (MT5)

1. Open your **MetaTrader 5** terminal.
2. Go to **File** > **Open Data Folder**.
3. Navigate to `MQL5/Indicators/`.
4. Copy `Paolo_Custom_RSI_Cloud.mq5` into this folder.
5. In MT5, open the **Navigator** window (`Ctrl+N`), right-click on **Indicators** and click **Refresh**.
6. Attach **Paolo Custom RSI Cloud** to any chart.

---

### ⚙️ Main Parameters

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `InpLanguage` | `LANG_AUTO` | Auto-detect, English, or Français |
| `InpRSIPeriod` | `21` | Momentum lookback period |
| `InpShowSignals` | `true` | Show Full-Cycle Breakout signal arrows |
| `InpColorSignalBuy` | `clrLime` | Buy arrow color (Overbought line) |
| `InpColorSignalSell` | `clrRed` | Sell arrow color (Oversold line) |
| `InpAlertOnSignal` | `true` | Specific alert on confirmed cycle signal |
| `InpShowRVOLText` | `true` | Display RVOL telemetry inside the HUD |
| `InpShowClouds` | `true` | Enable dynamic cloud shading |
| `InpShowHUD` | `true` | Enable on-chart telemetry badge |

---

## 🇫🇷 Français

Un indicateur RSI de niveau institutionnel pour MetaTrader 5 combinant **Signaux de Breakout par Cycle Complet**, **Nuages Dynamiques**, **Volume Relatif (RVOL)**, **Télémétrie HUD Adaptative** et **Alertes Sans Repeinte**.

### 🌟 Fonctionnalités Principales

* **🚀 Signaux de Breakout par Cycle Complet (Filtre Anti-Pullback)** :
  * 🟢 **Signal d'Achat (▲ Flèche Verte ancrée en zone haute (niveau 92))** : Se déclenche **au moment exact où le Surachat (>= 70) est confirmé**, à la condition expresse que le marché provienne d'un **cycle complet en Survente (<= 30)**. Si le RSI quitte le surachat pour revenir à 50 puis repart à 70, c'est un simple pullback : aucun signal n'est envoyé !
  * 🔴 **Signal de Vente (▼ Flèche Rouge ancrée en zone haute (niveau 92))** : Se déclenche **au moment exact où la Survente (<= 30) est confirmée**, à la condition expresse que le marché provienne d'un **cycle complet en Surachat (>= 70)**.
* **🌍 Moteur Bilingue Natif (FR / EN)** : Détection automatique de la langue de votre terminal MT5 (`TerminalInfoString`). Bascule automatiquement le badge HUD, les étiquettes (`▲ Fort / ▲ Réveil`) et les alertes en français ou en anglais.
* **☁️ Nuages RSI Dynamiques (Drawing Fill)** :
  * 🟢 **Nuage Haussier** : Expansion visuelle de 50 vers le niveau du RSI.
  * 🔴 **Nuage Baissier** : Compression visuelle de 50 vers le bas du RSI.
  * ⚪ **Corridor Neutre (45–55)** : Zone grise de fond conçue pour filtrer les faux départs en marché sans tendance (*range*).
  * ⚡ **Zones Extrêmes** : Surlignage contrasté du Surachat (> 70) et de la Survente (< 30).
* **🎨 Courbe Multi-Couleurs Dynamique** : Gradient de 5 couleurs qui change en direct selon l'état de momentum du marché.
* **📊 Moteur RVOL Intégré (Volume + Momentum)** :
  * Calcul en direct du Volume Relatif par rapport à une moyenne mobile paramétrable.
  * Diagnostic textuel en direct : `▲ Fort`, `▲ Réveil`, `▼ Échec`, `▼ Contrac`.
* **🔔 Alertes à la Clôture de Bougie (Anti-Repeinte)** :
  * Calculé strictement sur la bougie fermée (`rates_total - 2`) pour garantir zéro faux signal.

---

### 📥 Guide d'Installation (MT5)

1. Ouvrez votre terminal **MetaTrader 5**.
2. Allez dans **Fichier** > **Ouvrir le dossier des données**.
3. Rendez-vous dans le répertoire `MQL5/Indicators/`.
4. Copiez le fichier `Paolo_Custom_RSI_Cloud.mq5` dans ce dossier.
5. Dans MT5, ouvrez le volet **Navigateur** (`Ctrl+N`), faites un clic droit sur **Indicateurs** et cliquez sur **Actualiser**.
6. Glissez **Paolo Custom RSI Cloud** sur n'importe quel graphique.

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **Project Type**: Personal Quantitative Trading Research & Development
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-custom-rsi-cloud-mt5](https://github.com/vogbasso/paolo-custom-rsi-cloud-mt5)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO. All rights reserved.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) - free for private and commercial quantitative trading.
