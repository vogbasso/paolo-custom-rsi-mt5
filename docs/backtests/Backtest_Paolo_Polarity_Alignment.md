# Backtest — Paolo Polarity + Alignment

> Résultats historiques simulés, à titre d'information. Voir la [méthode et les limites](README.md). / Simulated historical results — see [methodology & limitations](README.md).

## English summary

The combined indicator displays three independent virtual trades: **POL1** (3-MA polarity, entry 1), **POL2** (second polarity entry after a strict alignment, a deep pullback and a strict realignment, midpoint stop) and **ALI** (Alignment system). POL1 + POL2 is the most robust pair on gold M1 (best gain-to-drawdown ratio); the three systems together are best on Bitcoin M15 (no losing year in 15 years). Up to three positions can be open together: size each one so that the total risk stays within your limit (e.g. 16.7 $ each for a 50 $ cap).

## Règles testées (identiques à l'indicateur)

- **POL1** : polarité 3 moyennes (MM20 vs MM320 / MM1280 / MM5120), pullback MM5 / MM20 puis cassure ; stop à l'extrême de la polarité précédente ; sortie au changement de polarité.
- **POL2 (D2)** : pendant la polarité, après un alignement strict MM80 > MM320 > MM1280 > MM5120, puis un **pullback profond** (MM80 et MM320 sous MM1280), puis le **retour** de l'alignement strict : pullback 5 / 20 puis cassure ; **stop au milieu MM1280 / MM5120** ; sortie au changement de polarité.
- **ALI** : système Alignement (voir [Backtest MA Alignment](Backtest_Paolo_MA_Alignment.md)).
- **Filtre MM81920** en M1 pour la polarité (et pour ALI si indiqué) ; pas de filtre en M15.
- Positions indépendantes, une à la fois par système.

## Stop de la deuxième position de polarité

| Stop de POL2 | Or M1 2009-2026 (POL1 + POL2) | Bitcoin M15 | Bitcoin M1 |
|---|---|---|---|
| Extrême de la polarité précédente | +10 958 $ (baisse 1 411 $) · 7 années perdantes | +11 617 $ (381 $) | +4 397 $ (768 $) |
| MM5120 | +14 238 $ (1 497 $) · 5 | +16 729 $ (443 $) | +6 018 $ (906 $) |
| Plus bas du pullback profond | +14 725 $ (1 810 $) · 6 | +18 698 $ (423 $) | +7 479 $ (858 $) |
| **Milieu MM1280 / MM5120 (retenu)** | **+17 682 $ (1 786 $) · 4** | **+20 401 $ (479 $)** | **+7 790 $ (890 $)** |

## POL1 + POL2 (stop milieu), 50 $ par position

| Marché | Période | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Or M1 | 2009 → 2026 | 2 241 | 25 % | +17 682 $ | 1 786 $ | 4 / 18 | 23 | 39,4 R |
| Bitcoin M15 | 2012 → 2026 | 209 | 32 % | +20 401 $ | 479 $ | 1 / 15 | 11 | 96,3 R |
| Bitcoin M1 | 2024 → 2026 | 541 | 26 % | +7 790 $ | 890 $ | 0 / 3 | 22 | 35,3 R |
| Or M15 (100 $) | 2022 → 2026 | 45 | 27 % | +3 196 $ | 727 $ | 2 / 5 | 11 | 23,3 R |

POL1 et POL2 peuvent être ouvertes en même temps : à 50 $ chacune, le risque engagé peut atteindre 100 $. À **25 $ par position** (50 $ maximum engagés) : or M1 +8 841 $ (baisse 893 $), Bitcoin M15 +10 201 $ (240 $), Bitcoin M1 +3 895 $ (445 $).

## Les trois systèmes ensemble (16,7 $ par position, 50 $ maximum engagés)

| Marché | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max |
|---|---|---|---|---|---|---|
| Or M1 (ALI filtré 81920) | 4 083 | 29 % | +10 331 $ | **994 $** | 4 / 18 | 29 |
| Bitcoin M15 | 430 | 33 % | **+17 063 $** | **244 $** | **0 / 15** | 13 |
| Bitcoin M1 (ALI filtré 81920) | 1 003 | 29 % | +4 383 $ | 413 $ | 0 / 3 | 23 |

## Positions simultanées

| Marché | 1 position | 2 positions | 3 positions (part du temps en position) |
|---|---|---|---|
| Or M1 | 49 % | 34 % | 17 % |
| Bitcoin M15 | 36 % | 40 % | 24 % |

Les trois systèmes ne sont **jamais** en sens opposé : leurs risques s'additionnent. POL2 et ALI se déclenchent souvent ensemble au réalignement strict après un pullback profond ; filtrer ALI dans ce cas a été testé et réduit le gain plus que la baisse. La gestion se fait donc par la **taille des positions**, pas par un filtre.

## Réglages issus des tests

| Marché | Systèmes affichés | Filtre MM81920 | Risque par position (compte 10 000 $, 50 $ max engagés) |
|---|---|---|---|
| Or M1 | POL1 + POL2 + ALI | AUTO (polarité et ALI) | ≈ 16,7 $ |
| Or M1 (variante prudente) | POL1 + POL2 | AUTO | 25 $ |
| Bitcoin M15 | POL1 + POL2 + ALI | AUTO (inactif en M15) | ≈ 16,7 $ |
