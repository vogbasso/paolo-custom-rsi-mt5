# Backtest — Paolo Polarity + Alignment

> Simulated historical results, for information only — see [methodology & limitations](README.md#-english). / Résultats historiques simulés, à titre d'information — voir la [méthode et les limites](README.md#-français).

---

### 🌐 Language Navigation / Langues :
👉 **[🇬🇧 English Version](#-english)** | **[🇫🇷 Version Française](#-français)**

---

## 🇬🇧 English

The combined indicator displays three independent virtual trades: **POL1**, **POL2** and **ALI**. POL1 + POL2 is the most robust pair on gold M1; the three systems together are best on Bitcoin M15.

### Rules tested (identical to the indicator)

- **POL1**: 3-MA polarity (MA20 vs MA320 / MA1280 / MA5120), MA5 / MA20 pullback then breakout; stop at the extreme of the previous polarity; exit on polarity change.
- **POL2 (D2)**: during the polarity, after a strict alignment MA80 > MA320 > MA1280 > MA5120, then a **deep pullback** (MA80 and MA320 below MA1280), then the **return** of the strict alignment: 5 / 20 pullback then breakout; **stop at the MA1280 / MA5120 midpoint**; exit on polarity change.
- **ALI**: Alignment system (see [MA Alignment backtest](Backtest_Paolo_MA_Alignment.md)).
- **MA81920 filter** on M1 for the polarity (and for ALI when stated); no filter on M15.
- Independent positions, one at a time per system.

### Stop of the second polarity position

| POL2 stop | Gold M1 2009-2026 (POL1 + POL2) | Bitcoin M15 | Bitcoin M1 |
|---|---|---|---|
| Extreme of the previous polarity | +10,958 $ (drawdown 1,411 $) · 7 losing years | +11,617 $ (381 $) | +4,397 $ (768 $) |
| MA5120 | +14,238 $ (1,497 $) · 5 | +16,729 $ (443 $) | +6,018 $ (906 $) |
| Low of the deep pullback | +14,725 $ (1,810 $) · 6 | +18,698 $ (423 $) | +7,479 $ (858 $) |
| **MA1280 / MA5120 midpoint (kept)** | **+17,682 $ (1,786 $) · 4** | **+20,401 $ (479 $)** | **+7,790 $ (890 $)** |

### POL1 + POL2 (midpoint stop), 50 $ per position

| Market | Period | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak | Best trade |
|---|---|---|---|---|---|---|---|---|
| Gold M1 | 2009 → 2026 | 2,241 | 25 % | +17,682 $ | 1,786 $ | 4 / 18 | 23 | 39.4 R |
| Bitcoin M15 | 2012 → 2026 | 209 | 32 % | +20,401 $ | 479 $ | 1 / 15 | 11 | 96.3 R |
| Bitcoin M1 | 2024 → 2026 | 541 | 26 % | +7,790 $ | 890 $ | 0 / 3 | 22 | 35.3 R |
| Gold M15 (100 $) | 2022 → 2026 | 45 | 27 % | +3,196 $ | 727 $ | 2 / 5 | 11 | 23.3 R |

POL1 and POL2 can be open at the same time: at 50 $ each, the risk at stake can reach 100 $. At **25 $ per position** (50 $ maximum at stake): gold M1 +8,841 $ (drawdown 893 $), Bitcoin M15 +10,201 $ (240 $), Bitcoin M1 +3,895 $ (445 $).

### The three systems together (16.7 $ per position, 50 $ maximum at stake)

| Market | Trades | Winners | Total profit | Max drawdown | Losing years | Max losing streak |
|---|---|---|---|---|---|---|
| Gold M1 (ALI with 81920 filter) | 4,083 | 29 % | +10,331 $ | **994 $** | 4 / 18 | 29 |
| Bitcoin M15 | 430 | 33 % | **+17,063 $** | **244 $** | **0 / 15** | 13 |
| Bitcoin M1 (ALI with 81920 filter) | 1,003 | 29 % | +4,383 $ | 413 $ | 0 / 3 | 23 |

### Simultaneous positions

| Market | 1 position | 2 positions | 3 positions (share of time in position) |
|---|---|---|---|
| Gold M1 | 49 % | 34 % | 17 % |
| Bitcoin M15 | 36 % | 40 % | 24 % |

The three systems are **never** in opposite directions: their risks add up. POL2 and ALI often trigger together at the strict realignment after a deep pullback; filtering ALI in that case was tested and reduced profit more than drawdown. Risk is therefore managed through **position size**, not through a filter.

### MA81920 filter source (M1)

The filter can compare the **close** (`FILTSRC_PRICE`), the **MA5120** (`FILTSRC_MA4`) or use the **hybrid cloud** mode (`FILTSRC_HYBRID`) to the MA81920. Hybrid: outside the MA20480 / MA81920 cloud, MA5120 vs MA81920; when the MA5120 is inside the cloud, only the direction where the close and the MA1280 are on the same side of the MA5120 **and** the MA5120 slopes that way (vs 1280 bars ago).

| Market | System | No filter | Close vs MA81920 | MA5120 vs MA81920 | Hybrid |
|---|---|---|---|---|---|
| Gold M1 2009-2026 | POL1 + POL2 | +17,682 $ · DD 1,786 $ · 4 / 18 | +16,622 $ · 1,626 $ · 4 / 18 | +16,546 $ · 1,487 $ · **3 / 18** | **+18,861 $ · 1,340 $** · 4 / 18 |
| Gold M1 2009-2026 | ALI | +14,018 $ · 3,492 $ · 4 / 18 | +13,310 $ · **1,753 $** · 4 / 18 | +12,987 $ · 1,956 $ · 3 / 18 | **+16,436 $** · 2,830 $ · **2 / 18** |
| Bitcoin M1 2024-2026 | POL1 + POL2 | +7,790 $ · 890 $ | **+8,310 $** · 829 $ | +7,187 $ · 829 $ | +4,228 $ · 867 $ |
| Bitcoin M1 2024-2026 | ALI | +6,813 $ · 1,233 $ | **+5,360 $ · 600 $** | +5,140 $ · 630 $ | +4,452 $ · 921 $ |

(DD = max drawdown; x / 18 = losing years.) Gold hybrid POL1 + POL2 by half: 2009-2017 +11,327 $ (MA5120 source: +9,903 $), 2018-2026 +7,534 $ (+6,642 $); better in 13 years out of 18. On M15 the filter stays off: on Bitcoin M15 every filter version roughly halved the profit.

### Where the MA5120 stands (Gold M1, POL1 + POL2, MA5120 filter)

| Situation of the MA5120 at entry | Trades | Profit | $ / trade | Losing years |
|---|---|---|---|---|
| A: on the right side of MA20480 **and** MA81920 | 1,293 | +14,961 $ | 11.6 $ | 4 / 18 |
| B: inside the cloud (right side of MA81920 only) | 572 | +1,585 $ | 2.8 $ | 9 / 18 |
| A only | 1,293 | +14,961 $ · DD 1,390 $ | | 4 / 18 |
| A + B at half risk | 1,865 | +15,753 $ · DD 1,437 $ | | 4 / 18 |
| A + B full risk | 1,865 | **+16,546 $** · DD 1,487 $ | | **3 / 18** |

- Case A makes about 90 % of the profit, but dropping or halving case B does not improve the system: B trades win in years when A loses.
- Inside the cloud, the exit side of the MA5120 is predicted about 7 times out of 10 when the close, the MA1280 and the MA5120 slope agree (Gold M1 72 %, Bitcoin M1 72 %, Bitcoin M15 75 %); the MA20480 vs MA81920 order predicts nothing (44-56 %). Gold POL1 + POL2 trades inside the cloud: +3,901 $ when the three agree, −1,910 $ otherwise — the basis of the hybrid mode.
- The MA5120 being trapped in the cloud does **not** announce an explosive move: the following 5,120-bar range is slightly smaller than average. The best trades come once a new alignment is established (5,120 to 20,480 bars after the MA5120 leaves the cloud), not right at the exit.

### Settings derived from the tests

| Market | Systems displayed | MA81920 filter | Risk per position (10,000 $ account, 50 $ max at stake) |
|---|---|---|---|
| Gold M1 | POL1 + POL2 + ALI | AUTO · polarity source Hybrid · ALI source MA5120 (Hybrid = more profit, larger drawdown) | ≈ 16.7 $ |
| Gold M1 (cautious variant) | POL1 + POL2 | AUTO · source Hybrid | 25 $ |
| Bitcoin M1 | POL1 + POL2 + ALI | AUTO · sources MA5120 (or close) | ≈ 16.7 $ |
| Bitcoin M15 | POL1 + POL2 + ALI | AUTO (inactive on M15) | ≈ 16.7 $ |

---

## 🇫🇷 Français

### Règles testées (identiques à l'indicateur)

- **POL1** : polarité 3 moyennes (MM20 vs MM320 / MM1280 / MM5120), pullback MM5 / MM20 puis cassure ; stop à l'extrême de la polarité précédente ; sortie au changement de polarité.
- **POL2 (D2)** : pendant la polarité, après un alignement strict MM80 > MM320 > MM1280 > MM5120, puis un **pullback profond** (MM80 et MM320 sous MM1280), puis le **retour** de l'alignement strict : pullback 5 / 20 puis cassure ; **stop au milieu MM1280 / MM5120** ; sortie au changement de polarité.
- **ALI** : système Alignement (voir [Backtest MA Alignment](Backtest_Paolo_MA_Alignment.md)).
- **Filtre MM81920** en M1 pour la polarité (et pour ALI si indiqué) ; pas de filtre en M15.
- Positions indépendantes, une à la fois par système.

### Stop de la deuxième position de polarité

| Stop de POL2 | Or M1 2009-2026 (POL1 + POL2) | Bitcoin M15 | Bitcoin M1 |
|---|---|---|---|
| Extrême de la polarité précédente | +10 958 $ (baisse 1 411 $) · 7 années perdantes | +11 617 $ (381 $) | +4 397 $ (768 $) |
| MM5120 | +14 238 $ (1 497 $) · 5 | +16 729 $ (443 $) | +6 018 $ (906 $) |
| Plus bas du pullback profond | +14 725 $ (1 810 $) · 6 | +18 698 $ (423 $) | +7 479 $ (858 $) |
| **Milieu MM1280 / MM5120 (retenu)** | **+17 682 $ (1 786 $) · 4** | **+20 401 $ (479 $)** | **+7 790 $ (890 $)** |

### POL1 + POL2 (stop milieu), 50 $ par position

| Marché | Période | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Or M1 | 2009 → 2026 | 2 241 | 25 % | +17 682 $ | 1 786 $ | 4 / 18 | 23 | 39,4 R |
| Bitcoin M15 | 2012 → 2026 | 209 | 32 % | +20 401 $ | 479 $ | 1 / 15 | 11 | 96,3 R |
| Bitcoin M1 | 2024 → 2026 | 541 | 26 % | +7 790 $ | 890 $ | 0 / 3 | 22 | 35,3 R |
| Or M15 (100 $) | 2022 → 2026 | 45 | 27 % | +3 196 $ | 727 $ | 2 / 5 | 11 | 23,3 R |

POL1 et POL2 peuvent être ouvertes en même temps : à 50 $ chacune, le risque engagé peut atteindre 100 $. À **25 $ par position** (50 $ maximum engagés) : or M1 +8 841 $ (baisse 893 $), Bitcoin M15 +10 201 $ (240 $), Bitcoin M1 +3 895 $ (445 $).

### Les trois systèmes ensemble (16,7 $ par position, 50 $ maximum engagés)

| Marché | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max |
|---|---|---|---|---|---|---|
| Or M1 (ALI filtré 81920) | 4 083 | 29 % | +10 331 $ | **994 $** | 4 / 18 | 29 |
| Bitcoin M15 | 430 | 33 % | **+17 063 $** | **244 $** | **0 / 15** | 13 |
| Bitcoin M1 (ALI filtré 81920) | 1 003 | 29 % | +4 383 $ | 413 $ | 0 / 3 | 23 |

### Positions simultanées

| Marché | 1 position | 2 positions | 3 positions (part du temps en position) |
|---|---|---|---|
| Or M1 | 49 % | 34 % | 17 % |
| Bitcoin M15 | 36 % | 40 % | 24 % |

Les trois systèmes ne sont **jamais** en sens opposé : leurs risques s'additionnent. POL2 et ALI se déclenchent souvent ensemble au réalignement strict après un pullback profond ; filtrer ALI dans ce cas a été testé et réduit le gain plus que la baisse. La gestion se fait donc par la **taille des positions**, pas par un filtre.

### Source du filtre MM81920 (M1)

Le filtre peut comparer à la MM81920 la **clôture** (`FILTSRC_PRICE`), la **MM5120** (`FILTSRC_MA4`) ou utiliser le mode **hybride cloud** (`FILTSRC_HYBRID`). Hybride : hors du cloud MM20480 / MM81920, MM5120 contre MM81920 ; quand la MM5120 est dans le cloud, seulement le sens où la clôture et la MM1280 sont du même côté de la MM5120 **et** où la MM5120 penche dans ce sens (par rapport à il y a 1280 bougies).

| Marché | Système | Sans filtre | Clôture vs MM81920 | MM5120 vs MM81920 | Hybride |
|---|---|---|---|---|---|
| Or M1 2009-2026 | POL1 + POL2 | +17 682 $ · baisse 1 786 $ · 4 / 18 | +16 622 $ · 1 626 $ · 4 / 18 | +16 546 $ · 1 487 $ · **3 / 18** | **+18 861 $ · 1 340 $** · 4 / 18 |
| Or M1 2009-2026 | ALI | +14 018 $ · 3 492 $ · 4 / 18 | +13 310 $ · **1 753 $** · 4 / 18 | +12 987 $ · 1 956 $ · 3 / 18 | **+16 436 $** · 2 830 $ · **2 / 18** |
| Bitcoin M1 2024-2026 | POL1 + POL2 | +7 790 $ · 890 $ | **+8 310 $** · 829 $ | +7 187 $ · 829 $ | +4 228 $ · 867 $ |
| Bitcoin M1 2024-2026 | ALI | +6 813 $ · 1 233 $ | **+5 360 $ · 600 $** | +5 140 $ · 630 $ | +4 452 $ · 921 $ |

(baisse = baisse max ; x / 18 = années perdantes.) Or, POL1 + POL2 hybride par moitié : 2009-2017 +11 327 $ (source MM5120 : +9 903 $), 2018-2026 +7 534 $ (+6 642 $) ; meilleur 13 années sur 18. En M15, le filtre reste coupé : sur le Bitcoin M15, toutes les versions du filtre divisaient le gain environ par deux.

### Position de la MM5120 (Or M1, POL1 + POL2, filtre MM5120)

| Situation de la MM5120 à l'entrée | Trades | Gain | $ / trade | Années perdantes |
|---|---|---|---|---|
| A : du bon côté de la MM20480 **et** de la MM81920 | 1 293 | +14 961 $ | 11,6 $ | 4 / 18 |
| B : dans le cloud (bon côté de la MM81920 seulement) | 572 | +1 585 $ | 2,8 $ | 9 / 18 |
| A seul | 1 293 | +14 961 $ · baisse 1 390 $ | | 4 / 18 |
| A + B à demi-risque | 1 865 | +15 753 $ · baisse 1 437 $ | | 4 / 18 |
| A + B pleine puissance | 1 865 | **+16 546 $** · baisse 1 487 $ | | **3 / 18** |

- Le cas A fait environ 90 % du gain, mais supprimer ou réduire le cas B n'améliore pas le système : les trades B gagnent les années où A perd.
- Dans le cloud, le côté de sortie de la MM5120 est annoncé environ 7 fois sur 10 quand la clôture, la MM1280 et la pente de la MM5120 sont d'accord (Or M1 72 %, Bitcoin M1 72 %, Bitcoin M15 75 %) ; l'ordre MM20480 / MM81920 ne prédit rien (44 à 56 %). Trades POL1 + POL2 sur l'or dans le cloud : +3 901 $ quand les trois sont d'accord, −1 910 $ sinon — c'est la base du mode hybride.
- La MM5120 coincée dans le cloud n'annonce **pas** de mouvement explosif : l'amplitude des 5 120 bougies suivantes est légèrement inférieure à la moyenne. Les meilleurs trades viennent une fois le nouvel alignement installé (5 120 à 20 480 bougies après la sortie du cloud), pas juste à la sortie.

### Réglages issus des tests

| Marché | Systèmes affichés | Filtre MM81920 | Risque par position (compte 10 000 $, 50 $ max engagés) |
|---|---|---|---|
| Or M1 | POL1 + POL2 + ALI | AUTO · source polarité Hybride · source ALI MM5120 (Hybride = plus de gain, baisse plus grande) | ≈ 16,7 $ |
| Or M1 (variante prudente) | POL1 + POL2 | AUTO · source Hybride | 25 $ |
| Bitcoin M1 | POL1 + POL2 + ALI | AUTO · sources MM5120 (ou clôture) | ≈ 16,7 $ |
| Bitcoin M15 | POL1 + POL2 + ALI | AUTO (inactif en M15) | ≈ 16,7 $ |
