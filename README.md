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

An institutional-grade, multi-buffer Relative Strength Index (RSI) featuring **Full-Cycle Momentum Breakout Signals**, **Top-Zone Signal Banner**, **Dynamic Cloud Fills**, **Relative Volume (RVOL) Telemetry**, **Adaptive Zero-Overlap HUD**, and **Non-Repainting Bar-Close Alerts**.

### 🌟 Key Features

* **🚀 Full-Cycle Momentum Breakout Signals (Pullback Filtered)**:
  * 🟢 **Buy Signal (▲ Lime Arrow in Top Zone - Level 92)**: Triggered **the exact moment Overbought (>= 70) is confirmed**, but ONLY if the market previously came from a full cycle in **Oversold (<= 30)**. Pullbacks from overbought returning to overbought are strictly ignored!
  * 🔴 **Sell Signal (▼ Red Arrow in Top Zone - Level 92)**: Triggered **the exact moment Oversold (<= 30) is confirmed**, but ONLY if the market previously completed a full cycle from **Overbought (>= 70)**.
* **🌍 Native Bilingual Engine (EN / FR)**: Dynamic auto-detection of MetaTrader terminal language (`TerminalInfoString`). Automatically switches HUD telemetry, directional tags (`▲ Strong / ▲ Surge`), and signal alerts between English and French.
* **☁️ Dynamic RSI Clouds (Drawing Fill)**:
  * 🟢 **Bullish Cloud**: Expands from 50 up to RSI level.
  * 🔴 **Bearish Cloud**: Compresses from 50 down to RSI level.
  * ⚪ **Neutral Corridor (45–55)**: Gray baseline area designed to filter out ranging market chop and false breakouts.
  * ⚡ **Extreme Zones**: Dedicated highlight fills for Overbought (> 70) and Oversold (< 30).
* **🎨 Multi-Color Dynamic Curve**: Smooth 5-color gradient transitioning according to momentum states (Overbought, Bullish, Neutral, Bearish, Oversold).
* **📊 Integrated RVOL Engine (Volume + Momentum)**:
  * Real-time calculation of Relative Volume with **Elapsed-Bar Pro-rata option (`InpRVOLProrata`)** and true rolling multi-bar smoothing.
* **🔔 Non-Repainting Bar-Close Alerts**:
  * Evaluated strictly on closed bars (`rates_total - 2`) with independent control for audio/pop-up and mobile push notifications.

---

### ⚙️ Main Parameters

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `InpLanguage` | `LANG_AUTO` | Auto-detect, English, or Français |
| `InpRSIPeriod` | `21` | Momentum lookback period |
| `InpShowSignals` | `true` | Show Full-Cycle Breakout signal arrows |
| `InpSignalDirection` | `DIR_BOTH` | Signal direction filter (Both, Buy only, Sell only) |
| `InpArrowsClosedOnly` | `true` | Draw arrows strictly on closed bars |
| `InpSignalArrowLevel` | `92.0` | Anchored level for BOTH Buy & Sell arrows (Top Zone) |
| `InpColorSignalBuy` | `clrLime` | Buy arrow color (Top Zone, level 92) |
| `InpColorSignalSell` | `clrRed` | Sell arrow color (Top Zone, level 92) |
| `InpSignalArrowSize` | `4` | Arrow size (1 to 5, Default 4 = Bold) |
| `InpAlertOnSignal` | `true` | Specific alert on confirmed cycle signal |
| `InpRVOLProrata` | `true` | Dynamic volume prorata based on elapsed bar time |
| `InpVolMAPeriod` | `21` | Historical benchmark period for average volume |
| `InpSmoothRVOL` | `2` | Multi-bar rolling smoothing for RVOL |
| `InpShowRSIMA` | `false` | Moving average over RSI curve |
| `InpRSIMAPeriod` | `50` | Moving Average period on RSI |
| `InpRSIMAMethod` | `MODE_SMA` | Moving Average calculation method |

---

## 🇫🇷 Français

Un indicateur RSI de niveau institutionnel pour MetaTrader 5 combinant **Signaux de Breakout par Cycle Complet**, **Bandeau de Signaux en Zone Haute**, **Nuages Dynamiques**, **Volume Relatif (RVOL)**, **Télémétrie HUD Adaptative** et **Alertes Sans Repeinte**.

### 🌟 Fonctionnalités Principales

* **🚀 Signaux de Breakout par Cycle Complet (Filtre Anti-Pullback)** :
  * 🟢 **Signal d'Achat (▲ Flèche Verte en Zone Haute - Niveau 92)** : Se déclenche **au moment exact où le Surachat (>= 70) est confirmé**, à la condition expresse que le marché provienne d'un **cycle complet en Survente (<= 30)**. Les simples rebonds/pullbacks sont totalement filtrés !
  * 🔴 **Signal de Vente (▼ Flèche Rouge en Zone Haute - Niveau 92)** : Se déclenche **au moment exact où la Survente (<= 30) est confirmée**, à la condition expresse que le marché provienne d'un **cycle complet en Surachat (>= 70)**.
* **🌍 Moteur Bilingue Natif (FR / EN)** : Détection automatique de la langue de votre terminal MT5 (`TerminalInfoString`). Bascule automatiquement le badge HUD, les étiquettes (`▲ Fort / ▲ Réveil`) et les alertes en français ou en anglais.
* **☁️ Nuages RSI Dynamiques (Drawing Fill)** :
  * 🟢 **Nuage Haussier** : Expansion visuelle de 50 vers le niveau du RSI.
  * 🔴 **Nuage Baissier** : Compression visuelle de 50 vers le bas du RSI.
  * ⚪ **Corridor Neutre (45–55)** : Zone grise de fond conçue pour filtrer les faux départs en range.
  * ⚡ **Zones Extrêmes** : Surlignage contrasté du Surachat (> 70) et de la Survente (< 30).
* **📊 Moteur RVOL Intégré (Volume + Momentum)** :
  * Calcul en direct du Volume Relatif avec option de **prorata temporel (`InpRVOLProrata`)** et vrai lissage glissant sur plusieurs bougies.
* **🔔 Alertes à la Clôture de Bougie (Anti-Repeinte)** :
  * Calculé strictement sur bougie fermée (`rates_total - 2`) avec déclenchement indépendant des pop-ups et des notifications push.

---

### ⚙️ Paramètres Clés

| Paramètre | Défaut | Description |
| :--- | :--- | :--- |
| `InpLanguage` | `LANG_AUTO` | Détection automatique, English ou Français |
| `InpRSIPeriod` | `21` | Période de calcul du RSI |
| `InpShowSignals` | `true` | Afficher les flèches de signaux Achat / Vente |
| `InpSignalDirection` | `DIR_BOTH` | Filtre de direction des signaux (Les 2 sens, Achat uniquement, Vente uniquement) |
| `InpArrowsClosedOnly` | `true` | Dessiner les flèches uniquement sur bougie fermée |
| `InpSignalArrowLevel` | `92.0` | Hauteur d'affichage commune des flèches (Zone Haute) |
| `InpColorSignalBuy` | `clrLime` | Couleur flèche Achat (Zone Haute, niveau 92) |
| `InpColorSignalSell` | `clrRed` | Couleur flèche Vente (Zone Haute, niveau 92) |
| `InpSignalArrowSize` | `4` | Épaisseur des flèches (1 à 5, Défaut 4 = Très visible) |
| `InpAlertOnSignal` | `true` | Alerte spécifique sur déclenchement de signal |
| `InpRVOLProrata` | `true` | Prorata dynamique du volume selon le temps écoulé |
| `InpVolMAPeriod` | `21` | Période de référence du volume moyen |
| `InpSmoothRVOL` | `2` | Nombre de bougies pour le lissage du RVOL |
| `InpShowRSIMA` | `false` | Moyenne mobile sur le RSI |
| `InpRSIMAPeriod` | `50` | Période de la moyenne mobile sur RSI |
| `InpRSIMAMethod` | `MODE_SMA` | Méthode de la moyenne mobile (SMA, EMA, SMMA, LWMA) |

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
