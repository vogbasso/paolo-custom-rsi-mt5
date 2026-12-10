# ⚡ Paolo MA Alignment System (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_MA_Alignment` is a visual execution system for MetaTrader 5 that combines a **Strict-with-Hold Cascading Ribbon**, **Realignment Markers**, and an **Autonomous Virtual Trade Telemetry Engine**.

> **⚠️ Pure Display Indicator**: This indicator calculates and displays virtual trading setups, levels, and execution tracking on your chart. **It never places any real orders** (no `OrderSend` / automated trading).

### 🌟 System Architecture & Rules

1. **Strict-with-Hold Ribbon (`80` / `320` / `1280` / `5120`)**:
   * 🟢 **Green (+1)**: Enters on strict cascading alignment `MA80 > MA320 > MA1280 > MA5120`. Remains green through minor chop and pullbacks.
   * 🟠 **Orange (0)**: Triggered only on a **deep pullback** (both MA80 and MA320 crossing below MA1280) OR a **background trend cross** (MA1280 crossing below MA5120).
   * 🔴 **Red (-1)**: Exact bearish inverse (`MA80 < MA320 < MA320 < MA5120`). Exits when both MA80 and MA320 cross above MA1280, or MA1280 crosses above MA5120.
2. **Alignment & Realignment Markers**:
   * 🔷 **1280 Cross (Wingdings 117 Diamond, DodgerBlue)**: Triggered when the phase was completed by the MA1280 / MA5120 cross.
   * 🔘 **Continuation (Wingdings 159 Circle, Magenta)**: Triggered when MA1280 was already on the correct side of MA5120.
   * ⚪ **Small Realignment Circle**: Plotted on subsequent strict re-alignments within an ongoing phase, highlighting trade re-entry opportunities after a stop.
3. **Virtual Trade Lifecycle**:
   * **Arming**: Triggered on any new strict alignment when no trade is active.
   * **Cancellation**: If strict alignment disassembles before entry, setup is immediately disarmed.
   * **5/20 Pullback**: Follows extreme high/low until MA5 crosses MA20, freezing the breakout level.
   * **Entry**: Triggered when price breaks the frozen level.
   * **Stop Loss**: Fixed at `(MA1280 + MA5120) / 2` at the entry bar (must meet the `InpMinSLPercent` distance).
   * **Exit**: Stops out at -1.0R, or closes upon ribbon turning orange/flipping with +X.XR result.
4. **🖥️ Status Line (Subwindow - Upper Right)**:
   * Color automatically follows the **ribbon state**: Green (`InpColorBull`), Red (`InpColorBear`), Orange (`InpColorNeutral`).
   * Rendered on a single line strictly kept **under 63 characters** to avoid MT5 text truncation:
     * **Waiting**: `Waiting for strict alignment | Orange`
     * **Armed**: `Armed buy: waiting 5/20 pullback | Bullish` (or `Armed sell... | Bearish`)
     * **Level Frozen**: `Buy on break 4120.50 | SL 4050.00 | Bullish` (or `Sell on break... | Bearish`)
     * **In Position**: `Buy 4120.50 | SL 4050.00 | +1.3R | Bullish` (or `Sell... | Bearish`)

### ⚙️ Parameters & Defaults

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Auto-detect, English, or Français |
| `InpMA1` | `int` | `80` | Moving Average 1 period (80) |
| `InpMA2` | `int` | `320` | Moving Average 2 period (320) |
| `InpMA3` | `int` | `1280` | Moving Average 3 period (1280) |
| `InpMA4` | `int` | `5120` | Moving Average 4 period (5120) |
| `InpFast` | `int` | `5` | Fast pullback MA period (5) |
| `InpSignal` | `int` | `20` | Signal pullback MA period (20) |
| `InpMAMethod` | `ENUM_MA_METHOD` | `MODE_SMA` | Moving Average calculation method |
| `InpPrice` | `ENUM_APPLIED_PRICE` | `PRICE_CLOSE` | Applied price for MAs |
| `InpColorBull` | `color` | `clrLimeGreen` | Bullish alignment ribbon color |
| `InpColorBear` | `color` | `clrCrimson` | Bearish alignment ribbon color |
| `InpColorNeutral`| `color` | `clrOrange` | Neutral state ribbon color |
| `InpRibbonWidth` | `int` | `4` | Ribbon bar thickness (1 to 5) |
| `InpShowStartMarks` | `bool` | `true` | Show alignment start markers |
| `InpShowOnPrice` | `bool` | `true` | Show markers on candle chart |
| `InpPriceMarkSize` | `int` | `5` | Marker size on candles |
| `InpPriceMarkOffsetATR`| `double`| `0.5` | Offset from candle in ATR(14) |
| `InpPriceLabel` | `bool` | `true` | Show text label (1280 / CONT) |
| `InpPriceLabelSize`| `int` | `9` | Label font size |
| `InpPriceVLine` | `bool` | `true` | Show dotted vertical line behind candle |
| `InpColorCross` | `color` | `clrDodgerBlue` | Color for 1280 cross marker |
| `InpColorCont` | `color` | `clrMagenta` | Color for continuation marker |
| `InpShowSignals` | `bool` | `true` | Enable virtual trade setup and visual tracking |
| `InpMinSLPercent` | `double` | `0.15` | Minimum SL distance required (% of price) |
| `InpFilterMode` | `enum` | `FILTER_AUTO` | MA 81920 filter on virtual entries: Auto (M1 only), On, Off. On Gold M1 it halves the max drawdown ($3,492 → $1,753) for a small profit loss |
| `InpFilterSource` | `enum` | `FILTSRC_MA4` | Filter based on: MA 5120 (default), close, or hybrid 20480/81920 cloud (more profit on Gold M1, larger drawdown) |
| `InpFilterMA` / `InpCloudMA` / `InpHybridSlope` | `int` | `81920` / `20480` / `1280` | Filter MA, hybrid cloud MA, MA 5120 slope lookback |
| `InpColorBuy` | `color` | `clrLime` | Buy level and entry arrow color |
| `InpColorSell` | `color` | `clrCrimson` | Sell level and entry arrow color |
| `InpColorSL` | `color` | `clrRed` | Stop loss line color |
| `InpShowStatus` | `bool` | `true` | Show status line in subwindow |
| `InpStatusFontSize`| `int` | `9` | Status line font size |
| `InpAlerts` | `bool` | `false` | Enable event-driven closed-bar alerts |
| `InpEnablePush` | `bool` | `false` | Mobile push notifications |

---

## 🇫🇷 Français

`Paolo_MA_Alignment` est un système visuel complet pour MetaTrader 5 combinant un **Ruban Strict avec Maintien**, des **Marqueurs de Réalignement** et un **Moteur de Télémétrie de Trade Virtuel**.

> **⚠️ Indicateur d'Affichage Pur** : Cet indicateur calcule et affiche les configurations, niveaux et résultats de trades virtuels sur votre graphique. **Il ne passe aucun ordre sur le marché** (aucun `OrderSend` / pas de trading automatique).

### 🌟 Règles et Logique du Système

1. **Ruban Strict avec Maintien (`80` / `320` / `1280` / `5120`)** :
   * 🟢 **Vert (+1)** : S'enclenche sur alignement strict `MM80 > MM320 > MM1280 > MM5120`. Se maintient pendant les replis ordinaires.
   * 🟠 **Orange (0)** : Déclenché uniquement lors d'un **pullback profond** (MM80 et MM320 passant toutes deux sous MM1280) OU d'un **croisement de fond** (MM1280 croisant sous MM5120).
   * 🔴 **Rouge (-1)** : Inverse baissier strict. Sortie vers l'orange si MM80 et MM320 passent au-dessus de MM1280, ou MM1280 au-dessus de MM5120.
2. **Marqueurs d'Alignement & Réalignement** :
   * 🔷 **Croisement 1280 (Losange Wingdings 117, DodgerBlue)** : L'alignement a été complété sur cette barre par le croisement MM1280 / MM5120.
   * 🔘 **Continuation (Cercle Wingdings 159, Magenta)** : La MM1280 était déjà du bon côté de la MM5120.
   * ⚪ **Petit Cercle de Réalignement** : Affiché à chaque nouvel alignement strict au cours d'une même phase, identifiant les occasions de reprendre position après un stop.
3. **Cycle de Vie du Trade Virtuel** :
   * **Armement** : À chaque nouvel alignement strict si aucun trade n'est en cours.
   * **Annulation** : Si l'alignement strict se défait avant l'entrée, le setup est immédiatement désarmé.
   * **Pullback 5/20** : Suivi du sommet/creux tant que MM5 > MM20, puis gel du niveau de cassure au premier croisement MM5 $\le$ MM20.
   * **Entrée** : Déclenchée au prix `max(open, niveau)` à la cassure du niveau figé.
   * **Stop Loss Fixe** : Positionné à `(MM1280 + MM5120) / 2` à la barre d'entrée (doit respecter la distance minimale de 0.15 %).
   * **Sortie** : Clôture à -1.0R si le stop est touché, ou à la clôture de barre au passage à l'orange avec calcul du résultat en R (+X.XR).
4. **🖥️ Ligne d'État (Sous-fenêtre - Coin supérieur droit)** :
   * La couleur suit fidèlement celle du **ruban** : Vert (`InpColorBull`), Rouge (`InpColorBear`), Orange (`InpColorNeutral`).
   * Texte sur une seule ligne strictement maintenu **sous les 63 caractères** pour éliminer toute troncature d'affichage MT5 :
     * **Attente** : `Attente alignement strict | Orange`
     * **Armé** : `Armé achat : attente pullback 5/20 | Haussier` (ou `Armé vente... | Baissier`)
     * **Niveau figé** : `Achat si cassure 4120.50 | SL 4050.00 | Haussier` (ou `Vente si cassure... | Baissier`)
     * **En position** : `Achat 4120.50 | SL 4050.00 | +1.3R | Haussier` (ou `Vente... | Baissier`)

### ⚙️ Paramètres Clés

| Paramètre | Type | Défaut | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Détection automatique, English ou Français |
| `InpMA1` | `int` | `80` | Période de la moyenne 1 (80) |
| `InpMA2` | `int` | `320` | Période de la moyenne 2 (320) |
| `InpMA3` | `int` | `1280` | Période de la moyenne 3 (1280) |
| `InpMA4` | `int` | `5120` | Période de la moyenne 4 (5120) |
| `InpFast` | `int` | `5` | Période moyenne rapide d'entrée (5) |
| `InpSignal` | `int` | `20` | Période moyenne signal d'entrée (20) |
| `InpFilterMode` | `enum` | `FILTER_AUTO` | Filtre MM81920 sur les entrées virtuelles : Auto (M1 uniquement), Actif, Désactivé. Sur l'or M1, il divise la baisse max par deux (3 492 $ → 1 753 $) pour une petite perte de gain |
| `InpFilterSource` | `enum` | `FILTSRC_MA4` | Filtre basé sur : MM5120 (défaut), clôture, ou cloud hybride 20480/81920 (plus de gain sur l'or M1, baisse plus grande) |
| `InpFilterMA` / `InpCloudMA` / `InpHybridSlope` | `int` | `81920` / `20480` / `1280` | MM du filtre, MM du cloud hybride, pente de la MM5120 |
| `InpShowStatus` | `bool` | `true` | Afficher la ligne d'état dans la sous-fenêtre |
| `InpStatusFontSize`| `int` | `9` | Taille de la police de la ligne d'état |
| `InpAlerts` | `bool` | `false` | Activer les alertes sur bougie fermée |

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/vogbasso/paolo-mt5-indicators)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO — MIT License

---

## ⚠️ Disclaimer / Avertissement Légal
Cet indicateur est un outil visuel d'analyse quantitative et de backtest visuel. Il ne constitue en aucun cas un conseil en investissement.


---
📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_MA_Alignment.md)
