# ⚡ Paolo Custom RSI Cloud & RVOL for MetaTrader 5 (MT5)

![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue.svg)
![Language](https://img.shields.io/badge/Language-MQL5-orange.svg)
![Version](https://img.shields.io/badge/Version-1.00-green.svg)
![License](https://img.shields.io/badge/License-MIT-purple.svg)

An institutional-grade, multi-buffer Relative Strength Index (RSI) featuring **Dynamic Cloud Fills**, **Relative Volume (RVOL) Integration**, **On-Chart HUD Telemetry**, and **Non-Repainting Bar-Close Alerts**.

---

## 🌟 Key Features

* **🌍 Bilingual Engine (English & Français)**: Dynamic auto-detection of MetaTrader terminal language (`TerminalInfoString`). Automatically switches HUD telemetry, tags (`▲ Fort / ▲ Strong`), and alerts between French and English.
* **Dynamic RSI Clouds (Drawing Fill)**:
  * 🟢 **Bullish Cloud**: Visual expansion from 50 to RSI value.
  * 🔴 **Bearish Cloud**: Visual compression from 50 down to RSI value.
  * ⚪ **Neutral Zone**: 45 to 55 background corridor to prevent chop/fakeouts.
  * ⚡ **Extreme Zones**: Dedicated highlight fills for Overbought (> 70) and Oversold (< 30).
* **Multi-Color Dynamic Curve**: Smooth 5-color gradient transitioning according to momentum states (OB, Bull, Neutral, Bear, OS).
* **Integrated Volume & RVOL Engine**:
  * Real-time calculation of Relative Volume based on customizable rolling lookbacks.
  * RVOL ratio curve scaled directly inside the indicator window.
  * Status tagging in HUD: `▲ Fort`, `▲ Réveil`, `▼ Échec`, `▼ Contrac`.
* **Zero-Overlap Adaptive HUD**:
  * High-visibility dashboard displaying RSI level, Tick Volume, Average Volume, and RVOL progression (%).
  * Automatically calculates text widths to eliminate overlapping strings on any screen resolution.
* **Non-Repainting Alerts**:
  * Triggers on bar completion (`rates_total - 2`) to ensure zero signal repainting.
  * Native terminal pop-ups + Smartphone Push notifications support.

---

## 📥 Installation

1. Open your **MetaTrader 5** terminal.
2. Go to **File** > **Open Data Folder**.
3. Navigate to `MQL5/Indicators/`.
4. Copy `Paolo_Custom_RSI_Cloud.mq5` into this folder.
5. In MT5, open the **Navigator** (`Ctrl+N`), right-click on **Indicators** and click **Refresh**.
6. Attach **Paolo Custom RSI Cloud** to any chart.

---

## ⚙️ Inputs & Parameters

| Group | Parameter | Default | Description |
| :--- | :--- | :--- | :--- |
| **RSI Engine** | `InpRSIPeriod` | `21` | Momentum calculation lookback |
| | `InpRSIAppliedPrice` | `PRICE_CLOSE` | Price type applied to RSI calculation |
| | `InpWidthRSILine` | `3` | RSI master line thickness |
| **Volume & RVOL** | `InpShowRVOLText` | `true` | Display RVOL diagnostics inside HUD |
| | `InpVolMAPeriod` | `21` | Historical benchmark period for RVOL |
| | `InpSmoothRVOL` | `2` | Number of bars for RVOL smoothing |
| | `InpShowRVOLCurve` | `true` | Draw RVOL curve inside the window |
| **Moving Average** | `InpShowRSIMA` | `false` | Optional MA smoothed over the RSI line |
| **Levels** | `InpLevelOverbought` | `70.0` | Overbought threshold |
| | `InpLevelNeutralHigh` | `55.0` | Upper bound of neutral consolidation |
| | `InpLevelMid` | `50.0` | Baseline level |
| | `InpLevelNeutralLow` | `45.0` | Lower bound of neutral consolidation |
| | `InpLevelOversold` | `30.0` | Oversold threshold |
| **HUD Badge** | `InpShowHUD` | `true` | Enable on-chart telemetry badge |
| | `InpHUDOnMainChart` | `false` | Display on main price chart vs indicator window |
| | `InpHUDSize` | `10` | Font size |
| | `InpHUDOnlyExtreme` | `false` | Only show HUD when in extreme OB/OS zones |
| **Alerts** | `InpEnableAlerts` | `true` | Pop-up and sound alerts on bar close |
| | `InpEnablePush` | `false` | MetaTrader mobile push notifications |

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) - free for private and commercial algorithmic trading.


---
---
---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **Project Type**: Personal Quantitative Trading Research & Development
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-custom-rsi-cloud-mt5](https://github.com/vogbasso/paolo-custom-rsi-cloud-mt5)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO. All rights reserved.
