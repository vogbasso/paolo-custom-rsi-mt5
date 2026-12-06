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

An institutional-grade, multi-buffer Relative Strength Index (RSI) featuring **Dynamic Cloud Fills**, **Relative Volume (RVOL) Integration**, **Adaptive Zero-Overlap HUD Telemetry**, and **Non-Repainting Bar-Close Alerts**.

### 🌟 Key Features

* **🌍 Native Bilingual Engine (EN / FR)**: Automatic detection of your MetaTrader 5 terminal language (`TerminalInfoString`). Seamlessly switches HUD telemetry, directional tags (`▲ Strong / ▲ Surge`), and alerts between English and French. Can also be manually forced via settings.
* **☁️ Dynamic RSI Clouds (Drawing Fill)**:
  * 🟢 **Bullish Cloud**: Expands from 50 up to RSI level.
  * 🔴 **Bearish Cloud**: Compresses from 50 down to RSI level.
  * ⚪ **Neutral Corridor (45–55)**: Gray baseline area designed to filter out ranging market chop and false breakouts.
  * ⚡ **Extreme Zones**: Dedicated highlight fills for Overbought (> 70) and Oversold (< 30).
* **🎨 Multi-Color Dynamic Curve**: Smooth 5-color gradient transitioning according to momentum states (Overbought, Bullish, Neutral, Bearish, Oversold).
* **📊 Integrated RVOL Engine (Volume + Momentum)**:
  * Real-time calculation of Relative Volume against customizable rolling benchmarks.
  * Optional RVOL oscillator curve drawn directly in the indicator subwindow.
  * Real-time status tags in HUD: `▲ Strong`, `▲ Surge`, `▼ Failure`, `▼ Contrac`.
* **🖥️ Zero-Overlap Adaptive HUD**:
  * High-visibility dashboard displaying RSI level, Tick Volume, Rolling Average Volume, and RVOL delta progression (%).
  * Dynamic pixel measurement engine preventing overlapping strings on any screen resolution.
* **🔔 Non-Repainting Bar-Close Alerts**:
  * Evaluated strictly on bar completion (`rates_total - 2`) to eliminate false signals and repaint bugs.
  * Terminal audio/pop-up alerts + MetaTrader mobile push notifications.

---

### 📥 Installation (MT5)

1. Open your **MetaTrader 5** terminal.
2. Go to **File** > **Open Data Folder**.
3. Navigate to `MQL5/Indicators/`.
4. Copy `Paolo_Custom_RSI_Cloud.mq5` into this folder.
5. In MT5, open the **Navigator** window (`Ctrl+N`), right-click on **Indicators** and click **Refresh**.
6. Drag and drop **Paolo Custom RSI Cloud** onto any chart.

---

### ⚙️ Main Parameters

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `InpLanguage` | `LANG_AUTO` | Auto-detect, English, or Français |
| `InpRSIPeriod` | `21` | Momentum lookback period |
| `InpRSIAppliedPrice` | `PRICE_CLOSE` | Price applied to calculation |
| `InpShowRVOLText` | `true` | Display RVOL telemetry inside the HUD |
| `InpVolMAPeriod` | `21` | Historical lookback period for average volume |
| `InpShowRVOLCurve` | `true` | Draw the RVOL curve inside the window |
| `InpShowClouds` | `true` | Enable dynamic cloud shading |
| `InpShowHUD` | `true` | Enable on-chart telemetry badge |
| `InpEnableAlerts` | `true` | Audio and pop-up alerts on bar close |
| `InpEnablePush` | `false` | Mobile push notifications |

---

### 📈 Trading Strategy & Edge

1. **Trend Confirmation**: An RSI holding above **55** with expanding green clouds confirms healthy buying momentum.
2. **Volume Validation**: Breakouts supported by **RVOL > 1.20x** (`▲ Strong`) carry significantly higher statistical edge.
3. **Exhaustion Exit**: An RSI crossing back below **70** with declining volume (`▼ Contrac`) signals momentum exhaustion.

---

## 🇫🇷 Français

Un indicateur RSI de niveau institutionnel pour MetaTrader 5 combinant **Nuages Dynamiques**, **Volume Relatif (RVOL)**, **Télémétrie HUD Adaptative** et **Système d'Alertes Sans Repeinte**.

### 🌟 Fonctionnalités Principales

* **🌍 Moteur Bilingue Natif (FR / EN)** : Détection automatique de la langue de votre terminal MT5 (`TerminalInfoString`). Bascule automatiquement le badge HUD, les étiquettes (`▲ Fort / ▲ Réveil`) et les alertes en français ou en anglais. Choix manuel également disponible dans les réglages.
* **☁️ Nuages RSI Dynamiques (Drawing Fill)** :
  * 🟢 **Nuage Haussier** : Expansion visuelle de 50 vers le niveau du RSI.
  * 🔴 **Nuage Baissier** : Compression visuelle de 50 vers le bas du RSI.
  * ⚪ **Corridor Neutre (45–55)** : Zone grise de fond conçue pour filtrer les faux départs en marché sans tendance (*range*).
  * ⚡ **Zones Extrêmes** : Surlignage contrasté du Surachat (> 70) et de la Survente (< 30).
* **🎨 Courbe Multi-Couleurs Dynamique** : Gradient de 5 couleurs qui change en direct selon l'état de momentum du marché.
* **📊 Moteur RVOL Intégré (Volume + Momentum)** :
  * Calcul en temps réel du Volume Relatif par rapport à une moyenne mobile paramétrable.
  * Courbe RVOL optionnelle tracée directement dans la fenêtre de l'indicateur.
  * Diagnostic textuel en direct : `▲ Fort`, `▲ Réveil`, `▼ Échec`, `▼ Contrac`.
* **🖥️ Badge HUD Haute Visibilité Sans Chevauchement** :
  * Affiche le RSI, le volume du tick en cours, le volume moyen et la progression du RVOL en pourcentage (%).
  * Mesure dynamique de la taille du texte en pixels pour empêcher tout chevauchement d'écriture, quelle que soit la résolution d'écran.
* **🔔 Alertes à la Clôture de Bougie (Anti-Repeinte)** :
  * Calculé strictement sur la bougie fermée (`rates_total - 2`) pour garantir zéro faux signal.
  * Alertes sonores et pop-up MT5 + Notifications Push sur smartphone.

---

### 📥 Guide d'Installation (MT5)

1. Ouvrez votre terminal **MetaTrader 5**.
2. Allez dans **Fichier** > **Ouvrir le dossier des données**.
3. Rendez-vous dans le répertoire `MQL5/Indicators/`.
4. Copiez le fichier `Paolo_Custom_RSI_Cloud.mq5` dans ce dossier.
5. Dans MT5, ouvrez le volet **Navigateur** (`Ctrl+N`), faites un clic droit sur **Indicateurs** et cliquez sur **Actualiser**.
6. Glissez **Paolo Custom RSI Cloud** sur n'importe quel graphique.

---

### ⚙️ Paramètres Clés

| Paramètre | Défaut | Description |
| :--- | :--- | :--- |
| `InpLanguage` | `LANG_AUTO` | Détection automatique, English ou Français |
| `InpRSIPeriod` | `21` | Période de calcul du RSI |
| `InpRSIAppliedPrice` | `PRICE_CLOSE` | Prix appliqué au calcul |
| `InpShowRVOLText` | `true` | Affichage du diagnostic RVOL dans le HUD |
| `InpVolMAPeriod` | `21` | Période de référence du volume moyen |
| `InpShowRVOLCurve` | `true` | Afficher la courbe RVOL dans la sous-fenêtre |
| `InpShowClouds` | `true` | Activer les nuages colorés d'arrière-plan |
| `InpShowHUD` | `true` | Afficher le badge télémétrique HUD |
| `InpEnableAlerts` | `true` | Alertes sonores et pop-up sur bougie fermée |
| `InpEnablePush` | `false` | Notifications Push mobile MetaTrader |

---

### 📈 Logique & Stratégie de Trading

1. **Validation de Tendance** : Un RSI qui se maintient au-dessus de **55** avec un nuage vert en expansion valide la poursuite haussière.
2. **Confirmation par le Volume (RVOL)** : Les cassures accompagnées d'un **RVOL > 1.20x** (`▲ Fort`) offrent un avantage statistique significativement supérieur.
3. **Prise de Bénéfices** : Un RSI qui réintègre le niveau **70** après un surachat extrême avec contraction du volume (`▼ Contrac`) signale l'épuisement du mouvement.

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
