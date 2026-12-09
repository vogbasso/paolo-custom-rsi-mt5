# Backtest — Paolo Polarity Triple

> Résultats historiques simulés, à titre d'information. Voir la [méthode et les limites](README.md). / Simulated historical results — see [methodology & limitations](README.md).

## English summary

3-MA polarity (MA20 vs the 320 / 1280 / 5120 cloud, with memory). Entry 1 = first 5/20 pullback breakout above / below the 3-MA cloud; Entry 2 = same breakout after the 1280 / 5120 cross (indicator default). Stop at the opposite extreme of the previous polarity; exit on polarity change. Zero losing years on Bitcoin M15 (15 years). On gold M1, an alternative second entry (deep pullback + strict realignment, midpoint stop — see [Polarity + Alignment](Backtest_Paolo_Polarity_Alignment.md)) gave better results.

## Règles testées

- **Polarité** : acheteuse si MM20 > max(MM320, MM1280, MM5120), vendeuse si MM20 < min des trois, sinon inchangée.
- **Entrée 1** : MM5 et MM20 au-dessus du nuage (en dessous à la vente), pullback MM5 / MM20, ordre stop à la cassure. Jusqu'à 2 entrées par polarité, une à la fois.
- **Entrée 2 (réglage de l'indicateur)** : même mécanique après le croisement MM1280 / MM5120 dans le sens de la polarité.
- **Stop** : extrême de la polarité précédente. **Sortie** : changement de polarité.
- **Filtre MM81920** en M1 ; pas de filtre en M15.
- **Risque** : 50 $ par trade (100 $ sur l'or M15). **Sans prise partielle** (voir plus bas l'effet du partiel).

## Résultats — Entrée 1 seule

| Marché | Période | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 147 | 35 % | +9 866 $ | 336 $ | **0 / 15** | 11 | 33,8 R |
| Bitcoin M1 (filtre 81920) | 2024 → 2026 | 414 | 23 % | +3 976 $ | 786 $ | 0 / 3 | 21 | 21,9 R |
| Or M1 (filtre 81920) | 2009 → 2026 | 1 763 | 24 % | +9 979 $ | 1 404 $ | 7 / 18 | 20 | 39,4 R |
| Or M15 (risque 100 $) | 2022 → 2026 | 34 | 21 % | +1 766 $ | 440 $ | 2 / 5 | 9 | 23,3 R |

## Résultats — Entrée 1 + Entrée 2 (croisement 1280 / 5120)

| Marché | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max |
|---|---|---|---|---|---|---|
| Bitcoin M15 | 200 | 38 % | +13 927 $ | 408 $ | **0 / 15** | 12 |
| Bitcoin M1 | 546 | 25 % | +5 444 $ | 781 $ | 0 / 3 | 26 |
| Or M1 | 2 330 | 25 % | +11 825 $ | 1 887 $ | 7 / 18 | 25 |
| Or M15 | 38 | 18 % | +1 663 $ | 519 $ | 2 / 5 | 11 |

## Effet de la prise partielle (TP1 50 % à 1 R)

L'indicateur propose un TP1 partiel (`InpUsePartial`). Sur l'or M1 (entrée 1 + entrée 2), il **divise le gain par deux** (+5 438 $) sans réduire la baisse (1 793 $). Sur Bitcoin M1, il réduisait la baisse dans des tests antérieurs. Il est donc conseillé de le désactiver sur l'or.

## Lecture

- Résultats proches de la [version 2 moyennes](Backtest_Paolo_Polarity_Double.md) ; la MM320 ajoutée au nuage rend la polarité un peu plus exigeante.
- L'entrée 2 apporte surtout sur Bitcoin (accélérations nettes après le croisement 1280 / 5120). Sur l'or M1, le croisement 1280 / 5120 donne davantage de faux départs : une deuxième entrée après **pullback profond et réalignement strict**, avec un stop au milieu MM1280 / MM5120, a donné nettement mieux (or M1 : +17 682 $, baisse 1 786 $, 4 années perdantes sur 18). Cette variante est intégrée dans l'indicateur combiné.
