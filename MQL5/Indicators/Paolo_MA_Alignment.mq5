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

#property indicator_buffers 5
#property indicator_plots   3

//--- Plot 1: 4-MA Strict-with-Hold Alignment Ribbon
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
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage            = LANG_AUTO;    // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period
input int                InpFast                = 5;            // Période MM Rapide Entrée / Fast Entry MA (5)
input int                InpSignal              = 20;           // Période MM Signal Entrée / Signal Entry MA (20)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode des MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Ruban & Couleurs / Ribbon & Colors ==="
input color              InpColorBull           = clrLimeGreen; // Couleur tendance haussière / Bullish color
input color              InpColorBear           = clrCrimson;   // Couleur tendance baissière / Bearish color
input color              InpColorNeutral        = clrOrange;    // Couleur neutre / Neutral color
input int                InpRibbonWidth         = 4;            // Épaisseur du ruban (1-5) / Ribbon width (1-5)

input group "=== 3. Marqueurs d'Alignement / Alignment Markers ==="
input bool               InpShowStartMarks      = true;         // Afficher marqueurs début / Show start markers
input bool               InpShowOnPrice         = true;         // Marqueurs sur bougies / Show markers on candles
input int                InpPriceMarkSize       = 5;            // Taille marqueurs bougies (1-5) / Candle marker size
input double             InpPriceMarkOffsetATR  = 0.5;          // Écart bougie en ATR(14) / Candle offset in ATR(14)
input bool               InpPriceLabel          = true;         // Étiquette texte (1280/CONT) / Text label
input int                InpPriceLabelSize      = 9;            // Taille police étiquette / Label font size
input bool               InpPriceVLine          = true;         // Ligne verticale pointillée / Dotted vertical line
input color              InpColorCross          = clrDodgerBlue;// Couleur croisement 1280 / 1280 cross color
input color              InpColorCont           = clrMagenta;   // Couleur continuation / Continuation color

input group "=== 4. Signaux & Trade Virtuel / Signals & Virtual Trade ==="
input bool               InpShowSignals         = true;         // [✔] Afficher Trade Virtuel / Show Virtual Trade
input double             InpMinSLPercent        = 0.15;         // Distance SL min (% du prix) / Min SL Distance (%)
input color              InpColorBuy            = clrLime;      // Couleur niveau & entrée achat / Buy color
input color              InpColorSell           = clrCrimson;   // Couleur niveau & entrée vente / Sell color
input color              InpColorSL             = clrRed;       // Couleur ligne Stop Loss / Stop Loss line color
input bool               InpShowPanel           = true;         // [✔] Afficher Panneau d'État / Show Status Panel
input ENUM_BASE_CORNER   InpPanelCorner         = CORNER_LEFT_UPPER; // Position du panneau / Panel Corner

input group "=== 5. Alertes / Alerts ==="
input bool               InpAlerts              = false;        // [✔] Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpEnablePush          = false;        // Notifications push mobiles / Mobile push notifications

//+------------------------------------------------------------------+
//| Indicator Buffers (5 buffers, 3 plots)                           |
//+------------------------------------------------------------------+
double BufferRibbon[];
double BufferColors[];
double BufferCross1280[];
double BufferContinuation[];
double BufferHoldState[];

int      h_ma1, h_ma2, h_ma3, h_ma4, h_fast, h_signal, h_atr;
bool     isFrench = false;
bool     firstRun = true;
datetime lastAlertTime = 0;
string   objPrefix = "";

// Virtual Trade Engine Structure
struct VirtualTradeState
{
   int      ribbonState;       // +1 Green, -1 Red, 0 Orange
   int      armState;          // 0 None, +1 Armed Buy, -1 Armed Sell
   double   extPrice;          // Extreme price tracked during MM5 > MM20
   double   freezeLevel;       // Trigger level frozen upon MM5 <= MM20
   datetime freezeTime;        // Time when level was frozen
   bool     tradeActive;       // True if virtual trade is currently open
   int      tradeDir;          // +1 Buy, -1 Sell
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;
};

VirtualTradeState g_stateHistory[];

//+------------------------------------------------------------------+
//| Language Initialization                                          |
//+------------------------------------------------------------------+
void InitLanguage()
{
   if(InpLanguage == LANG_FR) isFrench = true;
   else if(InpLanguage == LANG_EN) isFrench = false;
   else
   {
      string lang = TerminalInfoString(TERMINAL_LANGUAGE);
      isFrench = (StringFind(lang, "French") >= 0 || StringFind(lang, "Français") >= 0 || StringFind(lang, "french") >= 0);
   }
}

//+------------------------------------------------------------------+
//| 1. Function: DrawSignal (Arrow + Visible Text Label)             |
//+------------------------------------------------------------------+
bool DrawSignal(string tag, datetime t, double price, int arrowCode, color c, string text, bool below, double curATR = 0.0)
{
   if(curATR <= 0.0) curATR = _Point * 10;
   string arrowName = objPrefix + tag;
   string textName  = objPrefix + tag + "_T";

   ObjectDelete(0, arrowName);
   ObjectDelete(0, textName);

   // 1. Arrow Object
   if(ObjectCreate(0, arrowName, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, arrowName, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, arrowName, OBJPROP_COLOR, c);
      ObjectSetInteger(0, arrowName, OBJPROP_WIDTH, 3);
      ObjectSetInteger(0, arrowName, OBJPROP_ANCHOR, below ? ANCHOR_TOP : ANCHOR_BOTTOM);
      ObjectSetInteger(0, arrowName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, arrowName, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, arrowName, OBJPROP_BACK, false);
      ObjectSetString(0,  arrowName, OBJPROP_TOOLTIP, text);
   }

   // 2. Visible Text Object
   double textPrice = below ? (price - 0.6 * curATR) : (price + 0.6 * curATR);
   ENUM_ANCHOR_POINT txtAnchor = below ? ANCHOR_UPPER : ANCHOR_LOWER;

   if(ObjectCreate(0, textName, OBJ_TEXT, 0, t, textPrice))
   {
      ObjectSetString(0,  textName, OBJPROP_TEXT, text);
      ObjectSetString(0,  textName, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, textName, OBJPROP_FONTSIZE, InpPriceLabelSize);
      ObjectSetInteger(0, textName, OBJPROP_COLOR, c);
      ObjectSetInteger(0, textName, OBJPROP_ANCHOR, txtAnchor);
      ObjectSetInteger(0, textName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, textName, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, textName, OBJPROP_BACK, false);
      ObjectSetString(0,  textName, OBJPROP_TOOLTIP, text);
   }

   return true;
}

//+------------------------------------------------------------------+
//| Graphic Helpers (Window 0 - Main Chart)                          |
//+------------------------------------------------------------------+
bool DrawPriceMarker(datetime t, double price, int arrowCode, color c, ENUM_ARROW_ANCHOR anchor, string tooltip, int sz=0)
{
   string name = objPrefix + "M_" + IntegerToString((long)t);
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_ARROW, 0, t, price))
   {
      ObjectSetInteger(0, name, OBJPROP_ARROWCODE, arrowCode);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, (sz > 0) ? sz : InpPriceMarkSize);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetString(0,  name, OBJPROP_TOOLTIP, tooltip);
      return true;
   }
   return false;
}

bool DrawPriceText(datetime t, double price, string text, color c, ENUM_ANCHOR_POINT anchor)
{
   string name = objPrefix + "T_" + IntegerToString((long)t);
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

bool DrawPriceVLine(datetime t, color c)
{
   string name = objPrefix + "V_" + IntegerToString((long)t);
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

void DrawHLineSegment(string tag, datetime t1, datetime t2, double price, color c, ENUM_LINE_STYLE style, int width, string tooltip)
{
   string name = objPrefix + tag;
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetString(0,  name, OBJPROP_TOOLTIP, tooltip);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 0, price);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0,  name, OBJPROP_PRICE, 1, price);
   }
}

void DeleteHLineSegment(string tag)
{
   ObjectDelete(0, objPrefix + tag);
}

void DrawCustomText(string tag, datetime t, double price, string text, color c, ENUM_ANCHOR_POINT anchor)
{
   string name = objPrefix + tag;
   ObjectDelete(0, name);
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
   {
      ObjectSetString(0,  name, OBJPROP_TEXT, text);
      ObjectSetString(0,  name, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, name, OBJPROP_COLOR, c);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
}

void RenderStatusPanel(string line1, string line2, color c1, color c2)
{
   if(!InpShowPanel)
   {
      ObjectDelete(0, objPrefix + "PNL_BG");
      ObjectDelete(0, objPrefix + "PNL_L1");
      ObjectDelete(0, objPrefix + "PNL_L2");
      return;
   }

   string bg = objPrefix + "PNL_BG";
   string l1 = objPrefix + "PNL_L1";
   string l2 = objPrefix + "PNL_L2";

   int xPos = 15;
   int yPos = 20;

   if(ObjectFind(0, bg) < 0)
   {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_CORNER, InpPanelCorner);
      ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, xPos);
      ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, yPos);
      ObjectSetInteger(0, bg, OBJPROP_XSIZE, 460);
      ObjectSetInteger(0, bg, OBJPROP_YSIZE, 48);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'18,18,24');
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_COLOR, clrDimGray);
      ObjectSetInteger(0, bg, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
   }

   if(ObjectFind(0, l1) < 0)
   {
      ObjectCreate(0, l1, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, l1, OBJPROP_CORNER, InpPanelCorner);
      ObjectSetInteger(0, l1, OBJPROP_XDISTANCE, xPos + 10);
      ObjectSetInteger(0, l1, OBJPROP_YDISTANCE, yPos + 6);
      ObjectSetString(0,  l1, OBJPROP_FONT, "Segoe UI Bold");
      ObjectSetInteger(0, l1, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, l1, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, l1, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  l1, OBJPROP_TEXT, line1);
   ObjectSetInteger(0, l1, OBJPROP_COLOR, c1);

   if(ObjectFind(0, l2) < 0)
   {
      ObjectCreate(0, l2, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, l2, OBJPROP_CORNER, InpPanelCorner);
      ObjectSetInteger(0, l2, OBJPROP_XDISTANCE, xPos + 10);
      ObjectSetInteger(0, l2, OBJPROP_YDISTANCE, yPos + 26);
      ObjectSetString(0,  l2, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, l2, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, l2, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, l2, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  l2, OBJPROP_TEXT, line2);
   ObjectSetInteger(0, l2, OBJPROP_COLOR, c2);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();

   if(InpMA1 <= 0 || InpMA2 <= 0 || InpMA3 <= 0 || InpMA4 <= 0 || InpFast <= 0 || InpSignal <= 0)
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

   objPrefix = StringFormat("PMA_SYS_%d_%d_%d_%d_", InpMA1, InpMA2, InpMA3, InpMA4);

   SetIndexBuffer(0, BufferRibbon,       INDICATOR_DATA);
   SetIndexBuffer(1, BufferColors,       INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufferCross1280,    INDICATOR_DATA);
   SetIndexBuffer(3, BufferContinuation, INDICATOR_DATA);
   SetIndexBuffer(4, BufferHoldState,    INDICATOR_CALCULATIONS);

   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorBull);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorBear);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColorNeutral);
   PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpRibbonWidth);
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(1, PLOT_DRAW_TYPE, InpShowStartMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(1, PLOT_ARROW, 117);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpColorCross);
   PlotIndexSetInteger(1, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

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

   string shortName = StringFormat("Paolo MA Alignment (%d/%d/%d/%d)", InpMA1, InpMA2, InpMA3, InpMA4);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   PlotIndexSetString(0, PLOT_LABEL, isFrench ? "Ruban d'Alignement" : "Alignment Ribbon");
   PlotIndexSetString(1, PLOT_LABEL, isFrench ? "Début : croisement 1280" : "Start: 1280 cross");
   PlotIndexSetString(2, PLOT_LABEL, isFrench ? "Début : continuation" : "Start: continuation");

   h_ma1    = iMA(_Symbol, _Period, InpMA1,    0, InpMAMethod, InpPrice);
   h_ma2    = iMA(_Symbol, _Period, InpMA2,    0, InpMAMethod, InpPrice);
   h_ma3    = iMA(_Symbol, _Period, InpMA3,    0, InpMAMethod, InpPrice);
   h_ma4    = iMA(_Symbol, _Period, InpMA4,    0, InpMAMethod, InpPrice);
   h_fast   = iMA(_Symbol, _Period, InpFast,   0, InpMAMethod, InpPrice);
   h_signal = iMA(_Symbol, _Period, InpSignal, 0, InpMAMethod, InpPrice);
   h_atr    = iATR(_Symbol, _Period, 14);

   if(h_ma1 == INVALID_HANDLE || h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || 
      h_ma4 == INVALID_HANDLE || h_fast == INVALID_HANDLE || h_signal == INVALID_HANDLE || h_atr == INVALID_HANDLE)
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
   IndicatorRelease(h_fast);
   IndicatorRelease(h_signal);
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
   if(rates_total < maxMA + 25) return 0;

   bool objChanged = false;

   if(prev_calculated == 0)
   {
      ObjectsDeleteAll(0, objPrefix);
      objChanged = true;
   }

   if(BarsCalculated(h_ma1) < rates_total || BarsCalculated(h_ma2) < rates_total ||
      BarsCalculated(h_ma3) < rates_total || BarsCalculated(h_ma4) < rates_total ||
      BarsCalculated(h_fast) < rates_total || BarsCalculated(h_signal) < rates_total ||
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

   double ma1[], ma2[], ma3[], ma4[], mFast[], mSig[], atr[];
   ArraySetAsSeries(ma1, false);
   ArraySetAsSeries(ma2, false);
   ArraySetAsSeries(ma3, false);
   ArraySetAsSeries(ma4, false);
   ArraySetAsSeries(mFast, false);
   ArraySetAsSeries(mSig, false);
   ArraySetAsSeries(atr, false);

   if(CopyBuffer(h_ma1, 0, 0, to_copy, ma1) != to_copy) return 0;
   if(CopyBuffer(h_ma2, 0, 0, to_copy, ma2) != to_copy) return 0;
   if(CopyBuffer(h_ma3, 0, 0, to_copy, ma3) != to_copy) return 0;
   if(CopyBuffer(h_ma4, 0, 0, to_copy, ma4) != to_copy) return 0;
   if(CopyBuffer(h_fast, 0, 0, to_copy, mFast) != to_copy) return 0;
   if(CopyBuffer(h_signal, 0, 0, to_copy, mSig) != to_copy) return 0;
   if(CopyBuffer(h_atr, 0, 0, to_copy, atr) != to_copy) return 0;

   int base_idx = rates_total - to_copy;

   if(ArraySize(g_stateHistory) < rates_total)
      ArrayResize(g_stateHistory, rates_total + 500);

   for(int i = start; i < rates_total; i++)
   {
      BufferCross1280[i]    = EMPTY_VALUE;
      BufferContinuation[i] = EMPTY_VALUE;

      datetime cTime = time[i];

      // 3. Suppression propre de TOUS les objets provisoires créés sur cette barre en cours
      if(prev_calculated > 0)
      {
         string tStr = IntegerToString((long)cTime);
         // Marqueurs d'alignement
         if(ObjectFind(0, objPrefix + "M_" + tStr) >= 0) { ObjectDelete(0, objPrefix + "M_" + tStr); objChanged = true; }
         if(ObjectFind(0, objPrefix + "T_" + tStr) >= 0) { ObjectDelete(0, objPrefix + "T_" + tStr); objChanged = true; }
         if(ObjectFind(0, objPrefix + "V_" + tStr) >= 0) { ObjectDelete(0, objPrefix + "V_" + tStr); objChanged = true; }

         // Objets de trade virtuel
         if(ObjectFind(0, objPrefix + "TR_E_" + tStr) >= 0)        { ObjectDelete(0, objPrefix + "TR_E_" + tStr);        objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_E_" + tStr + "_T") >= 0)   { ObjectDelete(0, objPrefix + "TR_E_" + tStr + "_T");   objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_IGN_" + tStr) >= 0)      { ObjectDelete(0, objPrefix + "TR_IGN_" + tStr);      objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_IGN_" + tStr + "_T") >= 0) { ObjectDelete(0, objPrefix + "TR_IGN_" + tStr + "_T"); objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_X_" + tStr) >= 0)        { ObjectDelete(0, objPrefix + "TR_X_" + tStr);        objChanged = true; }
         if(ObjectFind(0, objPrefix + "TR_X_" + tStr + "_T") >= 0)   { ObjectDelete(0, objPrefix + "TR_X_" + tStr + "_T");   objChanged = true; }

         // Ligne de stop et étiquette si trade ouvert sur cette même barre
         if(ObjectFind(0, objPrefix + "SL_" + tStr) >= 0)          { ObjectDelete(0, objPrefix + "SL_" + tStr);          objChanged = true; }
         if(ObjectFind(0, objPrefix + "SL_TXT_" + tStr) >= 0)      { ObjectDelete(0, objPrefix + "SL_TXT_" + tStr);      objChanged = true; }
      }

      if(i < maxMA - 1)
      {
         BufferRibbon[i]      = EMPTY_VALUE;
         BufferColors[i]      = 2;
         BufferHoldState[i]   = 0.0;
         VirtualTradeState emptySt;
         ZeroMemory(emptySt);
         g_stateHistory[i] = emptySt;
         continue;
      }

      int k = i - base_idx;

      double a1 = ma1[k];
      double a2 = ma2[k];
      double a3 = ma3[k];
      double a4 = ma4[k];
      double mf = mFast[k];
      double ms = mSig[k];
      double cHigh  = high[i];
      double cLow   = low[i];
      double cOpen  = open[i];
      double cClose = close[i];
      double curATR = atr[k];
      if(curATR <= 0.0) curATR = _Point * 10;

      // 1. Strict-with-Hold Ribbon Engine
      VirtualTradeState st = (i > 0) ? g_stateHistory[i - 1] : g_stateHistory[0];
      int prevHold = st.ribbonState;
      int holdSt   = prevHold;

      // Exit conditions from Green (+1) or Red (-1)
      if(holdSt == 1 && ((a1 < a3 && a2 < a3) || a3 < a4))
         holdSt = 0;
      else if(holdSt == -1 && ((a1 > a3 && a2 > a3) || a3 > a4))
         holdSt = 0;

      // Entry condition (Strict Alignment from 0, or direct flip)
      bool strictBull = (a1 > a2 && a2 > a3 && a3 > a4);
      bool strictBear = (a1 < a2 && a2 < a3 && a3 < a4);

      if(holdSt == 0)
      {
         if(strictBull) holdSt = 1;
         else if(strictBear) holdSt = -1;
      }

      st.ribbonState     = holdSt;
      BufferHoldState[i] = (double)holdSt;
      BufferRibbon[i]    = 1.0;

      if(holdSt == 1)      BufferColors[i] = 0; // Green
      else if(holdSt == -1) BufferColors[i] = 1; // Red
      else                 BufferColors[i] = 2; // Orange

      if(i < maxMA)
      {
         g_stateHistory[i] = st;
         continue;
      }

      int k_prev = i - 1 - base_idx;
      if(k_prev < 0) k_prev = 0;
      double a1_prev = ma1[k_prev];
      double a2_prev = ma2[k_prev];
      double a3_prev = ma3[k_prev];
      double a4_prev = ma4[k_prev];

      bool prevStrictBull = (a1_prev > a2_prev && a2_prev > a3_prev && a3_prev > a4_prev);
      bool prevStrictBear = (a1_prev < a2_prev && a2_prev < a3_prev && a3_prev < a4_prev);

      bool isNewStrictBull = (strictBull && !prevStrictBull);
      bool isNewStrictBear = (strictBear && !prevStrictBear);

      // Alignment Markers Logic
      bool isPhaseStartBull  = (holdSt == 1 && prevHold != 1);
      bool isPhaseStartBear  = (holdSt == -1 && prevHold != -1);
      bool isRealignmentBull = (holdSt == 1 && prevHold == 1 && isNewStrictBull);
      bool isRealignmentBear = (holdSt == -1 && prevHold == -1 && isNewStrictBear);

      if(InpShowStartMarks)
      {
         if(isPhaseStartBull || isPhaseStartBear)
         {
            bool isCross = isPhaseStartBull ? (a3_prev <= a4_prev) : (a3_prev >= a4_prev);
            if(isCross) BufferCross1280[i] = 1.2;
            else        BufferContinuation[i] = 1.2;

            if(InpShowOnPrice)
            {
               double priceY = isPhaseStartBull ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               ENUM_ARROW_ANCHOR anchor = isPhaseStartBull ? ANCHOR_TOP : ANCHOR_BOTTOM;
               int arrowCode = isCross ? 117 : 159;
               color markColor = isCross ? InpColorCross : InpColorCont;
               string tip = isCross ? (isFrench ? "Début : croisement 1280" : "Start: 1280 cross")
                                    : (isFrench ? "Début : continuation" : "Start: continuation");

               if(DrawPriceMarker(cTime, priceY, arrowCode, markColor, anchor, tip)) objChanged = true;
               if(InpPriceLabel)
               {
                  double textPrice = isPhaseStartBull ? (priceY - 0.4 * curATR) : (priceY + 0.4 * curATR);
                  ENUM_ANCHOR_POINT txtAnchor = isPhaseStartBull ? ANCHOR_UPPER : ANCHOR_LOWER;
                  if(DrawPriceText(cTime, textPrice, isCross ? "1280" : "CONT", markColor, txtAnchor)) objChanged = true;
               }
               if(InpPriceVLine)
               {
                  if(DrawPriceVLine(cTime, markColor)) objChanged = true;
               }
            }
         }
         else if(isRealignmentBull || isRealignmentBear)
         {
            BufferContinuation[i] = 1.2;
            if(InpShowOnPrice)
            {
               double priceY = isRealignmentBull ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               ENUM_ARROW_ANCHOR anchor = isRealignmentBull ? ANCHOR_TOP : ANCHOR_BOTTOM;
               string tip = isFrench ? "Réalignement : continuation" : "Realignment: continuation";
               if(DrawPriceMarker(cTime, priceY, 159, InpColorCont, anchor, tip, 3)) objChanged = true;
            }
         }
      }

      // ==============================================================
      // VIRTUAL TRADE STATE MACHINE
      // ==============================================================
      if(InpShowSignals)
      {
         // 1. Arming
         if(!st.tradeActive)
         {
            if(isNewStrictBull && st.armState == 0)
            {
               st.armState    = 1;
               st.extPrice    = cHigh;
               st.freezeLevel = 0.0;
            }
            else if(isNewStrictBear && st.armState == 0)
            {
               st.armState    = -1;
               st.extPrice    = cLow;
               st.freezeLevel = 0.0;
            }

            // 2. Cancellation: strict alignment broken before entry
            if(st.armState == 1 && !strictBull)
            {
               st.armState    = 0;
               st.extPrice    = 0.0;
               st.freezeLevel = 0.0;
               DeleteHLineSegment("LVL_WAIT");
               DeleteHLineSegment("SL_WAIT");
            }
            else if(st.armState == -1 && !strictBear)
            {
               st.armState    = 0;
               st.extPrice    = 0.0;
               st.freezeLevel = 0.0;
               DeleteHLineSegment("LVL_WAIT");
               DeleteHLineSegment("SL_WAIT");
            }

            // 3. Pullback Phase
            if(st.armState == 1) // Bullish
            {
               if(mf > ms && st.freezeLevel == 0.0)
               {
                  st.extPrice = MathMax(st.extPrice, cHigh);
               }
               else if(mf <= ms && st.freezeLevel == 0.0)
               {
                  st.freezeLevel = st.extPrice;
                  st.freezeTime  = cTime;
               }

               // 4. Entry Trigger
               if(st.freezeLevel > 0.0)
               {
                  double plannedSL = (a3 + a4) / 2.0;

                  if(cHigh > st.freezeLevel)
                  {
                     double entryP = MathMax(cOpen, st.freezeLevel);
                     double slDist = entryP - plannedSL;

                     if(plannedSL < entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                     {
                        // Open Virtual Buy Trade
                        st.tradeActive = true;
                        st.tradeDir    = 1;
                        st.entryTime   = cTime;
                        st.entryPrice  = entryP;
                        st.slPrice     = plannedSL;
                        st.initialRisk = slDist;

                        // 1. DrawSignal (Flèche + Étiquette texte visible)
                        string eTxt = isFrench ? StringFormat("Achat %s", DoubleToString(entryP, _Digits))
                                               : StringFormat("Buy %s", DoubleToString(entryP, _Digits));
                        double markPrice = cLow - InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_E_%I64d", (long)cTime), cTime, markPrice, 233, InpColorBuy, eTxt, true, curATR);

                        // 2. Ligne de Stop nommée par trade (persiste sur l'historique)
                        string slTag = StringFormat("SL_%I64d", (long)cTime);
                        DrawHLineSegment(slTag, cTime, cTime, plannedSL, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

                        // 2. Étiquette texte au début de la ligne de Stop
                        string slTxt = isFrench ? StringFormat("Stop %s", DoubleToString(plannedSL, _Digits))
                                                : StringFormat("SL %s", DoubleToString(plannedSL, _Digits));
                        DrawCustomText(StringFormat("SL_TXT_%I64d", (long)cTime), cTime, plannedSL, slTxt, InpColorSL, ANCHOR_LEFT_LOWER);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        string ignTxt = isFrench ? "Ignoré (stop trop proche)" : "Ignored (SL too close)";
                        double markPrice = cLow - InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_IGN_%I64d", (long)cTime), cTime, markPrice, 251, clrGray, ignTxt, true, curATR);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     st.armState    = 0;
                     st.freezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("LVL_WAIT", st.freezeTime, cTime, st.freezeLevel, InpColorBuy, STYLE_DOT, 1, isFrench ? "Entrée si cassure : " + DoubleToString(st.freezeLevel, _Digits) : "Entry on break: " + DoubleToString(st.freezeLevel, _Digits));
                     DrawHLineSegment("SL_WAIT", st.freezeTime, cTime, plannedSL, clrGray, STYLE_DOT, 1, isFrench ? "Stop prévu : " + DoubleToString(plannedSL, _Digits) : "Projected SL: " + DoubleToString(plannedSL, _Digits));
                  }
               }
            }
            else if(st.armState == -1) // Bearish
            {
               if(mf < ms && st.freezeLevel == 0.0)
               {
                  st.extPrice = (st.extPrice == 0.0) ? cLow : MathMin(st.extPrice, cLow);
               }
               else if(mf >= ms && st.freezeLevel == 0.0)
               {
                  st.freezeLevel = st.extPrice;
                  st.freezeTime  = cTime;
               }

               if(st.freezeLevel > 0.0)
               {
                  double plannedSL = (a3 + a4) / 2.0;

                  if(cLow < st.freezeLevel)
                  {
                     double entryP = MathMin(cOpen, st.freezeLevel);
                     double slDist = plannedSL - entryP;

                     if(plannedSL > entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                     {
                        // Open Virtual Sell Trade
                        st.tradeActive = true;
                        st.tradeDir    = -1;
                        st.entryTime   = cTime;
                        st.entryPrice  = entryP;
                        st.slPrice     = plannedSL;
                        st.initialRisk = slDist;

                        string eTxt = isFrench ? StringFormat("Vente %s", DoubleToString(entryP, _Digits))
                                               : StringFormat("Sell %s", DoubleToString(entryP, _Digits));
                        double markPrice = cHigh + InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_E_%I64d", (long)cTime), cTime, markPrice, 234, InpColorSell, eTxt, false, curATR);

                        string slTag = StringFormat("SL_%I64d", (long)cTime);
                        DrawHLineSegment(slTag, cTime, cTime, plannedSL, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

                        string slTxt = isFrench ? StringFormat("Stop %s", DoubleToString(plannedSL, _Digits))
                                                : StringFormat("SL %s", DoubleToString(plannedSL, _Digits));
                        DrawCustomText(StringFormat("SL_TXT_%I64d", (long)cTime), cTime, plannedSL, slTxt, InpColorSL, ANCHOR_LEFT_UPPER);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        string ignTxt = isFrench ? "Ignoré (stop trop proche)" : "Ignored (SL too close)";
                        double markPrice = cHigh + InpPriceMarkOffsetATR * curATR;
                        DrawSignal(StringFormat("TR_IGN_%I64d", (long)cTime), cTime, markPrice, 251, clrGray, ignTxt, false, curATR);

                        DeleteHLineSegment("LVL_WAIT");
                        DeleteHLineSegment("SL_WAIT");
                        objChanged = true;
                     }
                     st.armState    = 0;
                     st.freezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("LVL_WAIT", st.freezeTime, cTime, st.freezeLevel, InpColorSell, STYLE_DOT, 1, isFrench ? "Entrée si cassure : " + DoubleToString(st.freezeLevel, _Digits) : "Entry on break: " + DoubleToString(st.freezeLevel, _Digits));
                     DrawHLineSegment("SL_WAIT", st.freezeTime, cTime, plannedSL, clrGray, STYLE_DOT, 1, isFrench ? "Stop prévu : " + DoubleToString(plannedSL, _Digits) : "Projected SL: " + DoubleToString(plannedSL, _Digits));
                  }
               }
            }
         }
         else // Trade is ACTIVE
         {
            // 2. Prolonger la ligne de stop jusqu'à la bougie courante
            string slTag = StringFormat("SL_%I64d", (long)st.entryTime);
            DrawHLineSegment(slTag, st.entryTime, cTime, st.slPrice, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

            bool slHit = false;
            bool ribbonExit = false;

            // 5. Check Stop Loss (from bar after entry)
            if(cTime > st.entryTime)
            {
               if(st.tradeDir == 1 && cLow <= st.slPrice) slHit = true;
               else if(st.tradeDir == -1 && cHigh >= st.slPrice) slHit = true;
            }

            // 6. Check Ribbon Exit
            if(st.tradeDir == 1 && holdSt <= 0) ribbonExit = true;
            else if(st.tradeDir == -1 && holdSt >= 0) ribbonExit = true;

            // Stop Loss takes priority over ribbon exit
            if(slHit)
            {
               double exitP = (st.tradeDir == 1) ? MathMin(cOpen, st.slPrice) : MathMax(cOpen, st.slPrice);
               double rRes  = (exitP - st.entryPrice) * (double)st.tradeDir / st.initialRisk;
               string rStr  = StringFormat("Stop %.1fR", rRes);

               // 2. Fixer l'extrémité droite sur la barre de sortie (ne pas supprimer la ligne)
               DrawHLineSegment(slTag, st.entryTime, cTime, st.slPrice, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

               // 1. DrawSignal pour la sortie de Stop
               double markPrice = (st.tradeDir == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               DrawSignal(StringFormat("TR_X_%I64d", (long)cTime), cTime, markPrice, 251, clrRed, rStr, (st.tradeDir == 1), curATR);

               st.tradeActive = false;
               objChanged     = true;
            }
            else if(ribbonExit)
            {
               double exitP = cClose;
               double rRes  = (exitP - st.entryPrice) * (double)st.tradeDir / st.initialRisk;
               string sign  = (rRes > 0.0) ? "+" : "";

               // 4. Précision de la cause de sortie (croisement 1280 ou pullback profond)
               bool byCross = (st.tradeDir == 1) ? (a3 < a4) : (a3 > a4);
               string reasonShort = byCross ? (isFrench ? "croisement 1280" : "1280 cross")
                                            : (isFrench ? "pullback" : "pullback");

               string rStr = isFrench ? StringFormat("Sortie %s%.1fR (%s)", sign, rRes, reasonShort)
                                      : StringFormat("Exit %s%.1fR (%s)", sign, rRes, reasonShort);

               DrawHLineSegment(slTag, st.entryTime, cTime, st.slPrice, InpColorSL, STYLE_SOLID, 2, "Stop Loss");

               double markPrice = (st.tradeDir == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
               DrawSignal(StringFormat("TR_X_%I64d", (long)cTime), cTime, markPrice, 251, clrOrange, rStr, (st.tradeDir == 1), curATR);

               st.tradeActive = false;
               objChanged     = true;
            }
         }
      }

      g_stateHistory[i] = st;
   }

   // Status Panel Rendering
   VirtualTradeState curSt = g_stateHistory[rates_total - 1];
   string pnlL1 = "";
   string pnlL2 = "";
   color  colL1 = clrWhite;
   color  colL2 = clrOrange;

   // Line 2: Ribbon trend
   if(curSt.ribbonState == 1)       { pnlL2 = isFrench ? "Tendance haussière (vert)" : "Bullish trend (green)"; colL2 = InpColorBull; }
   else if(curSt.ribbonState == -1) { pnlL2 = isFrench ? "Tendance baissière (rouge)" : "Bearish trend (red)"; colL2 = InpColorBear; }
   else                             { pnlL2 = isFrench ? "Neutre / Transition (orange)" : "Neutral / Transition (orange)"; colL2 = InpColorNeutral; }

   // Line 1: Trade engine status
   if(curSt.tradeActive)
   {
      double curClose = close[rates_total - 1];
      double latentR  = (curClose - curSt.entryPrice) * (double)curSt.tradeDir / curSt.initialRisk;
      string signR    = (latentR > 0.0) ? "+" : "";
      if(curSt.tradeDir == 1)
      {
         pnlL1 = isFrench ? StringFormat("Achat en cours depuis %s — stop %s — %s%.1fR", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR)
                          : StringFormat("Buy in progress from %s — SL %s — %s%.1fR", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR);
         colL1 = InpColorBuy;
      }
      else
      {
         pnlL1 = isFrench ? StringFormat("Vente en cours depuis %s — stop %s — %s%.1fR", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR)
                          : StringFormat("Sell in progress from %s — SL %s — %s%.1fR", DoubleToString(curSt.entryPrice, _Digits), DoubleToString(curSt.slPrice, _Digits), signR, latentR);
         colL1 = InpColorSell;
      }
   }
   else if(curSt.armState != 0)
   {
      if(curSt.freezeLevel > 0.0)
      {
         double plannedSL = (ma3[rates_total - 1 - base_idx] + ma4[rates_total - 1 - base_idx]) / 2.0;
         if(curSt.armState == 1)
         {
            pnlL1 = isFrench ? StringFormat("Entrée achat si cassure de %s — stop prévu %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits))
                             : StringFormat("Buy entry on break of %s — projected SL %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits));
            colL1 = InpColorBuy;
         }
         else
         {
            pnlL1 = isFrench ? StringFormat("Entrée vente si cassure de %s — stop prévu %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits))
                             : StringFormat("Sell entry on break of %s — projected SL %s", DoubleToString(curSt.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits));
            colL1 = InpColorSell;
         }
      }
      else
      {
         if(curSt.armState == 1)
            pnlL1 = isFrench ? "Armé (achat) : attente du pullback 5/20" : "Armed (buy): waiting for 5/20 pullback";
         else
            pnlL1 = isFrench ? "Armé (vente) : attente du pullback 5/20" : "Armed (sell): waiting for 5/20 pullback";
         colL1 = clrYellow;
      }
   }
   else
   {
      pnlL1 = isFrench ? "En attente d'un alignement strict" : "Waiting for strict alignment";
      colL1 = clrLightGray;
   }

   RenderStatusPanel(pnlL1, pnlL2, colL1, colL2);

   if(InpShowOnPrice && objChanged) ChartRedraw(0);

   // ==============================================================
   // CLOSED BAR LIFECYCLE ALERTS (ANTI-REPAINT)
   // ==============================================================
   if(InpAlerts && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastAlertTime)
      {
         VirtualTradeState stClosed = g_stateHistory[lastClosedBar];
         VirtualTradeState stPrior  = g_stateHistory[lastClosedBar - 1];

         string alertMsg = "";

         // A. Entry Alert
         if(stClosed.tradeActive && !stPrior.tradeActive)
         {
            if(stClosed.tradeDir == 1)
               alertMsg = isFrench ? StringFormat("🟢 [%s] [%s] Signal ACHAT %s — stop %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits))
                                   : StringFormat("🟢 [%s] [%s] BUY Signal %s — SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits));
            else
               alertMsg = isFrench ? StringFormat("🔴 [%s] [%s] Signal VENTE %s — stop %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits))
                                   : StringFormat("🔴 [%s] [%s] SELL Signal %s — SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.entryPrice, _Digits), DoubleToString(stClosed.slPrice, _Digits));
         }
         // B. Arming Alert
         else if(stClosed.armState != 0 && stPrior.armState == 0 && !stClosed.tradeActive)
         {
            if(stClosed.armState == 1)
               alertMsg = isFrench ? StringFormat("🔔 [%s] [%s] Alignement strict haussier : attente du pullback 5/20", _Symbol, EnumToString(_Period))
                                   : StringFormat("🔔 [%s] [%s] Strict Bullish Alignment: waiting for 5/20 pullback", _Symbol, EnumToString(_Period));
            else
               alertMsg = isFrench ? StringFormat("🔔 [%s] [%s] Alignement strict baissier : attente du pullback 5/20", _Symbol, EnumToString(_Period))
                                   : StringFormat("🔔 [%s] [%s] Strict Bearish Alignment: waiting for 5/20 pullback", _Symbol, EnumToString(_Period));
         }
         // C. Level Frozen Alert
         else if(stClosed.freezeLevel > 0.0 && stPrior.freezeLevel == 0.0 && !stClosed.tradeActive)
         {
            double plannedSL = (ma3[lastClosedBar - base_idx] + ma4[lastClosedBar - base_idx]) / 2.0;
            if(stClosed.armState == 1)
               alertMsg = isFrench ? StringFormat("🎯 [%s] [%s] Pullback 5/20 : entrée achat si cassure de %s, stop prévu %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits))
                                   : StringFormat("🎯 [%s] [%s] 5/20 Pullback: buy entry on break of %s, projected SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits));
            else
               alertMsg = isFrench ? StringFormat("🎯 [%s] [%s] Pullback 5/20 : entrée vente si cassure de %s, stop prévu %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits))
                                   : StringFormat("🎯 [%s] [%s] 5/20 Pullback: sell entry on break of %s, projected SL %s", _Symbol, EnumToString(_Period), DoubleToString(stClosed.freezeLevel, _Digits), DoubleToString(plannedSL, _Digits));
         }
         // D. Trade Exit Alert (4. Cause réelle spécifiée)
         else if(!stClosed.tradeActive && stPrior.tradeActive)
         {
            bool slTriggered = (stPrior.tradeDir == 1) ? (low[lastClosedBar] <= stPrior.slPrice) : (high[lastClosedBar] >= stPrior.slPrice);
            if(slTriggered)
            {
               double exitP = (stPrior.tradeDir == 1) ? MathMin(open[lastClosedBar], stPrior.slPrice) : MathMax(open[lastClosedBar], stPrior.slPrice);
               double rRes  = (exitP - stPrior.entryPrice) * (double)stPrior.tradeDir / stPrior.initialRisk;
               alertMsg = isFrench ? StringFormat("❌ [%s] [%s] Stop touché %.1fR", _Symbol, EnumToString(_Period), rRes)
                                   : StringFormat("❌ [%s] [%s] Stop Loss Hit %.1fR", _Symbol, EnumToString(_Period), rRes);
            }
            else
            {
               double exitP = close[lastClosedBar];
               double rRes  = (exitP - stPrior.entryPrice) * (double)stPrior.tradeDir / stPrior.initialRisk;
               string sign  = (rRes > 0.0) ? "+" : "";

               int k_closed = lastClosedBar - base_idx;
               bool byCross = (stPrior.tradeDir == 1) ? (ma3[k_closed] < ma4[k_closed]) : (ma3[k_closed] > ma4[k_closed]);
               string causeStr = byCross ? (isFrench ? "croisement 1280 / 5120" : "1280 / 5120 cross")
                                         : (isFrench ? "pullback profond" : "deep pullback");

               alertMsg = isFrench ? StringFormat("🟠 [%s] [%s] Sortie (%s) %s%.1fR", _Symbol, EnumToString(_Period), causeStr, sign, rRes)
                                   : StringFormat("🟠 [%s] [%s] Exit (%s) %s%.1fR", _Symbol, EnumToString(_Period), causeStr, sign, rRes);
            }
         }
         // E. Ribbon Phase Start
         else if(stClosed.ribbonState != stPrior.ribbonState && (stClosed.ribbonState == 1 || stClosed.ribbonState == -1))
         {
            int k_prev = lastClosedBar - 1 - base_idx;
            if(k_prev < 0) k_prev = 0;
            bool isCross = (stClosed.ribbonState == 1) ? (ma3[k_prev] <= ma4[k_prev]) : (ma3[k_prev] >= ma4[k_prev]);
            string typeStr = isCross ? (isFrench ? "croisement 1280" : "1280 cross") : "continuation";

            if(stClosed.ribbonState == 1)
               alertMsg = isFrench ? StringFormat("🟢 [%s] [%s] Début de phase HAUSSIÈRE — %s", _Symbol, EnumToString(_Period), typeStr)
                                   : StringFormat("🟢 [%s] [%s] Bullish Phase Start — %s", _Symbol, EnumToString(_Period), typeStr);
            else
               alertMsg = isFrench ? StringFormat("🔴 [%s] [%s] Début de phase BAISSIÈRE — %s", _Symbol, EnumToString(_Period), typeStr)
                                   : StringFormat("🔴 [%s] [%s] Bearish Phase Start — %s", _Symbol, EnumToString(_Period), typeStr);
         }

         if(alertMsg != "")
         {
            lastAlertTime = barTime;
            Alert(alertMsg);
            if(InpEnablePush) SendNotification(alertMsg);
         }
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
