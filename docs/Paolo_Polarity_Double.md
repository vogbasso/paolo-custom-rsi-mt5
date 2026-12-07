# ⚡ Paolo Polarity Double (MT5)

## Overview
`Paolo_Polarity_Double` is an institutional trend-following indicator based on a 2-Moving-Average cloud (`1280` / `5120`) and short-term execution MAs (`5` / `20`).

## Backtest Validated Rules
1. **Polarity**:
   * Bullish (+1): `MM20 > max(MM1280, MM5120)`
   * Bearish (-1): `MM20 < min(MM1280, MM5120)`
2. **Stop Loss**: Fixed at the previous polarity extreme (Lowest Low of prior bearish regime or Highest High of prior bullish regime).
3. **Entry 1**: Triggered on the first valid breakout following an MM5 pullback under MM20 while above the cloud.
4. **Entry 2**: Triggered after an in-trend cloud alignment cross (1280 crossing 5120).
