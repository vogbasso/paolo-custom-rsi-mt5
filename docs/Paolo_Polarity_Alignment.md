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

---

## 👤 Author & Copyright

* **Author & Lead Developer**: **Vogel Sessien Paolo BASSO**
* **MQL5 Community Profile**: [vogelpaolo](https://www.mql5.com/en/users/vogelpaolo)
* **GitHub Profile**: [@vogbasso](https://github.com/vogbasso)
* **Official Repository**: [paolo-mt5-indicators](https://github.com/vogbasso/paolo-mt5-indicators)
* **Legal Copyright**: © 2026 Vogel Sessien Paolo BASSO — MIT License
