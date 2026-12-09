# Backtest — Paolo MA Alignment

> Résultats historiques simulés, à titre d'information. Voir la [méthode et les limites](README.md). / Simulated historical results — see [methodology & limitations](README.md).

## English summary

Momentum system on four SMAs (80 / 320 / 1280 / 5120). Armed at each new strict alignment; entry on the first 5/20 pullback breakout while the alignment holds; stop fixed at the midpoint of MA1280 / MA5120; exit when the "strict with hold" ribbon turns orange (MA80 and MA320 both below MA1280, or MA1280 crossing MA5120). Best Bitcoin M15 result among the systems of this repository (+30,788 $ with a 331 $ drawdown). On gold M1, an MA81920 trend filter halves the drawdown (filter available in the combined indicator).

## Règles testées (identiques à l'indicateur)

- **Armement** : à chaque **nouvel** alignement strict MM80 > MM320 > MM1280 > MM5120 (inverse à la vente), s'il n'y a pas de trade en cours ; annulé si l'alignement se défait avant l'entrée.
- **Entrée** : pullback MM5 / MM20 pendant l'alignement strict, ordre stop à la cassure.
- **Stop** : milieu MM1280 / MM5120 au moment de l'entrée, fixe.
- **Sortie** : ruban orange = MM80 **et** MM320 sous la MM1280, ou MM1280 sous la MM5120 (inverse à la vente).
- **Une position à la fois.** Risque 50 $ par trade (100 $ sur l'or M15).

## Résultats

| Marché | Période | Trades | Gagnants | Gain total | Baisse max | Années perdantes | Série de pertes max | Meilleur trade |
|---|---|---|---|---|---|---|---|---|
| Bitcoin M15 | 2012 → 2026 | 221 | 35 % | **+30 788 $** | **331 $** | 2 / 15 | 8 | 224,1 R |
| Bitcoin M1 | 2024 → 2026 | 806 | 31 % | +6 813 $ | 1 233 $ | 1 / 3 | 12 | 31,3 R |
| Or M1 | 2009 → 2026 | 2 940 | 32 % | +14 018 $ | 3 492 $ | 4 / 18 | 17 | 36,6 R |
| Or M15 (risque 100 $) | 2022 → 2026 | 37 | 35 % | +1 848 $ | 646 $ | 3 / 5 | 7 | 28,3 R |

### Avec filtre MM81920 en M1 (achat seulement si clôture > MM81920, vente si < ; disponible dans l'indicateur combiné)

| Marché | Trades | Gagnants | Gain total | Baisse max | Années perdantes |
|---|---|---|---|---|---|
| Bitcoin M1 | 462 | 33 % | +5 360 $ | **600 $** | 0 / 3 |
| Or M1 | 1 842 | 32 % | +13 310 $ | **1 753 $** | 4 / 18 |

## Choix de la base de moyennes (facteur 4)

| Base | Or M1 2009-2026 | Bitcoin M15 | Bitcoin M1 |
|---|---|---|---|
| 20 / 80 / 320 / 1280 | −12 154 $ (baisse 17 944 $) | +21 329 $ (721 $) | +2 498 $ (3 877 $) |
| 40 / 160 / 640 / 2560 | −971 $ (11 148 $) | +22 091 $ (726 $) | +9 260 $ (1 324 $) |
| **80 / 320 / 1280 / 5120 (défaut)** | **+14 018 $ (3 492 $)** | **+30 788 $ (331 $)** | +6 813 $ (1 233 $) |
| 160 / 640 / 2560 / 10240 (entrée 10 / 40) | +10 065 $ (1 641 $) | +14 143 $ (219 $) | +5 401 $ (878 $) |
| 320 / 1280 / 5120 / 20480 | +6 550 $ (1 272 $) | +7 854 $ (198 $) | +1 614 $ (583 $) |

Les petites bases sont trop sensibles au bruit de l'or ; les grandes bases donnent peu de trades en M1 / M15.

## Autres constats

- **Heure d'entrée (or M1, heure de Paris)** : en ne prenant que les signaux de 7 h à minuit, le gain passe à +12 083 $ (86 % du total) avec une baisse de 2 846 $ et 2 années perdantes au lieu de 4 ; les signaux de nuit (0 h - 8 h) sont les plus faibles.
- **Concentration des gains** : une petite partie des trades fait l'essentiel du gain (meilleur trade : 224 R sur Bitcoin M15, 36,6 R sur l'or M1), pour 31 à 35 % de trades gagnants. Ne pas couper un trade gagnant avant la sortie prévue.
- **Anticiper l'alignement** (entrer dès que la MM80 passe au-dessus des autres, MM320 encore sous MM1280) améliore Bitcoin M15 mais dégrade fortement l'or M1 et Bitcoin M1.
- **Contre-tendance MM81920** (achat seulement quand MM5120 < MM81920, ou vente seulement quand MM5120 > MM81920) : perdant ou nettement moins bon dans tous les cas testés.
