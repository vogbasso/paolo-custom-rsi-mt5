//+------------------------------------------------------------------+
//|                                         Paolo_MA_Alignment.mq5 |
//|                   Copyright 2026, Vogel Sessien Paolo BASSO     |
//|                     https://www.mql5.com/en/users/vogelpaolo     |
//+------------------------------------------------------------------+
#property copyright "Vogel Sessien Paolo BASSO"
#property link      "https://www.mql5.com/en/users/vogelpaolo"
#property version   "1.00"
#property indicator_separate_window

#property indicator_minimum 0.0
#property indicator_maximum 1.4

#property indicator_buffers 6
#property indicator_plots   3

//--- Plot 1: 4-MA Alignment Ribbon
#property indicator_label1  "Alignment"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//--- Plot 2: 1280 Cross Start Marker
#property indicator_label2  "Start: 1280 cross"
#property indicator_type2   DRAW_ARROW
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- Plot 3: Continuation Start Marker
#property indicator_label3  "Start: continuation"
#property indicator_type3   DRAW_ARROW
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

//+------------------------------------------------------------------+
//| Language Enumeration                                             |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

//+------------------------------------------------------------------+
//| Ribbon Trend Calculation Mode                                    |
//+------------------------------------------------------------------+
enum ENUM_TREND_MODE
{
   TREND_STRICT    = 0, // Alignement strict / Strict alignment
   TREND_FLEX      = 1, // Tendance souple / Flexible trend
   TREND_FLEX_HOLD = 2  // Tendance souple avec maintien / Flexible trend with hold
};

//+------------------------------------------------------------------+
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage            = LANG_AUTO;    // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input ENUM_TREND_MODE    InpTrendMode           = TREND_STRICT; // Mode du ruban / Ribbon mode
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode de la MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Affichage & Couleurs / Display & Colors ==="
input color              InpColorBull           = clrLimeGreen; // Couleur alignement haussier / Bullish color
input color              InpColorBear           = clrCrimson;   // Couleur alignement baissier / Bearish color
input color              InpColorNeutral        = clrOrange;    // Couleur neutre / Neutral color
input int                InpRibbonWidth         = 4;            // Épaisseur du ruban (1-5) / Ribbon width (1-5)

input group "=== 3. Marqueurs de Début / Start Markers ==="
input bool               InpShowStartMarks      = true;         // Afficher les marqueurs de début / Show start markers
input bool               InpShowOnPrice         = true;         // Marqueurs sur les bougies / Show markers on price chart
input int                InpPriceMarkSize       = 5;            // Taille marqueurs sur bougies (1-5) / Price marker size (1-5)
input double             InpPriceMarkOffsetATR  = 0.5;          // Écart bougie en ATR (14) / Price marker offset in ATR (14)
input bool               InpPriceLabel          = true;         // Étiquette texte sous/au-dessus / Text label under/above
input int                InpPriceLabelSize      = 9;            // Taille police étiquette / Label font size
input bool               InpPriceVLine          = true;         // Ligne verticale sur la bougie / Vertical line on candle
input bool               InpOnlyFirstOfTrend    = false;        // Premier de la tendance uniquement / First of trend only
input color              InpColorCross          = clrDodgerBlue;// Couleur croisement 1280 / 1280 cross color
input color              InpColorCont           = clrMagenta;   // Couleur continuation / Continuation color

input group "=== 4. Alertes / Alerts ==="
input bool               InpAlertOnChange       = false;        // Alerte sur changement d'alignement / Alert on change
input bool               InpEnablePush          = false;        // Notifications push mobiles / Mobile push notifications

//+------------------------------------------------------------------+
//| Indicator Buffers                                                |
//+------------------------------------------------------------------+
double BufferRibbon[];
double BufferColors[];
double BufferCross1280[];
double BufferContinuation[];
double BufferTrendMarked[];
double BufferHoldState[];

int      h_ma1, h_ma2, h_ma3, h_ma4, h_atr;
bool     isFrench = false;
bool     firstRun = true;
datetime lastAlertTime = 0;
string   objPrefix = "";

//+------------------------------------------------------------------+
//| Centralized Trend Evaluation Logic                               |
//+------------------------------------------------------------------+
bool IsFlexBull(double a1, double a2, double a3, double a4)
{
   return (a1 > a2 && a1 > a3 && a1 > a4 && a2 > a4 && a3 > a4);
}

bool IsFlexBear(double a1, double a2, double a3, double a4)
{
   return (a1 < a2 && a1 < a3 && a1 < a4 && a2 < a4 && a3 < a4);
}

bool IsBull(double a1, double a2, double a3, double a4)
{
   if(InpTrendMode == TREND_STRICT)
      return (a1 > a2 && a2 > a3 && a3 > a4);
   else
      return IsFlexBull(a1, a2, a3, a4);
}

bool IsBear(double a1, double a2, double a3, double a4)
{
   if(InpTrendMode == TREND_STRICT)
      return (a1 < a2 && a2 < a3 && a3 < a4);
   else
      return IsFlexBear(a1, a2, a3, a4);
}

//+------------------------------------------------------------------+
//| Language Detection                                               |
//+------------------------------------------------------------------+
void InitLanguage()
{
   if(InpLanguage == LANG_FR)
      isFrench = true;
   else if(InpLanguage == LANG_EN)
      isFrench = false;
   else
   {
      string lang = TerminalInfoString(TERMINAL_LANGUAGE);
      isFrench = (StringFind(lang, "French") >= 0 || StringFind(lang, "Français") >= 0 || StringFind(lang, "french") >= 0);
   }
}

//+------------------------------------------------------------------+
//| Helper: Draw Arrow Marker on Main Price Chart (Window 0)         |
//+------------------------------------------------------------------+
bool DrawPriceMarker(datetime t, double price, int arrowCode, color c, ENUM_ARROW_ANCHOR anchor, string tooltip)
{
   string name = objPrefix + IntegerToString((long)t);
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, name, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, InpPriceMarkSize);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetString(0,  name, OBJPROP_TOOLTIP, tooltip);
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Helper: Draw Text Label near Marker                              |
//+------------------------------------------------------------------+
bool DrawPriceText(datetime t, double price, string text, color c, ENUM_ANCHOR_POINT anchor)
{
   string name = objPrefix + IntegerToString((long)t) + "_T";
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
   {
      ObjectSetString(0,  name, OBJPROP_TEXT, text);
      ObjectSetString(0,  name, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpPriceLabelSize);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Helper: Draw Background Vertical Line on Candle                  |
//+------------------------------------------------------------------+
bool DrawPriceVLine(datetime t, color c)
{
   string name = objPrefix + IntegerToString((long)t) + "_V";
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_VLINE, 0, t, 0))
   {
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();

   // Parameter verification
   if(InpMA1 <= 0 || InpMA2 <= 0 || InpMA3 <= 0 || InpMA4 <= 0)
   {
      Print(isFrench ? "Erreur : Toutes les périodes des moyennes doivent être > 0."
                     : "Error: All moving average periods must be > 0.");
      return INIT_PARAMETERS_INCORRECT;
   }

   if(!(InpMA1 < InpMA2 && InpMA2 < InpMA3 && InpMA3 < InpMA4))
   {
      Print(isFrench ? "Avertissement : Les périodes des moyennes ne sont pas strictement croissantes (MA1 < MA2 < MA3 < MA4)."
                     : "Warning: Moving average periods are not strictly ascending (MA1 < MA2 < MA3 < MA4).");
   }

   // Unique instance prefix based on mode and parameters
   string modeLetter = "S";
   if(InpTrendMode == TREND_FLEX) modeLetter = "F";
   else if(InpTrendMode == TREND_FLEX_HOLD) modeLetter = "H";

   objPrefix = StringFormat("PMA_%s_%d_%d_%d_%d_", modeLetter, InpMA1, InpMA2, InpMA3, InpMA4);

   SetIndexBuffer(0, BufferRibbon,       INDICATOR_DATA);
   SetIndexBuffer(1, BufferColors,       INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufferCross1280,    INDICATOR_DATA);
   SetIndexBuffer(3, BufferContinuation, INDICATOR_DATA);
   SetIndexBuffer(4, BufferTrendMarked,  INDICATOR_CALCULATIONS);
   SetIndexBuffer(5, BufferHoldState,    INDICATOR_CALCULATIONS);

   // Plot 1: Ribbon
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorBull);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorBear);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColorNeutral);
   PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpRibbonWidth);
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 2: 1280 Cross Marker (Wingdings 117 diamond)
   PlotIndexSetInteger(1, PLOT_DRAW_TYPE, InpShowStartMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(1, PLOT_ARROW, 117);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpColorCross);
   PlotIndexSetInteger(1, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 3: Continuation Marker (Wingdings 159 circle)
   PlotIndexSetInteger(2, PLOT_DRAW_TYPE, InpShowStartMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(2, PLOT_ARROW, 159);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpColorCont);
   PlotIndexSetInteger(2, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(2,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, maxMA);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, maxMA);
   PlotIndexSetInteger(2, PLOT_DRAW_BEGIN, maxMA);

   IndicatorSetInteger(INDICATOR_LEVELS, 0);

   // Short name including calculation mode
   string modeTag = "";
   if(InpTrendMode == TREND_STRICT)
      modeTag = "Strict";
   else if(InpTrendMode == TREND_FLEX)
      modeTag = isFrench ? "Souple" : "Flex";
   else // TREND_FLEX_HOLD
      modeTag = isFrench ? "Souple+" : "Flex+";

   string shortName = StringFormat("Paolo MA Alignment [%s] (%d/%d/%d/%d)", modeTag, InpMA1, InpMA2, InpMA3, InpMA4);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   PlotIndexSetString(0, PLOT_LABEL, isFrench ? "Ruban d'Alignement" : "Alignment Ribbon");
   PlotIndexSetString(1, PLOT_LABEL, isFrench ? "Début : croisement 1280" : "Start: 1280 cross");
   PlotIndexSetString(2, PLOT_LABEL, isFrench ? "Début : continuation" : "Start: continuation");

   h_ma1 = iMA(_Symbol, _Period, InpMA1, 0, InpMAMethod, InpPrice);
   h_ma2 = iMA(_Symbol, _Period, InpMA2, 0, InpMAMethod, InpPrice);
   h_ma3 = iMA(_Symbol, _Period, InpMA3, 0, InpMAMethod, InpPrice);
   h_ma4 = iMA(_Symbol, _Period, InpMA4, 0, InpMAMethod, InpPrice);
   h_atr = iATR(_Symbol, _Period, 14);

   if(h_ma1 == INVALID_HANDLE || h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || h_ma4 == INVALID_HANDLE || h_atr == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur création handles MA/ATR." : "Failed to create MA/ATR handles.");
      return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_ma1);
   IndicatorRelease(h_ma2);
   IndicatorRelease(h_ma3);
   IndicatorRelease(h_ma4);
   IndicatorRelease(h_atr);
   ObjectsDeleteAll(0, objPrefix);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   if(rates_total < maxMA + 5)
      return 0;

   bool objChanged = false;

   if(prev_calculated == 0)
   {
      ObjectsDeleteAll(0, objPrefix);
      objChanged = true;
   }

   if(BarsCalculated(h_ma1) < rates_total || BarsCalculated(h_ma2) < rates_total ||
      BarsCalculated(h_ma3) < rates_total || BarsCalculated(h_ma4) < rates_total ||
      BarsCalculated(h_atr) < rates_total)
      return 0;

   if(firstRun)
   {
      if(rates_total > 2)
         lastAlertTime = time[rates_total - 2];
      firstRun = false;
   }

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - start + 2);
   if(to_copy > rates_total) to_copy = rates_total;

   double ma1[], ma2[], ma3[], ma4[], atr[];
   ArraySetAsSeries(ma1, false);
   ArraySetAsSeries(ma2, false);
   ArraySetAsSeries(ma3, false);
   ArraySetAsSeries(ma4, false);
   ArraySetAsSeries(atr, false);

   if(CopyBuffer(h_ma1, 0, 0, to_copy, ma1) != to_copy) return 0;
   if(CopyBuffer(h_ma2, 0, 0, to_copy, ma2) != to_copy) return 0;
   if(CopyBuffer(h_ma3, 0, 0, to_copy, ma3) != to_copy) return 0;
   if(CopyBuffer(h_ma4, 0, 0, to_copy, ma4) != to_copy) return 0;
   if(CopyBuffer(h_atr, 0, 0, to_copy, atr) != to_copy) return 0;

   int base_idx = rates_total - to_copy;

   for(int i = start; i < rates_total; i++)
   {
      BufferCross1280[i]    = EMPTY_VALUE;
      BufferContinuation[i] = EMPTY_VALUE;

      // Clean existing candle marker on current bar
      if(InpShowOnPrice && prev_calculated > 0)
      {
         string baseName = objPrefix + IntegerToString((long)time[i]);
         if(ObjectFind(0, baseName) >= 0)        { ObjectDelete(0, baseName);        objChanged = true; }
         if(ObjectFind(0, baseName + "_T") >= 0) { ObjectDelete(0, baseName + "_T");  objChanged = true; }
         if(ObjectFind(0, baseName + "_V") >= 0) { ObjectDelete(0, baseName + "_V");  objChanged = true; }
      }

      if(i < maxMA - 1)
      {
         BufferRibbon[i]      = EMPTY_VALUE;
         BufferColors[i]      = 2;
         BufferTrendMarked[i] = 0.0;
         BufferHoldState[i]   = 0.0;
         continue;
      }

      int k = i - base_idx;

      BufferRibbon[i] = 1.0;

      // Trend Evaluation based on InpTrendMode
      bool isBull_i = false;
      bool isBear_i = false;

      if(InpTrendMode == TREND_FLEX_HOLD)
      {
         int prevHold = (i > 0) ? (int)BufferHoldState[i - 1] : 0;
         int holdSt   = prevHold;

         // Check exit conditions from green (+1) or red (-1)
         if(holdSt == 1 && ((ma1[k] < ma3[k] && ma2[k] < ma3[k]) || ma3[k] < ma4[k]))
            holdSt = 0;
         else if(holdSt == -1 && ((ma1[k] > ma3[k] && ma2[k] > ma3[k]) || ma3[k] > ma4[k]))
            holdSt = 0;

         // If state is 0 (or became 0), check for entry
         if(holdSt == 0)
         {
            if(IsFlexBull(ma1[k], ma2[k], ma3[k], ma4[k]))
               holdSt = 1;
            else if(IsFlexBear(ma1[k], ma2[k], ma3[k], ma4[k]))
               holdSt = -1;
         }

         BufferHoldState[i] = (double)holdSt;
         isBull_i = (holdSt == 1);
         isBear_i = (holdSt == -1);
      }
      else
      {
         isBull_i = IsBull(ma1[k], ma2[k], ma3[k], ma4[k]);
         isBear_i = IsBear(ma1[k], ma2[k], ma3[k], ma4[k]);
         BufferHoldState[i] = (double)(isBull_i ? 1 : (isBear_i ? -1 : 0));
      }

      if(isBull_i)      BufferColors[i] = 0; // Green
      else if(isBear_i) BufferColors[i] = 1; // Red
      else              BufferColors[i] = 2; // Orange

      // Ensure i-1 has all valid MAs
      if(i < maxMA)
      {
         BufferTrendMarked[i] = 0.0;
         continue;
      }

      int k_prev = i - 1 - base_idx;
      if(k_prev < 0) k_prev = 0;

      bool isBull_prev = false;
      bool isBear_prev = false;

      if(InpTrendMode == TREND_FLEX_HOLD)
      {
         int prevHoldBar = (i > 0) ? (int)BufferHoldState[i - 1] : 0;
         isBull_prev = (prevHoldBar == 1);
         isBear_prev = (prevHoldBar == -1);
      }
      else
      {
         isBull_prev = (ma1[k_prev] > 0.0) ? IsBull(ma1[k_prev], ma2[k_prev], ma3[k_prev], ma4[k_prev]) : false;
         isBear_prev = (ma1[k_prev] > 0.0) ? IsBear(ma1[k_prev], ma2[k_prev], ma3[k_prev], ma4[k_prev]) : false;
      }

      // Trend definition based on MA3 vs MA4 (1280 vs 5120)
      int trend_i    = (ma3[k] > ma4[k]) ? 1 : ((ma3[k] < ma4[k]) ? -1 : 0);
      int trend_prev = (ma3[k_prev] > ma4[k_prev]) ? 1 : ((ma3[k_prev] < ma4[k_prev]) ? -1 : 0);

      bool trendCross = (trend_i != trend_prev && trend_i != 0);
      bool trend_has_been_marked = false;

      if(trendCross)
         trend_has_been_marked = false;
      else
         trend_has_been_marked = (BufferTrendMarked[i - 1] > 0.5);

      // Check alignment starts
      if(InpShowStartMarks)
      {
         double curATR = atr[k];
         if(curATR <= 0.0) curATR = _Point * 10;

         // Bullish Start
         if(isBull_i && !isBull_prev)
         {
            bool allowMark = (!InpOnlyFirstOfTrend || !trend_has_been_marked);
            if(allowMark)
            {
               bool isCross = (ma3[k_prev] <= ma4[k_prev]);
               if(isCross)
                  BufferCross1280[i] = 1.2;
               else
                  BufferContinuation[i] = 1.2;

               if(InpShowOnPrice)
               {
                  double offset = InpPriceMarkOffsetATR * curATR;
                  double priceY = low[i] - offset;
                  int arrowCode = isCross ? 117 : 159;
                  color markColor = isCross ? InpColorCross : InpColorCont;
                  string tip = isCross ? (isFrench ? "Début : croisement 1280" : "Start: 1280 cross")
                                       : (isFrench ? "Début : continuation" : "Start: continuation");

                  if(DrawPriceMarker(time[i], priceY, arrowCode, markColor, ANCHOR_TOP, tip))
                     objChanged = true;

                  if(InpPriceLabel)
                  {
                     double textPrice = priceY - 0.4 * curATR;
                     string lblText = isCross ? "1280" : "CONT";
                     if(DrawPriceText(time[i], textPrice, lblText, markColor, ANCHOR_UPPER))
                        objChanged = true;
                  }

                  if(InpPriceVLine)
                  {
                     if(DrawPriceVLine(time[i], markColor))
                        objChanged = true;
                  }
               }

               trend_has_been_marked = true;
            }
         }
         // Bearish Start
         else if(isBear_i && !isBear_prev)
         {
            bool allowMark = (!InpOnlyFirstOfTrend || !trend_has_been_marked);
            if(allowMark)
            {
               bool isCross = (ma3[k_prev] >= ma4[k_prev]);
               if(isCross)
                  BufferCross1280[i] = 1.2;
               else
                  BufferContinuation[i] = 1.2;

               if(InpShowOnPrice)
               {
                  double offset = InpPriceMarkOffsetATR * curATR;
                  double priceY = high[i] + offset;
                  int arrowCode = isCross ? 117 : 159;
                  color markColor = isCross ? InpColorCross : InpColorCont;
                  string tip = isCross ? (isFrench ? "Début : croisement 1280" : "Start: 1280 cross")
                                       : (isFrench ? "Début : continuation" : "Start: continuation");

                  if(DrawPriceMarker(time[i], priceY, arrowCode, markColor, ANCHOR_BOTTOM, tip))
                     objChanged = true;

                  if(InpPriceLabel)
                  {
                     double textPrice = priceY + 0.4 * curATR;
                     string lblText = isCross ? "1280" : "CONT";
                     if(DrawPriceText(time[i], textPrice, lblText, markColor, ANCHOR_LOWER))
                        objChanged = true;
                  }

                  if(InpPriceVLine)
                  {
                     if(DrawPriceVLine(time[i], markColor))
                        objChanged = true;
                  }
               }

               trend_has_been_marked = true;
            }
         }
      }

      BufferTrendMarked[i] = trend_has_been_marked ? 1.0 : 0.0;
   }

   // Redraw chart only if an object was created or deleted
   if(InpShowOnPrice && objChanged)
   {
      ChartRedraw(0);
   }

   // Alert on alignment transition (evaluated on last closed bar only)
   if(InpAlertOnChange && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastAlertTime)
      {
         int colorNow  = (int)BufferColors[lastClosedBar];
         int colorPrev = (int)BufferColors[rates_total - 3];

         if(colorNow != colorPrev)
         {
            int k_closed      = lastClosedBar - base_idx;
            int k_closed_prev = lastClosedBar - 1 - base_idx;
            if(k_closed_prev < 0) k_closed_prev = 0;
            if(k_closed < 0)      k_closed = 0;

            string msg = "";

            // Transition to Green (0) or Red (1)
            if(colorNow == 0 || colorNow == 1)
            {
               lastAlertTime = barTime;

               if(colorNow == 0) // Bullish
               {
                  bool isCross = (ma3[k_closed_prev] <= ma4[k_closed_prev]);
                  string typeStr = isCross ? (isFrench ? "complété par le croisement 1280" : "completed by 1280 cross")
                                           : (isFrench ? "continuation" : "continuation");

                  if(InpTrendMode == TREND_STRICT)
                  {
                     msg = isFrench
                        ? StringFormat("🟢 [%s] [%s] Alignement 4MM HAUSSIER strict — %s", _Symbol, EnumToString(_Period), typeStr)
                        : StringFormat("🟢 [%s] [%s] Strict Bullish 4-MA Alignment — %s", _Symbol, EnumToString(_Period), typeStr);
                  }
                  else if(InpTrendMode == TREND_FLEX)
                  {
                     msg = isFrench
                        ? StringFormat("🟢 [%s] [%s] Tendance HAUSSIÈRE (mode souple) — %s", _Symbol, EnumToString(_Period), typeStr)
                        : StringFormat("🟢 [%s] [%s] Bullish Trend (Flexible Mode) — %s", _Symbol, EnumToString(_Period), typeStr);
                  }
                  else // TREND_FLEX_HOLD
                  {
                     msg = isFrench
                        ? StringFormat("🟢 [%s] [%s] Tendance HAUSSIÈRE (souple avec maintien) — %s", _Symbol, EnumToString(_Period), typeStr)
                        : StringFormat("🟢 [%s] [%s] Bullish Trend (Flexible with hold) — %s", _Symbol, EnumToString(_Period), typeStr);
                  }
               }
               else if(colorNow == 1) // Bearish
               {
                  bool isCross = (ma3[k_closed_prev] >= ma4[k_closed_prev]);
                  string typeStr = isCross ? (isFrench ? "complété par le croisement 1280" : "completed by 1280 cross")
                                           : (isFrench ? "continuation" : "continuation");

                  if(InpTrendMode == TREND_STRICT)
                  {
                     msg = isFrench
                        ? StringFormat("🔴 [%s] [%s] Alignement 4MM BAISSIER strict — %s", _Symbol, EnumToString(_Period), typeStr)
                        : StringFormat("🔴 [%s] [%s] Strict Bearish 4-MA Alignment — %s", _Symbol, EnumToString(_Period), typeStr);
                  }
                  else if(InpTrendMode == TREND_FLEX)
                  {
                     msg = isFrench
                        ? StringFormat("🔴 [%s] [%s] Tendance BAISSIÈRE (mode souple) — %s", _Symbol, EnumToString(_Period), typeStr)
                        : StringFormat("🔴 [%s] [%s] Bearish Trend (Flexible Mode) — %s", _Symbol, EnumToString(_Period), typeStr);
                  }
                  else // TREND_FLEX_HOLD
                  {
                     msg = isFrench
                        ? StringFormat("🔴 [%s] [%s] Tendance BAISSIÈRE (souple avec maintien) — %s", _Symbol, EnumToString(_Period), typeStr)
                        : StringFormat("🔴 [%s] [%s] Bearish Trend (Flexible with hold) — %s", _Symbol, EnumToString(_Period), typeStr);
                  }
               }
            }
            // Transition back to Orange (2) only in TREND_FLEX_HOLD (Exit Signal)
            else if(colorNow == 2 && (colorPrev == 0 || colorPrev == 1) && InpTrendMode == TREND_FLEX_HOLD)
            {
               lastAlertTime = barTime;

               if(colorPrev == 0) // End of Bullish Trend
               {
                  bool byCross = (ma3[k_closed] < ma4[k_closed]);
                  string reasonStr = byCross ? (isFrench ? "croisement 1280 / 5120" : "1280 / 5120 cross")
                                             : (isFrench ? "pullback profond" : "deep pullback");
                  msg = isFrench
                     ? StringFormat("🟠 [%s] [%s] Fin de tendance haussière : %s", _Symbol, EnumToString(_Period), reasonStr)
                     : StringFormat("🟠 [%s] [%s] End of bullish trend: %s", _Symbol, EnumToString(_Period), reasonStr);
               }
               else if(colorPrev == 1) // End of Bearish Trend
               {
                  bool byCross = (ma3[k_closed] > ma4[k_closed]);
                  string reasonStr = byCross ? (isFrench ? "croisement 1280 / 5120" : "1280 / 5120 cross")
                                             : (isFrench ? "pullback profond" : "deep pullback");
                  msg = isFrench
                     ? StringFormat("🟠 [%s] [%s] Fin de tendance baissière : %s", _Symbol, EnumToString(_Period), reasonStr)
                     : StringFormat("🟠 [%s] [%s] End of bearish trend: %s", _Symbol, EnumToString(_Period), reasonStr);
               }
            }

            if(msg != "")
            {
               Alert(msg);
               if(InpEnablePush) SendNotification(msg);
            }
         }
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
