# ⚡ Paolo Polarity Triple (MT5)

## Overview
`Paolo_Polarity_Triple` adds an intermediate trend component (`320`) to the long-term cloud (`1280` / `5120`) alongside short-term execution MAs (`5` / `20`).

## Boundary Rules
* `top = max(MM320, max(MM1280, MM5120))`
* `bot = min(MM320, min(MM1280, MM5120))`
* Polarité acheteuse validée uniquement lorsque MM20 dépasse l'ensemble des 3 moyennes de fond.
