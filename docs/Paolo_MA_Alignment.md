# ⚡ Paolo MA Alignment (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

A visual regime indicator for MetaTrader 5 that tracks moving average cascading across 4 distinct horizons (`80` / `320` / `1280` / `5120`), offering **Strict Alignment**, **Flexible Trend**, and **Flexible Trend with Hold** calculation modes.

It renders an uncluttered colored ribbon in a compact subwindow:
* 🟢 **Green (Bullish)**: Hierarchy confirmed according to active mode.
* 🔴 **Red (Bearish)**: Inverse hierarchy confirmed according to active mode.
* 🟠 **Orange (Neutral / Transition)**: Consolidation or trend invalidation.

### 🔄 Ribbon Modes (`InpTrendMode`)

1. **Strict Alignment (`TREND_STRICT`)**: Strict cascading `MA1 > MA2 > MA3 > MA4` for green, `MA1 < MA2 < MA3 < MA4` for red.
2. **Flexible Trend (`TREND_FLEX`)**:
   * Bullish: MA80 above all others AND both MA320 & MA1280 above MA5120. Order between MA320 and MA1280 is free.
   * Bearish: MA80 below all others AND both MA320 & MA1280 below MA5120. Order between MA320 and MA1280 is free.
3. **Flexible Trend with Hold (`TREND_FLEX_HOLD`)**:
   * **Hysteresis memory**: Enters green or red on flexible conditions, then **holds the color** through ordinary corrections.
   * **Exit to Orange (Exit Signal)**: Occurs only upon a **deep pullback** (both MM80 and MM320 crossing below MM1280 for bullish, or above for bearish) OR a **background trend cross** (MM1280 crossing MM5120).
   * **Direct Reversal**: Flips directly from green to red (or red to green) if opposite trend criteria are immediately met.

### 🏹 Alignment Start Markers (Subwindow & Main Chart)
Displays an instant visual cue on the first bar of any trend regime, in the subwindow (value: 1.2) and on the candle chart:
* 🔷 **1280 Cross (Wingdings 117 Diamond, DodgerBlue)**: Completed on that bar by the MM1280 / MM5120 cross.
* 🔘 **Continuation (Wingdings 159 Circle, Magenta)**: MM1280 was already on the correct side of MM5120.

Markers can also be displayed on the candle chart (below the candle for bullish, above for bearish).

### ⚙️ Parameters & Defaults

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Auto-detect, English, or Français |
| `InpTrendMode` | `ENUM_TREND_MODE`| `TREND_STRICT` | Ribbon mode: Strict, Flexible, or Flexible with hold |
| `InpMA1` | `int` | `80` | Moving Average 1 period (80) |
| `InpMA2` | `int` | `320` | Moving Average 2 period (320) |
| `InpMA3` | `int` | `1280` | Moving Average 3 period (1280) |
| `InpMA4` | `int` | `5120` | Moving Average 4 period (5120) |
| `InpMAMethod` | `ENUM_MA_METHOD` | `MODE_SMA` | Moving Average calculation method |
| `InpPrice` | `ENUM_APPLIED_PRICE` | `PRICE_CLOSE` | Applied price for MAs |
| `InpColorBull` | `color` | `clrLimeGreen` | Bullish alignment ribbon color |
| `InpColorBear` | `color` | `clrCrimson` | Bearish alignment ribbon color |
| `InpColorNeutral`| `color` | `clrOrange` | Neutral state ribbon color |
| `InpRibbonWidth` | `int` | `4` | Ribbon bar thickness (1 to 5) |
| `InpShowStartMarks` | `bool` | `true` | Show alignment start markers |
| `InpShowOnPrice` | `bool` | `true` | Also show markers on price chart (candles) |
| `InpPriceMarkSize` | `int` | `5` | Marker size on candles (1 to 5, default 5) |
| `InpPriceMarkOffsetATR`| `double`| `0.5` | Offset from candle in ATR(14) |
| `InpPriceLabel` | `bool` | `true` | Show text label under/above marker (1280 / CONT) |
| `InpPriceLabelSize`| `int` | `9` | Label font size (Arial Black) |
| `InpPriceVLine` | `bool` | `true` | Show dotted vertical line behind candle |
| `InpOnlyFirstOfTrend` | `bool` | `false` | Only mark the first alignment after each 1280/5120 cross |
| `InpColorCross` | `color` | `clrDodgerBlue` | Color for 1280 cross marker (Diamond 117) |
| `InpColorCont` | `color` | `clrMagenta` | Color for continuation marker (Circle 159) |
| `InpAlertOnChange`| `bool` | `false` | Alert when entering Bullish, Bearish, or Orange exit |
| `InpEnablePush` | `bool` | `false` | Mobile push notifications |

---

## 🇫🇷 Français

Un indicateur visuel de régime de marché pour MetaTrader 5 mesurant l'alignement de 4 moyennes mobiles multi-horizons (`80` / `320` / `1280` / `5120`), proposant les modes **Alignement Strict**, **Tendance Souple** et **Tendance Souple avec Maintien**.

Il affiche un ruban de couleur épuré dans une sous-fenêtre dédiée :
* 🟢 **Vert (Haussier)** : Alignement hiérarchique confirmé selon le mode actif.
* 🔴 **Rouge (Baissier)** : Alignement inverse confirmé selon le mode actif.
* 🟠 **Orange (Neutre / Transition)** : Consolidation ou fin de tendance.

### 🔄 Modes de Calcul du Ruban (`InpTrendMode`)

1. **Alignement Strict (`TREND_STRICT`)** : Hiérarchie stricte `MA1 > MA2 > MA3 > MA4` pour le vert, `MA1 < MA2 < MA3 < MA4` pour le rouge.
2. **Tendance Souple (`TREND_FLEX`)** :
   * Haussier : MM80 au-dessus des 3 autres ET MM320 et MM1280 au-dessus de MM5120. Ordre entre MM320 et MM1280 libre.
   * Baissier : MM80 en dessous des 3 autres ET MM320 et MM1280 en dessous de MM5120. Ordre entre MM320 et MM1280 libre.
3. **Tendance Souple avec Maintien (`TREND_FLEX_HOLD`)** :
   * **Mémoire d'hystérésis** : Le ruban passe au vert ou au rouge selon les règles souples, puis **conserve sa couleur** pendant les replis ordinaires de marché.
   * **Sortie vers l'Orange (Signal de sortie)** : Le ruban ne repasse orange qu'en cas de **pullback profond** (MM80 et MM320 passant toutes deux sous la MM1280 en tendance haussière, ou au-dessus en baissière) OU de **croisement de fond** (MM1280 franchissant la MM5120).
   * **Bascule Directe** : Passe directement du vert au rouge (ou rouge au vert) si les conditions opposées sont immédiatement réunies.

### 🏹 Marqueurs de Début d'Alignement (Sous-fenêtre & Graphique Principal)
Identifie d'un coup d'œil le démarrage d'une phase de tendance, dans la sous-fenêtre (valeur : 1.2) et sur les bougies :
* 🔷 **Croisement 1280 (Losange Wingdings 117, DodgerBlue)** : Complété par le croisement MM1280 / MM5120.
* 🔘 **Continuation (Cercle Wingdings 159, Magenta)** : La MM1280 était déjà du bon côté de la MM5120.

Les marqueurs peuvent aussi être affichés sur le graphique des bougies (sous la bougie en haussier, au-dessus en baissier).

### ⚙️ Tableau des Paramètres

| Paramètre | Type | Défaut | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Détection automatique, English ou Français |
| `InpTrendMode` | `ENUM_TREND_MODE`| `TREND_STRICT` | Mode du ruban : Strict, Souple, ou Souple avec maintien |
| `InpMA1` | `int` | `80` | Période de la moyenne 1 (80) |
| `InpMA2` | `int` | `320` | Période de la moyenne 2 (320) |
| `InpMA3` | `int` | `1280` | Période de la moyenne 3 (1280) |
| `InpMA4` | `int` | `5120` | Période de la moyenne 4 (5120) |
| `InpMAMethod` | `ENUM_MA_METHOD` | `MODE_SMA` | Méthode de calcul (SMA, EMA, SMMA, LWMA) |
| `InpPrice` | `ENUM_APPLIED_PRICE` | `PRICE_CLOSE` | Prix appliqué aux moyennes |
| `InpColorBull` | `color` | `clrLimeGreen` | Couleur alignement haussier |
| `InpColorBear` | `color` | `clrCrimson` | Couleur alignement baissier |
| `InpColorNeutral`| `color` | `clrOrange` | Couleur état neutre |
| `InpRibbonWidth` | `int` | `4` | Épaisseur des barres du ruban (1 à 5) |
| `InpShowStartMarks` | `bool` | `true` | Afficher les marqueurs de début d'alignement |
| `InpShowOnPrice` | `bool` | `true` | Afficher aussi les marqueurs sur le graphique des bougies |
| `InpPriceMarkSize` | `int` | `5` | Taille des marqueurs sur les bougies (1 à 5, défaut 5) |
| `InpPriceMarkOffsetATR`| `double`| `0.5` | Écart par rapport à la bougie en ATR(14) |
| `InpPriceLabel` | `bool` | `true` | Afficher étiquette texte sous/au-dessus (1280 / CONT) |
| `InpPriceLabelSize`| `int` | `9` | Taille de la police de l'étiquette (Arial Black) |
| `InpPriceVLine` | `bool` | `true` | Afficher ligne verticale pointillée en arrière-plan |
| `InpOnlyFirstOfTrend` | `bool` | `false` | Marquer uniquement le premier alignement du croisement 1280/5120 |
| `InpColorCross` | `color` | `clrDodgerBlue` | Couleur marqueur croisement 1280 (Losange 117) |
| `InpColorCont` | `color` | `clrMagenta` | Couleur marqueur continuation (Cercle 159) |
| `InpAlertOnChange`| `bool` | `false` | Alerte au passage en vert, rouge ou sortie orange |
| `InpEnablePush` | `bool` | `false` | Notifications push sur smartphone |

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/vogbasso/paolo-mt5-indicators)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO — MIT License

---

## ⚠️ Disclaimer / Avertissement Légal
Cet indicateur est un outil visuel d'analyse quantitative et ne constitue en aucun cas un conseil en investissement.
