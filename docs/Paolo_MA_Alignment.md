# ⚡ Paolo MA Alignment (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

A visual regime indicator for MetaTrader 5 that tracks strict moving average cascading across 4 distinct horizons (`80` / `320` / `1280` / `5120`).

It renders an uncluttered colored ribbon in a compact subwindow:
* 🟢 **Green (Bullish)**: Strict hierarchical alignment (`MA1 > MA2 > MA3 > MA4`).
* 🔴 **Red (Bearish)**: Strict inverse alignment (`MA1 < MA2 < MA3 < MA4`).
* 🟠 **Orange (Neutral / Transition)**: Any non-strict or consolidating structure.

### 🏹 Alignment Start Markers (Subwindow Value: 1.2)
Displays an instant visual cue on the very first bar of any strict alignment:
* 🔷 **1280 Cross (Wingdings 117 Diamond, DodgerBlue)**: Triggered when MA3 (1280) crossed MA4 (5120) on that very bar to complete the alignment (`MA3[i-1] <= MA4[i-1]` for bullish, `>=` for bearish).
* 🔘 **Continuation (Wingdings 159 Circle, Dark Gray)**: Triggered when MA3 was already on the correct side of MA4 at `i-1`. The alignment was completed by faster averages (80 / 320). Visible on both light and dark chart backgrounds.

### ⚙️ Parameters & Defaults

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Auto-detect, English, or Français |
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
| `InpShowStartMarks` | `bool` | `true` | Show alignment start markers at value 1.2 |
| `InpOnlyFirstOfTrend` | `bool` | `false` | Only mark the first alignment after each 1280/5120 cross |
| `InpColorCross` | `color` | `clrDodgerBlue` | Color for 1280 cross marker (Diamond 117) |
| `InpColorCont` | `color` | `clrDarkGray` | Color for continuation marker (Circle 159) |
| `InpAlertOnChange`| `bool` | `false` | Alert when entering Bullish or Bearish alignment |
| `InpEnablePush` | `bool` | `false` | Mobile push notifications |

### 📈 Trading Logic & Rules

1. **Hierarchy Check**: Evaluated incrementally from bar to bar. Past bars are fixed and immutable.
2. **First of Trend Filter**: When `InpOnlyFirstOfTrend = true`, only the first alignment following each MA3/MA4 cross is marked.
3. **Alerts**: Evaluated strictly on the newly closed bar (`rates_total - 2`) when `InpAlertOnChange` is enabled, specifying whether the transition was completed by a 1280 cross or continuation. Zero startup spam.

---

## 🇫🇷 Français

Un indicateur visuel de régime de marché pour MetaTrader 5 mesurant l'alignement strict de 4 moyennes mobiles multi-horizons (`80` / `320` / `1280` / `5120`).

Il affiche un ruban de couleur épuré dans une sous-fenêtre dédiée :
* 🟢 **Vert (Haussier)** : Alignement hiérarchique strict (`MA1 > MA2 > MA3 > MA4`).
* 🔴 **Rouge (Baissier)** : Alignement inverse strict (`MA1 < MA2 < MA3 < MA4`).
* 🟠 **Orange (Neutre / Transition)** : Toute situation intermédiaire ou de consolidation.

### 🏹 Marqueurs de Début d'Alignement (Valeur sous-fenêtre : 1.2)
Permet d'identifier d'un coup d'œil la nature du démarrage d'une phase stricte :
* 🔷 **Croisement 1280 (Losange Wingdings 117, DodgerBlue)** : L'alignement a été complété sur cette barre par le croisement MM1280 / MM5120 (`MA3[i-1] <= MA4[i-1]` à la hausse, `>=` à la baisse).
* 🔘 **Continuation (Cercle Wingdings 159, Gris foncé)** : La MM1280 était déjà du bon côté de la MM5120 à `i-1`. L'alignement a été complété par les moyennes plus rapides (80 / 320). Parfaitement visible sur fond clair comme sur fond sombre.

### ⚙️ Tableau des Paramètres

| Paramètre | Type | Défaut | Description |
| :--- | :--- | :--- | :--- |
| `InpLanguage` | `ENUM_APP_LANG` | `LANG_AUTO` | Détection automatique, English ou Français |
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
| `InpShowStartMarks` | `bool` | `true` | Afficher les marqueurs de début à la valeur 1.2 |
| `InpOnlyFirstOfTrend` | `bool` | `false` | Marquer uniquement le premier alignement du croisement 1280/5120 |
| `InpColorCross` | `color` | `clrDodgerBlue` | Couleur marqueur croisement 1280 (Losange 117) |
| `InpColorCont` | `color` | `clrDarkGray` | Couleur marqueur continuation (Cercle 159) |
| `InpAlertOnChange`| `bool` | `false` | Alerte au passage en alignement vert ou rouge |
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
