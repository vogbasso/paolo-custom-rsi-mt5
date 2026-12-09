# ⚡ Paolo MT5 Quantitative Indicators Suite

![Platform](https://img.shields.io/badge/Platform-MetaTrader%205-blue.svg)
![Language](https://img.shields.io/badge/Language-MQL5-orange.svg)
![License](https://img.shields.io/badge/License-MIT-purple.svg)
![Author](https://img.shields.io/badge/Author-Vogel%20Sessien%20Paolo%20BASSO-gold.svg)

A professional suite of quantitative trading indicators for MetaTrader 5 (MT5), engineered for institutional momentum detection, multi-timeframe cloud polarity, and algorithmic execution.

---

## 📊 Indicators Hub

| Indicator | Role & Strategy | Documentation | Status |
| :--- | :--- | :---: | :---: |
| **Paolo Custom RSI** | Relative Strength Index with dynamic cloud fills, real-time trading hours RVOL telemetry, and full-cycle breakout signals. | [Read Docs](docs/Paolo_Custom_RSI.md) | [MQL5 CodeBase Pending](https://www.mql5.com/en/users/vogelpaolo) |
| **Paolo Polarity Double** | Trend following & breakout engine on 2 long-term MAs (1280 / 5120 Cloud). Tracks polarity extremes, dynamic stop losses, and execution pullbacks. | [Read Docs](docs/Paolo_Polarity_Double.md) | Quantitative Core |
| **Paolo Polarity Triple** | 3-MA Polarity suite (320 intermediate filter + 1280 / 5120 Cloud). Multi-horizon momentum with strict pullback entries. | [Read Docs](docs/Paolo_Polarity_Triple.md) | Quantitative Core |
| **Paolo MA Alignment** | Complete 4-MA execution system: strict-with-hold ribbon, realignment markers, virtual trade engine (5/20 pullback, midpoint SL, R-multiple exit). | [Read Docs](docs/Paolo_MA_Alignment.md) | Quantitative Core |
| **Paolo Polarity + Alignment** | Dual-system execution hub: 3-MA Polarity (E1 + D2) & 4-MA Alignment ribbon with synchronized virtual trade tracking. | [Read Docs](docs/Paolo_Polarity_Alignment.md) | Quantitative Core |

---

## 📥 Quick Installation (3 Steps)

1. **Copy Indicators**: Open MetaTrader 5, click **File** > **Open Data Folder** (`Fichier` > `Ouvrir le dossier des données`), and copy all `.mq5` files from `MQL5/Indicators/` into your terminal's `MQL5/Indicators/` folder.
2. **Compile**: Open MetaEditor (**F4**), open each indicator and press **F7** (`Compile`).
3. **Attach to Chart**: In MT5, open the Navigator panel (**Ctrl+N**), right-click **Indicators** > **Refresh**, then drag any indicator onto your chart.

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/vogbasso/paolo-mt5-indicators)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO — MIT License

---

## 📄 License

This repository is licensed under the [MIT License](LICENSE) - free for private and commercial algorithmic trading.
