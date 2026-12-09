# Backtests — Paolo MT5 Indicators

> **Avertissement / Disclaimer** — Résultats de simulations historiques, fournis à titre d'information. Les performances passées ne préjugent pas des performances futures. Ce n'est pas un conseil en investissement. / Historical simulation results for information only. Past performance does not guarantee future results. Not investment advice.

## English summary

These documents report historical backtests of the trading systems displayed by the indicators of this repository. Each system was simulated bar by bar in Python with the **same rules as the MQL5 code** (simple moving averages on close, 5/20 pullback-breakout entries, fixed stop at entry, rule-based exits). Results are expressed in US dollars for a fixed risk per trade. Read the methodology and limitations below before drawing conclusions.

## 1. Indicateurs testés / Tested indicators

| Indicateur | Système testé | Document |
|---|---|---|
| Paolo Polarity Double | Polarité 2 moyennes (MM20 vs nuage 1280 / 5120) | [Backtest_Paolo_Polarity_Double.md](Backtest_Paolo_Polarity_Double.md) |
| Paolo Polarity Triple | Polarité 3 moyennes (MM20 vs nuage 320 / 1280 / 5120), entrée 1 + entrée 2 | [Backtest_Paolo_Polarity_Triple.md](Backtest_Paolo_Polarity_Triple.md) |
| Paolo MA Alignment | Système Alignement (alignement strict 80 / 320 / 1280 / 5120, ruban avec maintien) | [Backtest_Paolo_MA_Alignment.md](Backtest_Paolo_MA_Alignment.md) |
| Paolo Polarity + Alignment | POL1 + POL2 (D2) + ALI, seuls et combinés | [Backtest_Paolo_Polarity_Alignment.md](Backtest_Paolo_Polarity_Alignment.md) |

**Non backtestés à ce jour / Not backtested yet** : Paolo Custom RSI, Paolo BBW Compression, Paolo RVOL Curve (outils d'analyse, pas de système de trades complet), Paolo Cloud Traversal (règles exactes de cette version non encore simulées).

## 2. Données / Data

| Marché | Unité de temps | Période | Source |
|---|---|---|---|
| Or (XAUUSD) | M1 | 2009 → déc. 2026 (≈ 6 millions de bougies) | Export MetaTrader 5 d'un courtier (historique 2004-2026, utilisé à partir de 2009, premières années incomplètes) |
| Or (XAUUSD) | M15 | juil. 2022 → déc. 2026 | Export MetaTrader 5 du même courtier |
| Bitcoin (BTCUSD) | M15 | 2012 → 2026 | Bitstamp |
| Bitcoin (BTCUSD) | M1 | 2024 → 2026 | Bitstamp |

Les données brutes ne sont **pas** publiées dans ce dépôt (conditions d'utilisation des fournisseurs). / Raw data is not redistributed.

## 3. Méthode / Methodology

- **Moyennes** : moyennes mobiles simples (SMA) sur la clôture, mêmes périodes que les indicateurs (5, 20, 80, 320, 1280, 5120, 81920).
- **Entrées** : ordre stop à la cassure du niveau figé après le pullback MM5 / MM20, exécuté au prix `max(ouverture, niveau)` à l'achat (`min` à la vente).
- **Stops** : fixés à l'entrée, testés à partir de la bougie suivante, exécutés au prix `min(ouverture, stop)` à l'achat (gap défavorable pris en compte).
- **Sorties sur signal** : à la clôture de la bougie du signal.
- **Taille de position** : risque fixe par trade (50 $ sauf mention contraire ; 100 $ sur l'or M15), lot arrondi **vers le bas** au pas de 0,01, lot minimum 0,01 ; un signal dont le lot calculé est inférieur à 0,01 est **sauté**.
- **Distance de stop minimale** : 0,15 % du prix (signal sauté en dessous).
- **Frais** : or 0,35 $ par once (contrat de 100 onces) ; Bitcoin M1 20 $ par BTC ; Bitcoin M15 0,03 % de la valeur.
- **Une position à la fois par entrée** (E1, D2, ALI indépendantes), sauf mention contraire.
- **Indicateurs de résultat** : nombre de trades, % de trades gagnants, gain total, baisse maximale (drawdown sur la courbe des trades clôturés), années perdantes, plus longue série de pertes, meilleur trade en multiple du risque (R).

## 4. Limites / Limitations

- **Pas de glissement** (slippage) ni de requote : les ordres sont supposés exécutés au prix prévu. Pas de swaps / frais de financement.
- **Biais de sélection** : de nombreuses variantes ont été testées avant de retenir celles-ci. Les meilleurs résultats sont probablement un peu optimistes pour le futur.
- **Concentration** : une grande partie du gain vient de quelques très gros trades (jusqu'à 30-200 R) et de certaines périodes (par exemple 2025-2026 sur l'or). Rater ces trades change fortement le résultat.
- **Baisse calculée sur trades clôturés** : la baisse latente pendant un trade peut être plus forte.
- **Lot minimum** : sur l'or (≈ 4 000 $) avec un compte de 10 000 $ et 50 $ de risque, beaucoup de signaux à stop lointain sont impossibles ; les résultats dépendent donc de la taille du compte et du risque choisi.
- **Marchés testés** : or et Bitcoin principalement. Sur le forex et la plupart des indices, les systèmes de tendance testés au cours de ce travail étaient le plus souvent perdants.
