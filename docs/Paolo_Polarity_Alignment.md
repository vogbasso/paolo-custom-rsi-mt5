# ⚡ Paolo Polarity + Alignment System (MT5)

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

`Paolo_Polarity_Alignment` combines Paolo's two core quantitative trading methodologies into a **unified dual-execution display engine**:
1. **3-MA Polarity System**: Polarity entry (`POL1`) + deep-pullback realignment second position (`POL2` / `D2`).
2. **4-MA Alignment System**: Strict-with-hold trend cascading ribbon (`ALI`).

> **⚠️ Pure Display Indicator**: This indicator calculates and displays virtual trading setups, levels, and execution tracking on your chart. **It never places any real orders** (no `OrderSend` / automated trading).

### 💰 Recommended Risk Allocation
* **$25 Risk per system** on a standard **$10,000 account** ($50 total risk when both systems are active).
* Both systems frequently trade in the same direction and never take contradictory opposite positions.

### 🌟 System 1: 3-MA Polarity Rules
* **Cloud & Polarity**: Formed by MA 320, 1280, 5120 (`top` and `bot`).
  * Bullish (+1): `MA20 > top`. Bearish (-1): `MA20 < bot`.
  * Preserves polarity state inside the cloud.
* **Stop Loss**: Fixed at the previous polarity extreme (`prevExt`).
* **Entry 1 (POL1)**: First breakout after an MA5/MA20 pullback above the cloud. Max 2 entries per polarity.
* **Second Position (POL2 / D2)**:
  * Requires a prior strict alignment (`MA80 > 320 > 1280 > 5120`), followed by a deep pullback (`MA80 & MA320 < MA1280`), followed by a strict realignment.
  * Stop Loss fixed at `(MA1280 + MA5120) / 2`. Max 2 D2 entries per polarity.
* **MA 81920 Filter**: Active in M1 (`InpFilterMode = FILTER_AUTO`). Blocks polarity buys below MA 81920 and sells above.

### 🌟 System 2: Alignment System Rules
* **Cascading Ribbon**: Strict alignment `MA80 > 320 > 1280 > 5120` (Green), deep pullback / 1280 cross exit (Orange), strict bearish inverse (Red).
* **Pullback & Breakout**: MA5 / MA20 pullback breakout, stop fixed at `(MA1280 + MA5120) / 2`.
* **MA 81920 Filter (Alignment)**: Optional independent filter (`InpFilterModeALI = FILTER_AUTO`). Active in M1 by default (halves max drawdown from $3,492 to $1,753 on Gold M1 and $1,233 to $600 on BTC M1). Set to `FILTER_OFF` to allow counter-trend ALI trades against MA 81920.
  * Note: The Polarity filter and Alignment filter are completely independent.
* **Filter source** (`InpFilterSource = FILTSRC_MA4`): the MA 81920 filter compares the **MA 5120** (default) or the **close** (`FILTSRC_PRICE`) to the MA 81920. Gold M1 2009-2026, POL1 + POL2: MA 5120 source +$16,546, max drawdown $1,487, 3 losing years out of 18 (close source: +$16,622, $1,626, 4 losing years). ALI: MA 5120 source +$12,833, $1,855, 3 losing years (close source: +$13,310, $1,753, 4 losing years). The MA 5120 does not flip side on every wick around the MA 81920.

---

## 🇫🇷 Français

`Paolo_Polarity_Alignment` réunit les deux grands systèmes quantitatifs de trading de Paolo au sein d'un **moteur d'affichage combiné** :
1. **Système de Polarité 3 Moyennes** : Entrée 1 (`POL1`) + Deuxième position sur réalignement (`POL2` / `D2`).
2. **Système Alignement 4 Moyennes** : Ruban strict avec maintien (`ALI`).

> **⚠️ Indicateur d'Affichage Pur** : Cet indicateur calcule et affiche les configurations, niveaux et résultats de trades virtuels sur votre graphique. **Il ne passe aucun ordre sur le marché** (aucun `OrderSend` / pas de trading automatique).

### 💰 Dimensionnement du Risque Recommandé
* **25 $ de risque par système** pour un capital de **10 000 $** (soit 50 $ de risque total si les deux systèmes sont en position simultanément).
* Les deux systèmes convergent très souvent dans le même sens et ne prennent jamais de positions contradictoires.

### 🌟 Système 1 : Règles de la Polarité 3 Moyennes
* **Nuage de Fond** : Défini par `top = max(MM320, 1280, 5120)` et `bot = min(MM320, 1280, 5120)`.
  * Acheteuse (+1) : `MM20 > top`. Vendeuse (-1) : `MM20 < bot`.
  * Mémorise l'état entre les bornes.
* **Stop Loss** : Fixé sur l'extrême du cycle précédent (`prevExt`).
* **Entrée 1 (POL1)** : Première cassure après pullback MM5 / MM20 au-delà du nuage. Maximum 2 entrées par polarité.
* **Deuxième Position D2 (POL2)** :
  * Exige un alignement strict initial, suivi d'un pullback profond (`MM80 et MM320 < MM1280`), puis d'un réalignement strict.
  * Stop Loss fixé au milieu `(MM1280 + MM5120) / 2`. Maximum 2 entrées D2 par polarité.
* **Filtre MM81920** : Actif par défaut en M1 (`FILTER_AUTO`). Bloque les achats sous la MM81920 et les ventes au-dessus.

### 🌟 Système 2 : Règles de l'Alignement
* **Ruban Strict avec Maintien** : Vert à l'alignement strict `MM80 > 320 > 1280 > 5120`, orange sur pullback profond ou croisement 1280/5120, rouge symétrique.
* **Trade Virtuel** : Pullback MM5 / MM20, stop au milieu MM1280 / MM5120, sortie à la première barre orange.
* **Filtre MM81920 (Alignement)** : Filtre indépendant optionnel (`InpFilterModeALI = FILTER_AUTO`). Actif par défaut en M1 (divise le drawdown max par deux : de 3 492 $ à 1 753 $ sur Gold M1 et de 1 233 $ à 600 $ sur BTC M1). Mettre sur `FILTER_OFF` pour autoriser les trades ALI à contre-tendance de la MM81920 (ex. en mode « achat seulement » ou « vente seulement »).
  * Remarque : Les filtres de la polarité et de l'alignement sont totalement indépendants.
* **Source du filtre** (`InpFilterSource = FILTSRC_MA4`) : le filtre MM81920 compare la **MM5120** (par défaut) ou la **clôture** (`FILTSRC_PRICE`) à la MM81920. Or M1 2009-2026, POL1 + POL2 : source MM5120 +16 546 $, baisse max 1 487 $, 3 années perdantes sur 18 (source clôture : +16 622 $, 1 626 $, 4 années perdantes). ALI : source MM5120 +12 833 $, 1 855 $, 3 années perdantes (source clôture : +13 310 $, 1 753 $, 4 années perdantes). La MM5120 ne change pas de côté à chaque mèche autour de la MM81920.

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/vogbasso/paolo-mt5-indicators)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO — MIT License


---
📈 Backtest : [résultats historiques / historical results](backtests/Backtest_Paolo_Polarity_Alignment.md)
