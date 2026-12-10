//+------------------------------------------------------------------+
//|                                    Paolo_Polarity_Alignment.mq5 |
//|                   Copyright 2026, Vogel Sessien Paolo BASSO     |
//|                     https://www.mql5.com/en/users/vogelpaolo     |
//+------------------------------------------------------------------+
#property copyright "Vogel Sessien Paolo BASSO"
#property link      "https://www.mql5.com/en/users/vogelpaolo"
#property version   "1.00"
#property indicator_separate_window

#property indicator_minimum 0.0
#property indicator_maximum 2.4

#property indicator_buffers 9
#property indicator_plots   4

//--- Plot 1: Polarity Ribbon (Top Band 1.1 -> 1.5)
#property indicator_label1  "Polarity Ribbon"
#property indicator_type1   DRAW_COLOR_HISTOGRAM2
#property indicator_color1  clrCrimson, clrLimeGreen, clrDimGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//--- Plot 2: Alignment Ribbon (Bottom Band 0.0 -> 1.0)
#property indicator_label2  "Alignment Ribbon"
#property indicator_type2   DRAW_COLOR_HISTOGRAM2
#property indicator_color2  clrLimeGreen, clrCrimson, clrOrange
#property indicator_style2  STYLE_SOLID
#property indicator_width2  4

//--- Plot 3: 1280 Cross Alignment Marker
#property indicator_label3  "Alignment Start: 1280 cross"
#property indicator_type3   DRAW_ARROW
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

//--- Plot 4: Continuation Alignment Marker
#property indicator_label4  "Alignment Start: continuation"
#property indicator_type4   DRAW_ARROW
#property indicator_style4  STYLE_SOLID
#property indicator_width4  2

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

enum ENUM_FILTER_MODE
{
   FILTER_AUTO = 0, // Auto (M1 uniquement / M1 only)
   FILTER_ON   = 1, // Toujours actif / Always on
   FILTER_OFF  = 2  // Désactivé / Disabled
};

enum ENUM_FILTER_SRC
{
   FILTSRC_MA4    = 0, // MM 4 (5120) vs MM81920
   FILTSRC_PRICE  = 1, // Prix de clôture vs MM81920 / Close vs MA81920
   FILTSRC_HYBRID = 2  // Hybride cloud 20480/81920 / Hybrid cloud 20480/81920
};

enum ENUM_TRADE_DIR
{
   DIR_BOTH      = 0, // Les 2 sens / Both
   DIR_BUY_ONLY  = 1, // Achat uniquement / Buy only
   DIR_SELL_ONLY = 2  // Vente uniquement / Sell only
};

//+------------------------------------------------------------------+
//| Input Parameters                                                 |
//+------------------------------------------------------------------+
input group "=== 0. Langue / Language ==="
input ENUM_APP_LANG      InpLanguage            = LANG_AUTO;    // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpFast                = 5;            // MM Rapide Entrée / Fast Entry MA (5)
input int                InpSignal              = 20;           // MM Signal & Polarité / Signal & Polarity MA (20)
input int                InpMA1                 = 80;           // Période MM 1 / MA 1 Period (80)
input int                InpMA2                 = 320;          // Période MM 2 / MA 2 Period (320)
input int                InpMA3                 = 1280;         // Période MM 3 / MA 3 Period (1280)
input int                InpMA4                 = 5120;         // Période MM 4 / MA 4 Period (5120)
input int                InpFilterMA            = 81920;        // Période Filtre Polarité / Filter MA (81920)
input ENUM_MA_METHOD     InpMAMethod            = MODE_SMA;     // Méthode des MM / MA Method
input ENUM_APPLIED_PRICE InpPrice               = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Système 1 : Polarité / System 1: Polarity ==="
input bool               InpShowPOL             = true;         // [✔] Afficher Système Polarité / Show Polarity
input ENUM_TRADE_DIR     InpDirectionPOL        = DIR_BOTH;     // Direction autorisée POL / Allowed POL Direction
input ENUM_FILTER_MODE   InpFilterMode          = FILTER_AUTO;  // Filtre MM81920 — Polarité / Polarity Filter
input ENUM_FILTER_MODE   InpFilterModeALI       = FILTER_AUTO;  // Filtre MM81920 — Alignement / Alignment Filter
input ENUM_FILTER_SRC    InpFilterSource        = FILTSRC_HYBRID; // Filtre MM81920 Polarité basé sur / Polarity filter based on
input ENUM_FILTER_SRC    InpFilterSourceALI     = FILTSRC_MA4;    // Filtre MM81920 Alignement basé sur / Alignment filter based on
input int                InpCloudMA             = 20480;          // MM du cloud hybride / Hybrid cloud MA (20480)
input int                InpHybridSlope         = 1280;           // Pente MM5120 sur N bougies / MA5120 slope bars (1280)
input bool               InpEnableEntry1        = true;         // [✔] Activer Entrée 1 (Polarité) / Enable Entry 1
input bool               InpEnableD2            = true;         // [✔] Activer Entrée D2 (Deuxième Position) / Enable D2
input double             InpMinSLPercent        = 0.15;         // Distance SL min (% du prix) / Min SL Dist (%)
input color              InpColorPol1Buy        = clrDodgerBlue;// Couleur POL1 Achat / POL1 Buy Color
input color              InpColorPol1Sell       = clrOrangeRed; // Couleur POL1 Vente / POL1 Sell Color
input color              InpColorPol2Buy        = clrDeepSkyBlue;// Couleur POL2 Achat / POL2 Buy Color
input color              InpColorPol2Sell       = clrTomato;    // Couleur POL2 Vente / POL2 Sell Color

input group "=== 3. Système 2 : Alignement / System 2: Alignment ==="
input bool               InpShowALI             = true;         // [✔] Afficher Système Alignement / Show Alignment
input ENUM_TRADE_DIR     InpDirectionALI        = DIR_BOTH;     // Direction autorisée ALI / Allowed ALI Direction
input color              InpColorAliBuy         = clrLime;      // Couleur ALI Achat / ALI Buy Color
input color              InpColorAliSell        = clrCrimson;   // Couleur ALI Vente / ALI Sell Color
input bool               InpShowAlignMarks      = false;        // [ ] Afficher marqueurs début dans sous-fenêtre
input color              InpColorCross          = clrDodgerBlue;// Couleur croisement 1280 / 1280 cross color
input color              InpColorCont           = clrMagenta;   // Couleur continuation / Continuation color

input group "=== 4. Télémétrie Graphique / Chart Telemetry ==="
input int                InpPriceMarkSize       = 5;            // Taille marqueurs bougies / Candle marker size
input double             InpPriceMarkOffsetATR  = 0.5;          // Écart bougie en ATR(14) / Candle offset in ATR
input bool               InpPriceLabel          = true;         // Étiquettes de prix / Price text labels
input int                InpPriceLabelSize      = 9;            // Taille police étiquettes / Label font size
input bool               InpPriceVLine          = true;         // Lignes verticales de signal / Vertical lines
input bool               InpShowStatusLines     = true;         // [✔] Afficher les 2 lignes d'état en sous-fenêtre
input int                InpStatusFontSize      = 9;            // Taille police de l'état / Status font size

input group "=== 5. Alertes / Alerts ==="
input bool               InpAlerts              = false;        // [✔] Alertes sonores & pop-up / Sound & pop-up alerts
input bool               InpEnablePush          = false;        // Notifications push mobiles / Mobile push notifications

//+------------------------------------------------------------------+
//| Indicator Buffers                                                |
//+------------------------------------------------------------------+
double BufferPolLow[];
double BufferPolHigh[];
double BufferPolColor[];
double BufferAliLow[];
double BufferAliHigh[];
double BufferAliColor[];
double BufferCross1280[];
double BufferContinuation[];
double BufferAliHold[];

int      h_fast, h_sig, h_ma1, h_ma2, h_ma3, h_ma4, h_filt, h_atr;
int      h_mid = INVALID_HANDLE;   // MM20480 du cloud hybride
bool     hybridNeeded = false;
bool     isFrench = false;
bool     firstRun = true;
datetime lastAlertTime = 0;
string   objPrefix = "";

// State Structures
struct VirtualTrade
{
   bool     active;
   datetime entryTime;
   double   entryPrice;
   double   slPrice;
   double   initialRisk;
   int      tradeDir;   // +1 Buy, -1 Sell
   int      exitReason; // 0=None, 1=SL, 2=PolChange, 3=RibbonDeep, 4=RibbonCross
   double   exitR;
};

struct PolSetup
{
   double   extPrice;
   double   freezeLevel;
   datetime freezeTime;
   int      nbEntrees;
};

struct FullState
{
   // 1. Polarity State
   int           polState;        // +1 Bullish, -1 Bearish, 0 Initial
   double        curExt;          // Highest high (Bull) or Lowest low (Bear)
   double        prevExt;         // Inherited SL from prior regime extreme
   
   // D2 Flags
   bool          d2_vu;
   bool          d2_profond;
   bool          d2_realigne;
   
   PolSetup      setupE1;
   PolSetup      setupD2;
   
   VirtualTrade  tradeE1;
   VirtualTrade  tradeD2;

   // 2. Alignment State
   int           aliRibbonState;  // +1 Green, -1 Red, 0 Orange
   int           aliArmState;     // 0 None, +1 Armed Buy, -1 Armed Sell
   double        aliExtPrice;
   double        aliFreezeLevel;
   datetime      aliFreezeTime;
   VirtualTrade  tradeALI;
};

FullState g_stateHistory[];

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
//| Graphic Helpers (Window 0 & Subwindow)                           |
//+------------------------------------------------------------------+
bool DrawSignal(string tag, datetime t, double price, int arrowCode, color c, string text, bool below, double curATR)
{
   if(curATR <= 0.0) curATR = _Point * 10;
   string arrowName = objPrefix + tag;
   string textName  = objPrefix + tag + "_T";

   ObjectDelete(0, arrowName);
   ObjectDelete(0, textName);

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

   if(InpPriceLabel)
   {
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
   }
   return true;
}

bool DrawPriceVLine(string tag, datetime t, color c)
{
   string name = objPrefix + tag;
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
      ObjectSetInteger(0, name, OBJPROP_COLOR, c); // Consistance couleur SL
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

void RenderStackedStatus(string line1, string line2, color c1, color c2)
{
   string name1 = objPrefix + "STATUS_L1";
   string name2 = objPrefix + "STATUS_L2";

   if(!InpShowStatusLines)
   {
      ObjectDelete(0, name1);
      ObjectDelete(0, name2);
      return;
   }

   int subwin = ChartWindowFind();
   if(subwin < 0) subwin = 1;

   int w1 = ObjectFind(0, name1);
   if(w1 >= 0 && w1 != subwin) ObjectDelete(0, name1);
   int w2 = ObjectFind(0, name2);
   if(w2 >= 0 && w2 != subwin) ObjectDelete(0, name2);

   // Truncate safely <= 63 chars
   string t1 = line1;
   if(StringLen(t1) > 63) t1 = StringSubstr(t1, 0, 63);
   string t2 = line2;
   if(StringLen(t2) > 63) t2 = StringSubstr(t2, 0, 63);

   if(ObjectFind(0, name1) < 0)
   {
      ObjectCreate(0, name1, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name1, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name1, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, name1, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name1, OBJPROP_YDISTANCE, 4);
      ObjectSetString(0,  name1, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, name1, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name1, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  name1, OBJPROP_TEXT, t1);
   ObjectSetInteger(0, name1, OBJPROP_FONTSIZE, InpStatusFontSize);
   ObjectSetInteger(0, name1, OBJPROP_COLOR, c1);

   if(ObjectFind(0, name2) < 0)
   {
      ObjectCreate(0, name2, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name2, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name2, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, name2, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name2, OBJPROP_YDISTANCE, 20);
      ObjectSetString(0,  name2, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(0, name2, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name2, OBJPROP_HIDDEN, true);
   }
   ObjectSetString(0,  name2, OBJPROP_TEXT, t2);
   ObjectSetInteger(0, name2, OBJPROP_FONTSIZE, InpStatusFontSize);
   ObjectSetInteger(0, name2, OBJPROP_COLOR, c2);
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

   objPrefix = StringFormat("PPA_%d_%d_%d_%d_", InpMA1, InpMA2, InpMA3, InpMA4);

   SetIndexBuffer(0, BufferPolLow,       INDICATOR_DATA);
   SetIndexBuffer(1, BufferPolHigh,      INDICATOR_DATA);
   SetIndexBuffer(2, BufferPolColor,     INDICATOR_COLOR_INDEX);
   SetIndexBuffer(3, BufferAliLow,       INDICATOR_DATA);
   SetIndexBuffer(4, BufferAliHigh,      INDICATOR_DATA);
   SetIndexBuffer(5, BufferAliColor,     INDICATOR_COLOR_INDEX);
   SetIndexBuffer(6, BufferCross1280,    INDICATOR_DATA);
   SetIndexBuffer(7, BufferContinuation, INDICATOR_DATA);
   SetIndexBuffer(8, BufferAliHold,      INDICATOR_CALCULATIONS);

   // Plot 1: Polarity Ribbon (1.1 -> 1.5)
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, clrCrimson);   // Bearish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, clrLimeGreen); // Bullish
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, clrDimGray);   // Undefined
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 2: Alignment Ribbon (0.0 -> 1.0)
   PlotIndexSetInteger(1, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 0, clrLimeGreen); // Bullish
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 1, clrCrimson);   // Bearish
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 2, clrOrange);    // Neutral
   PlotIndexSetDouble(1,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 3: 1280 Cross Alignment Marker
   PlotIndexSetInteger(2, PLOT_DRAW_TYPE, InpShowAlignMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(2, PLOT_ARROW, 117);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpColorCross);
   PlotIndexSetInteger(2, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(2,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Plot 4: Continuation Alignment Marker
   PlotIndexSetInteger(3, PLOT_DRAW_TYPE, InpShowAlignMarks ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(3, PLOT_ARROW, 159);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpColorCont);
   PlotIndexSetInteger(3, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(3,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, maxMA);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, maxMA);
   PlotIndexSetInteger(2, PLOT_DRAW_BEGIN, maxMA);
   PlotIndexSetInteger(3, PLOT_DRAW_BEGIN, maxMA);

   IndicatorSetInteger(INDICATOR_LEVELS, 0);

   string shortName = StringFormat("Paolo Polarity + Alignment (%d/%d/%d/%d)", InpMA1, InpMA2, InpMA3, InpMA4);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);

   PlotIndexSetString(0, PLOT_LABEL, isFrench ? "Ruban Polarité (3MM)" : "Polarity Ribbon (3MA)");
   PlotIndexSetString(1, PLOT_LABEL, isFrench ? "Ruban Alignement (4MM)" : "Alignment Ribbon (4MA)");
   PlotIndexSetString(2, PLOT_LABEL, isFrench ? "Alignement : croisement 1280" : "Alignment: 1280 cross");
   PlotIndexSetString(3, PLOT_LABEL, isFrench ? "Alignement : continuation" : "Alignment: continuation");

   h_fast   = iMA(_Symbol, _Period, InpFast,     0, InpMAMethod, InpPrice);
   h_sig    = iMA(_Symbol, _Period, InpSignal,   0, InpMAMethod, InpPrice);
   h_ma1    = iMA(_Symbol, _Period, InpMA1,      0, InpMAMethod, InpPrice);
   h_ma2    = iMA(_Symbol, _Period, InpMA2,      0, InpMAMethod, InpPrice);
   h_ma3    = iMA(_Symbol, _Period, InpMA3,      0, InpMAMethod, InpPrice);
   h_ma4    = iMA(_Symbol, _Period, InpMA4,      0, InpMAMethod, InpPrice);
   h_filt   = iMA(_Symbol, _Period, InpFilterMA, 0, InpMAMethod, InpPrice);
   h_atr    = iATR(_Symbol, _Period, 14);

   if(h_fast == INVALID_HANDLE || h_sig == INVALID_HANDLE || h_ma1 == INVALID_HANDLE || 
      h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || h_ma4 == INVALID_HANDLE || 
      h_filt == INVALID_HANDLE || h_atr == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur initialisation handles MA." : "Failed to initialize MA handles.");
      return INIT_FAILED;
   }

   hybridNeeded = (InpFilterSource == FILTSRC_HYBRID || InpFilterSourceALI == FILTSRC_HYBRID);
   if(hybridNeeded)
   {
      h_mid = iMA(_Symbol, _Period, InpCloudMA, 0, InpMAMethod, InpPrice);
      if(h_mid == INVALID_HANDLE) return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_fast);
   IndicatorRelease(h_sig);
   IndicatorRelease(h_ma1);
   IndicatorRelease(h_ma2);
   IndicatorRelease(h_ma3);
   IndicatorRelease(h_ma4);
   IndicatorRelease(h_filt);
   if(h_mid != INVALID_HANDLE) IndicatorRelease(h_mid);
   IndicatorRelease(h_atr);
   ObjectsDeleteAll(0, objPrefix);
}

//--- Sens autorisés par le filtre MM81920 selon la source choisie
void SetDirFilter(const ENUM_FILTER_SRC src, const double v4, const double cl, const double fV,
                  const bool hybOK, const bool inCloud, const bool hBuy, const bool hSell,
                  bool &okBuy, bool &okSell)
{
   if(src == FILTSRC_HYBRID)
   {
      if(!hybOK)  { okBuy = false; okSell = false; return; }
      if(inCloud) { okBuy = hBuy;  okSell = hSell; return; }
      okBuy = (v4 > fV); okSell = (v4 < fV);
      return;
   }
   double s = (src == FILTSRC_PRICE) ? cl : v4;
   okBuy  = (s > fV);
   okSell = (s < fV);
}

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

   if(BarsCalculated(h_fast) < rates_total || BarsCalculated(h_sig) < rates_total ||
      BarsCalculated(h_ma1) < rates_total || BarsCalculated(h_ma2) < rates_total ||
      BarsCalculated(h_ma3) < rates_total || BarsCalculated(h_ma4) < rates_total ||
      BarsCalculated(h_atr) < rates_total)
      return 0;

   bool filterActivePOL = (InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1));
   bool filterActiveALI = (InpFilterModeALI == FILTER_ON || (InpFilterModeALI == FILTER_AUTO && _Period == PERIOD_M1));
   bool filterActive    = (filterActivePOL || filterActiveALI);

   if(filterActive && BarsCalculated(h_filt) < rates_total)
      return 0;

   if(filterActive && hybridNeeded && BarsCalculated(h_mid) < rates_total)
      return 0;

   if(firstRun)
   {
      if(rates_total > 2) lastAlertTime = time[rates_total - 2];
      firstRun = false;
   }

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   int to_copy = (prev_calculated == 0) ? rates_total : (rates_total - start + 2);
   if(to_copy > rates_total) to_copy = rates_total;

   double mF[], mS[], a1[], a2[], a3[], a4[], mFilt[], atr[];
   ArraySetAsSeries(mF, false);
   ArraySetAsSeries(mS, false);
   ArraySetAsSeries(a1, false);
   ArraySetAsSeries(a2, false);
   ArraySetAsSeries(a3, false);
   ArraySetAsSeries(a4, false);
   ArraySetAsSeries(mFilt, false);
   ArraySetAsSeries(atr, false);

   if(CopyBuffer(h_fast,   0, 0, to_copy, mF) != to_copy) return 0;
   if(CopyBuffer(h_sig,    0, 0, to_copy, mS) != to_copy) return 0;
   if(CopyBuffer(h_ma1,    0, 0, to_copy, a1) != to_copy) return 0;
   if(CopyBuffer(h_ma2,    0, 0, to_copy, a2) != to_copy) return 0;
   if(CopyBuffer(h_ma3,    0, 0, to_copy, a3) != to_copy) return 0;
   if(CopyBuffer(h_ma4,    0, 0, to_copy, a4) != to_copy) return 0;
   if(CopyBuffer(h_atr,    0, 0, to_copy, atr) != to_copy) return 0;
   if(filterActive && CopyBuffer(h_filt, 0, 0, to_copy, mFilt) != to_copy) return 0;

   double mMid[], a4x[];
   ArraySetAsSeries(mMid, false);
   ArraySetAsSeries(a4x, false);
   int base_x = 0;
   if(filterActive && hybridNeeded)
   {
      if(CopyBuffer(h_mid, 0, 0, to_copy, mMid) != to_copy) return 0;
      int ext = MathMin(rates_total, to_copy + InpHybridSlope);
      if(CopyBuffer(h_ma4, 0, 0, ext, a4x) != ext) return 0;
      base_x = rates_total - ext;
   }

   int base_idx = rates_total - to_copy;

   if(ArraySize(g_stateHistory) < rates_total)
      ArrayResize(g_stateHistory, rates_total + 500);

   bool lastPolFilterOK = true;
   bool lastAliFilterOK = true;

   for(int i = start; i < rates_total; i++)
   {
      BufferCross1280[i]    = EMPTY_VALUE;
      BufferContinuation[i] = EMPTY_VALUE;
      datetime cTime = time[i];

      // Clean intrabar temporary objects on current bar
      if(prev_calculated > 0)
      {
         string tStr = IntegerToString((long)cTime);
         string prefixes[3] = {"P1_", "P2_", "AL_"};
         for(int p=0; p<3; p++)
         {
            string pr = objPrefix + prefixes[p];
            if(ObjectFind(0, pr + "E_" + tStr) >= 0)        { ObjectDelete(0, pr + "E_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "E_" + tStr + "_T") >= 0)   { ObjectDelete(0, pr + "E_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "IGN_" + tStr) >= 0)      { ObjectDelete(0, pr + "IGN_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "IGN_" + tStr + "_T") >= 0) { ObjectDelete(0, pr + "IGN_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "X_" + tStr) >= 0)        { ObjectDelete(0, pr + "X_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "X_" + tStr + "_T") >= 0)   { ObjectDelete(0, pr + "X_" + tStr + "_T"); objChanged = true; }
            if(ObjectFind(0, pr + "V_" + tStr) >= 0)        { ObjectDelete(0, pr + "V_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "SL_" + tStr) >= 0)       { ObjectDelete(0, pr + "SL_" + tStr); objChanged = true; }
            if(ObjectFind(0, pr + "SL_TXT_" + tStr) >= 0)   { ObjectDelete(0, pr + "SL_TXT_" + tStr); objChanged = true; }
         }
      }

      if(i < maxMA - 1)
      {
         BufferPolLow[i]    = EMPTY_VALUE;
         BufferPolHigh[i]   = EMPTY_VALUE;
         BufferPolColor[i]  = 2;
         BufferAliLow[i]    = EMPTY_VALUE;
         BufferAliHigh[i]   = EMPTY_VALUE;
         BufferAliColor[i]  = 2;
         BufferAliHold[i]   = 0.0;
         FullState emp; ZeroMemory(emp);
         g_stateHistory[i] = emp;
         continue;
      }

      int k = i - base_idx;
      double cOpen  = open[i];
      double cHigh  = high[i];
      double cLow   = low[i];
      double cClose = close[i];
      double curATR = atr[k];
      if(curATR <= 0.0) curATR = _Point * 10;

      double maFastVal = mF[k];
      double maSigVal  = mS[k];
      double val1      = a1[k];
      double val2      = a2[k];
      double val3      = a3[k];
      double val4      = a4[k];
      bool fBuyPOL = true, fSellPOL = true, fBuyALI = true, fSellALI = true;
      if(filterActive && i >= InpFilterMA - 1)
      {
         double fV = mFilt[k];
         if(fV > 0.0 && fV != EMPTY_VALUE)
         {
            bool hybOK = false, inCloud = false, hBuy = false, hSell = false;
            if(hybridNeeded)
            {
               double mid = mMid[k];
               int kx = i - base_x;
               if(mid > 0.0 && mid != EMPTY_VALUE && kx - InpHybridSlope >= 0 && i >= InpCloudMA - 1)
               {
                  double cLo = MathMin(mid, fV), cHi = MathMax(mid, fV);
                  inCloud = (val4 > cLo && val4 < cHi);
                  double slope = a4x[kx] - a4x[kx - InpHybridSlope];
                  hBuy  = (cClose > val4 && val3 > val4 && slope > 0.0);
                  hSell = (cClose < val4 && val3 < val4 && slope < 0.0);
                  hybOK = true;
               }
            }
            SetDirFilter(InpFilterSource,    val4, cClose, fV, hybOK, inCloud, hBuy, hSell, fBuyPOL, fSellPOL);
            SetDirFilter(InpFilterSourceALI, val4, cClose, fV, hybOK, inCloud, hBuy, hSell, fBuyALI, fSellALI);
         }
      }

      // Retrieve state from prior closed bar
      FullState st = (i > 0) ? g_stateHistory[i - 1] : g_stateHistory[0];
      st.tradeE1.exitReason = 0;
      st.tradeD2.exitReason = 0;
      st.tradeALI.exitReason = 0;

      // ==============================================================
      // 1. SYSTÈME POLARITÉ (3 MOYENNES : MA2, MA3, MA4)
      // ==============================================================
      double polTop = MathMax(val2, MathMax(val3, val4));
      double polBot = MathMin(val2, MathMin(val3, val4));

      int prevPol = st.polState;
      if(maSigVal > polTop)       st.polState = 1;  // Bullish Polarity
      else if(maSigVal < polBot)  st.polState = -1; // Bearish Polarity

      // Polarity Flip Trigger
      if(prevPol == 0 && st.polState != 0)
      {
         st.curExt = (st.polState == 1) ? cHigh : cLow;
         st.prevExt = 0.0; // No trade until first complete flip
         st.d2_vu = false; st.d2_profond = false; st.d2_realigne = false;
         ZeroMemory(st.setupE1); ZeroMemory(st.setupD2);
      }
      else if(st.polState != prevPol && prevPol != 0)
      {
         // Close open polarity trades on flip
         datetime exitT = cTime;
         if(st.tradeE1.active)
         {
            color cPol1 = (st.tradeE1.tradeDir == 1) ? InpColorPol1Buy : InpColorPol1Sell; // Point 5
            DrawHLineSegment("P1_SL_" + IntegerToString((long)st.tradeE1.entryTime), st.tradeE1.entryTime, exitT, st.tradeE1.slPrice, cPol1, STYLE_SOLID, 2, "SL POL1");
            double rRes = (cClose - st.tradeE1.entryPrice) * (double)st.tradeE1.tradeDir / st.tradeE1.initialRisk;
            string sign = (rRes > 0.0) ? "+" : "";
            DrawSignal("P1_X_" + IntegerToString((long)exitT), exitT, cClose, 251, clrDarkOrange, StringFormat("POL1 %s%.1fR", sign, rRes), (st.tradeE1.tradeDir == 1), curATR);
            st.tradeE1.active = false;
            st.tradeE1.exitReason = 2; // Point 4: Polarity change
            st.tradeE1.exitR = rRes;
            objChanged = true;
         }
         if(st.tradeD2.active)
         {
            color cPol2 = (st.tradeD2.tradeDir == 1) ? InpColorPol2Buy : InpColorPol2Sell; // Point 5
            DrawHLineSegment("P2_SL_" + IntegerToString((long)st.tradeD2.entryTime), st.tradeD2.entryTime, exitT, st.tradeD2.slPrice, cPol2, STYLE_SOLID, 2, "SL POL2");
            double rRes = (cClose - st.tradeD2.entryPrice) * (double)st.tradeD2.tradeDir / st.tradeD2.initialRisk;
            string sign = (rRes > 0.0) ? "+" : "";
            DrawSignal("P2_X_" + IntegerToString((long)exitT), exitT, cClose, 251, clrDarkOrange, StringFormat("POL2 %s%.1fR", sign, rRes), (st.tradeD2.tradeDir == 1), curATR);
            st.tradeD2.active = false;
            st.tradeD2.exitReason = 2; // Point 4: Polarity change
            st.tradeD2.exitR = rRes;
            objChanged = true;
         }

         st.prevExt = st.curExt; // Inherited fixed stop loss
         st.curExt  = (st.polState == 1) ? cHigh : cLow;

         // Reset setups & flags
         ZeroMemory(st.setupE1);
         ZeroMemory(st.setupD2);
         st.setupE1.extPrice = (st.polState == 1) ? cHigh : cLow;
         st.setupD2.extPrice = (st.polState == 1) ? cHigh : cLow;
         st.d2_vu = false; st.d2_profond = false; st.d2_realigne = false;
      }
      else
      {
         if(st.polState == 1)      st.curExt = MathMax(st.curExt, cHigh);
         else if(st.polState == -1) st.curExt = MathMin(st.curExt, cLow);
      }

      // Display Polarity Ribbon (1.1 -> 1.5)
      BufferPolLow[i]  = 1.1;
      BufferPolHigh[i] = 1.5;
      BufferPolColor[i] = (st.polState == 1) ? 1 : (st.polState == -1 ? 0 : 2);

      // Check MM81920 Filter (Polarity)
      bool polFilterOK = true;
      if(filterActivePOL)
      {
         double fVal = mFilt[k];
         if(i < InpFilterMA - 1 || fVal <= 0.0 || fVal == EMPTY_VALUE)
            polFilterOK = false;
         else
         {
            if(st.polState == 1 && !fBuyPOL) polFilterOK = false;
            if(st.polState == -1 && !fSellPOL) polFilterOK = false;
         }
      }

      // D2 Flags Tracking
      bool strictAlign = (st.polState == 1) ? (val1 > val2 && val2 > val3 && val3 > val4)
                                           : (val1 < val2 && val2 < val3 && val3 < val4);
      bool deepPullback = (st.polState == 1) ? (val1 < val3 && val2 < val3)
                                             : (val1 > val3 && val2 > val3);

      if(strictAlign && !st.d2_profond) st.d2_vu = true;
      if(st.d2_vu && deepPullback)      { st.d2_profond = true; st.d2_realigne = false; }
      if(st.d2_profond && strictAlign)  st.d2_realigne = true;

      // ==============================================================
      // CORRECTION 1 : CHECK SL HITS AVANT LES ENTREES (E1 & D2)
      // ==============================================================
      if(st.tradeE1.active && cTime > st.tradeE1.entryTime)
      {
         color cPol1 = (st.tradeE1.tradeDir == 1) ? InpColorPol1Buy : InpColorPol1Sell; // Point 5
         string slTag = "P1_SL_" + IntegerToString((long)st.tradeE1.entryTime);
         DrawHLineSegment(slTag, st.tradeE1.entryTime, cTime, st.tradeE1.slPrice, cPol1, STYLE_SOLID, 2, "SL POL1");

         bool slHit = (st.tradeE1.tradeDir == 1) ? (cLow <= st.tradeE1.slPrice) : (cHigh >= st.tradeE1.slPrice);
         if(slHit)
         {
            double exitP = (st.tradeE1.tradeDir == 1) ? MathMin(cOpen, st.tradeE1.slPrice) : MathMax(cOpen, st.tradeE1.slPrice);
            DrawSignal("P1_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, "POL1 Stop -1.0R", (st.tradeE1.tradeDir == 1), curATR);
            st.tradeE1.active = false;
            st.tradeE1.exitReason = 1; // Point 4: SL Hit
            st.tradeE1.exitR = -1.0;
            objChanged = true;
         }
      }

      if(st.tradeD2.active && cTime > st.tradeD2.entryTime)
      {
         color cPol2 = (st.tradeD2.tradeDir == 1) ? InpColorPol2Buy : InpColorPol2Sell; // Point 5
         string slTag = "P2_SL_" + IntegerToString((long)st.tradeD2.entryTime);
         DrawHLineSegment(slTag, st.tradeD2.entryTime, cTime, st.tradeD2.slPrice, cPol2, STYLE_SOLID, 2, "SL POL2");

         bool slHit = (st.tradeD2.tradeDir == 1) ? (cLow <= st.tradeD2.slPrice) : (cHigh >= st.tradeD2.slPrice);
         if(slHit)
         {
            double exitP = (st.tradeD2.tradeDir == 1) ? MathMin(cOpen, st.tradeD2.slPrice) : MathMax(cOpen, st.tradeD2.slPrice);
            DrawSignal("P2_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, "POL2 Stop -1.0R", (st.tradeD2.tradeDir == 1), curATR);
            st.tradeD2.active = false;
            st.tradeD2.exitReason = 1; // Point 4: SL Hit
            st.tradeD2.exitR = -1.0;
            objChanged = true;
         }
      }

      // Mechanics for E1 and D2
      bool au_dessus = (st.polState == 1) ? (maFastVal > polTop && maSigVal > polTop)
                                          : (maFastVal < polBot && maSigVal < polBot);

      // --- Process E1 Pullback & Entry ---
      if(!au_dessus)
      {
         st.setupE1.freezeLevel = 0.0;
         st.setupE1.extPrice    = (st.polState == 1) ? cHigh : cLow;
         DeleteHLineSegment("P1_LVL_WAIT");
      }
      else
      {
         if(st.polState == 1)
         {
            if(maFastVal > maSigVal && st.setupE1.freezeLevel == 0.0) st.setupE1.extPrice = MathMax(st.setupE1.extPrice, cHigh);
            else if(maFastVal <= maSigVal && st.setupE1.freezeLevel == 0.0) { st.setupE1.freezeLevel = st.setupE1.extPrice; st.setupE1.freezeTime = cTime; }
         }
         else
         {
            if(maFastVal < maSigVal && st.setupE1.freezeLevel == 0.0) st.setupE1.extPrice = (st.setupE1.extPrice == 0.0) ? cLow : MathMin(st.setupE1.extPrice, cLow);
            else if(maFastVal >= maSigVal && st.setupE1.freezeLevel == 0.0) { st.setupE1.freezeLevel = st.setupE1.extPrice; st.setupE1.freezeTime = cTime; }
         }

         // E1 Entry Trigger
         if(InpShowPOL && InpEnableEntry1 && st.setupE1.freezeLevel > 0.0 && !st.tradeE1.active && st.setupE1.nbEntrees < 2 && polFilterOK && st.prevExt > 0.0)
         {
            bool dirAllowed = (InpDirectionPOL == DIR_BOTH) || (InpDirectionPOL == DIR_BUY_ONLY && st.polState == 1) || (InpDirectionPOL == DIR_SELL_ONLY && st.polState == -1);
            if(dirAllowed)
            {
               double stopSL = st.prevExt;
               bool trigger = (st.polState == 1) ? (cHigh > st.setupE1.freezeLevel) : (cLow < st.setupE1.freezeLevel);

               if(trigger)
               {
                  double entryP = (st.polState == 1) ? MathMax(cOpen, st.setupE1.freezeLevel) : MathMin(cOpen, st.setupE1.freezeLevel);
                  double slDist = MathAbs(entryP - stopSL);

                  if(slDist > 0 && (slDist / entryP) >= (InpMinSLPercent / 100.0) && ((st.polState == 1 && stopSL < entryP) || (st.polState == -1 && stopSL > entryP)))
                  {
                     st.tradeE1.active      = true;
                     st.tradeE1.tradeDir    = st.polState;
                     st.tradeE1.entryTime   = cTime;
                     st.tradeE1.entryPrice  = entryP;
                     st.tradeE1.slPrice     = stopSL;
                     st.tradeE1.initialRisk = slDist;
                     st.setupE1.nbEntrees++;

                     color cPol = (st.polState == 1) ? InpColorPol1Buy : InpColorPol1Sell;
                     int aCode  = (st.polState == 1) ? 233 : 234;
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P1_E_" + IntegerToString((long)cTime), cTime, markP, aCode, cPol, "POL1 " + (st.polState==1?"Achat ":"Vente ") + DoubleToString(entryP, _Digits), (st.polState == 1), curATR);

                     string slTag = "P1_SL_" + IntegerToString((long)cTime);
                     DrawHLineSegment(slTag, cTime, cTime, stopSL, cPol, STYLE_SOLID, 2, "SL POL1");
                     DrawCustomText("P1_SL_TXT_" + IntegerToString((long)cTime), cTime, stopSL, "POL1 SL " + DoubleToString(stopSL, _Digits), cPol, (st.polState==1?ANCHOR_LEFT_LOWER:ANCHOR_LEFT_UPPER));

                     DeleteHLineSegment("P1_LVL_WAIT");
                     objChanged = true;
                  }
                  else
                  {
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P1_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "POL1 Ignoré", (st.polState == 1), curATR);
                     DeleteHLineSegment("P1_LVL_WAIT");
                     objChanged = true;
                  }
                  // CORRECTION 2 : Reset extPrice après tentative E1
                  st.setupE1.freezeLevel = 0.0;
                  st.setupE1.extPrice    = (st.polState == 1) ? cHigh : cLow;
               }
               else
               {
                  color cPol = (st.polState == 1) ? InpColorPol1Buy : InpColorPol1Sell;
                  DrawHLineSegment("P1_LVL_WAIT", st.setupE1.freezeTime, cTime, st.setupE1.freezeLevel, cPol, STYLE_DOT, 1, "POL1 Entrée si cassure: " + DoubleToString(st.setupE1.freezeLevel, _Digits));
               }
            }
         }
      }

      // --- Process D2 Pullback & Entry ---
      if(!au_dessus)
      {
         st.setupD2.freezeLevel = 0.0;
         st.setupD2.extPrice    = (st.polState == 1) ? cHigh : cLow;
         DeleteHLineSegment("P2_LVL_WAIT");
      }
      else
      {
         if(st.polState == 1)
         {
            if(maFastVal > maSigVal && st.setupD2.freezeLevel == 0.0) st.setupD2.extPrice = MathMax(st.setupD2.extPrice, cHigh);
            else if(maFastVal <= maSigVal && st.setupD2.freezeLevel == 0.0) { st.setupD2.freezeLevel = st.setupD2.extPrice; st.setupD2.freezeTime = cTime; }
         }
         else
         {
            if(maFastVal < maSigVal && st.setupD2.freezeLevel == 0.0) st.setupD2.extPrice = (st.setupD2.extPrice == 0.0) ? cLow : MathMin(st.setupD2.extPrice, cLow);
            else if(maFastVal >= maSigVal && st.setupD2.freezeLevel == 0.0) { st.setupD2.freezeLevel = st.setupD2.extPrice; st.setupD2.freezeTime = cTime; }
         }

         // CORRECTION 3 : Condition st.prevExt > 0.0 ajoutée à D2
         if(InpShowPOL && InpEnableD2 && st.setupD2.freezeLevel > 0.0 && !st.tradeD2.active && st.setupD2.nbEntrees < 2 && polFilterOK && st.prevExt > 0.0 && st.d2_profond && st.d2_realigne)
         {
            bool dirAllowed = (InpDirectionPOL == DIR_BOTH) || (InpDirectionPOL == DIR_BUY_ONLY && st.polState == 1) || (InpDirectionPOL == DIR_SELL_ONLY && st.polState == -1);
            if(dirAllowed)
            {
               double stopSL = (val3 + val4) / 2.0; // Midpoint MA3 / MA4
               bool trigger = (st.polState == 1) ? (cHigh > st.setupD2.freezeLevel) : (cLow < st.setupD2.freezeLevel);

               if(trigger)
               {
                  double entryP = (st.polState == 1) ? MathMax(cOpen, st.setupD2.freezeLevel) : MathMin(cOpen, st.setupD2.freezeLevel);
                  double slDist = MathAbs(entryP - stopSL);

                  if(slDist > 0 && (slDist / entryP) >= (InpMinSLPercent / 100.0) && ((st.polState == 1 && stopSL < entryP) || (st.polState == -1 && stopSL > entryP)))
                  {
                     st.tradeD2.active      = true;
                     st.tradeD2.tradeDir    = st.polState;
                     st.tradeD2.entryTime   = cTime;
                     st.tradeD2.entryPrice  = entryP;
                     st.tradeD2.slPrice     = stopSL;
                     st.tradeD2.initialRisk = slDist;
                     st.setupD2.nbEntrees++;

                     // Reset D2 condition flags for subsequent re-entry
                     st.d2_profond  = false;
                     st.d2_realigne = false;

                     color cPol2 = (st.polState == 1) ? InpColorPol2Buy : InpColorPol2Sell;
                     int aCode   = 221; // Diamond marker
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P2_E_" + IntegerToString((long)cTime), cTime, markP, aCode, cPol2, "POL2 " + (st.polState==1?"Achat ":"Vente ") + DoubleToString(entryP, _Digits), (st.polState == 1), curATR);

                     string slTag = "P2_SL_" + IntegerToString((long)cTime);
                     DrawHLineSegment(slTag, cTime, cTime, stopSL, cPol2, STYLE_SOLID, 2, "SL POL2");
                     DrawCustomText("P2_SL_TXT_" + IntegerToString((long)cTime), cTime, stopSL, "POL2 SL " + DoubleToString(stopSL, _Digits), cPol2, (st.polState==1?ANCHOR_LEFT_LOWER:ANCHOR_LEFT_UPPER));

                     DeleteHLineSegment("P2_LVL_WAIT");
                     objChanged = true;
                  }
                  else
                  {
                     double markP = (st.polState == 1) ? (cLow - InpPriceMarkOffsetATR * curATR) : (cHigh + InpPriceMarkOffsetATR * curATR);
                     DrawSignal("P2_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "POL2 Ignoré", (st.polState == 1), curATR);
                     DeleteHLineSegment("P2_LVL_WAIT");
                     objChanged = true;
                  }
                  // CORRECTION 2 : Reset extPrice après tentative D2
                  st.setupD2.freezeLevel = 0.0;
                  st.setupD2.extPrice    = (st.polState == 1) ? cHigh : cLow;
               }
               else
               {
                  color cPol2 = (st.polState == 1) ? InpColorPol2Buy : InpColorPol2Sell;
                  DrawHLineSegment("P2_LVL_WAIT", st.setupD2.freezeTime, cTime, st.setupD2.freezeLevel, cPol2, STYLE_DOT, 1, "POL2 Entrée si cassure: " + DoubleToString(st.setupD2.freezeLevel, _Digits));
               }
            }
         }
      }

      // ==============================================================
      // 2. SYSTÈME ALIGNEMENT (4 MOYENNES : 80 / 320 / 1280 / 5120)
      // ==============================================================
      int prevAliHold = st.aliRibbonState;
      int aliHoldSt   = prevAliHold;

      // Exit from green or red
      if(aliHoldSt == 1 && ((val1 < val3 && val2 < val3) || val3 < val4)) aliHoldSt = 0;
      else if(aliHoldSt == -1 && ((val1 > val3 && val2 > val3) || val3 > val4)) aliHoldSt = 0;

      bool aliStrictBull = (val1 > val2 && val2 > val3 && val3 > val4);
      bool aliStrictBear = (val1 < val2 && val2 < val3 && val3 < val4);

      if(aliHoldSt == 0)
      {
         if(aliStrictBull) aliHoldSt = 1;
         else if(aliStrictBear) aliHoldSt = -1;
      }

      st.aliRibbonState = aliHoldSt;
      BufferAliHold[i]  = (double)aliHoldSt;
      BufferAliLow[i]   = 0.0;
      BufferAliHigh[i]  = 1.0;
      BufferAliColor[i] = (aliHoldSt == 1) ? 0 : (aliHoldSt == -1 ? 1 : 2);

      // Alignment Markers
      int k_prev = (i > 0) ? (i - 1 - base_idx) : 0;
      if(k_prev < 0) k_prev = 0;
      double val1_p = a1[k_prev]; double val2_p = a2[k_prev]; double val3_p = a3[k_prev]; double val4_p = a4[k_prev];
      bool prevAliBull = (val1_p > val2_p && val2_p > val3_p && val3_p > val4_p);
      bool prevAliBear = (val1_p < val2_p && val2_p < val3_p && val3_p < val4_p);
      bool isNewAliBull = (aliStrictBull && !prevAliBull);
      bool isNewAliBear = (aliStrictBear && !prevAliBear);

      if(InpShowAlignMarks)
      {
         bool isAliStart = (aliHoldSt != prevAliHold && (aliHoldSt == 1 || aliHoldSt == -1));
         if(isAliStart)
         {
            bool isCross = (aliHoldSt == 1) ? (val3_p <= val4_p) : (val3_p >= val4_p);
            if(isCross) BufferCross1280[i] = 1.05;
            else        BufferContinuation[i] = 1.05;
         }
      }

      // Alignment Virtual Trade Engine
      if(InpShowALI)
      {
         bool dirAllowed = (InpDirectionALI == DIR_BOTH) || (InpDirectionALI == DIR_BUY_ONLY && aliHoldSt == 1) || (InpDirectionALI == DIR_SELL_ONLY && aliHoldSt == -1);

         if(!st.tradeALI.active)
         {
            if(isNewAliBull && st.aliArmState == 0 && dirAllowed)
            {
               st.aliArmState    = 1;
               st.aliExtPrice    = cHigh;
               st.aliFreezeLevel = 0.0;
            }
            else if(isNewAliBear && st.aliArmState == 0 && dirAllowed)
            {
               st.aliArmState    = -1;
               st.aliExtPrice    = cLow;
               st.aliFreezeLevel = 0.0;
            }

            // Cancellation
            if(st.aliArmState == 1 && !aliStrictBull) { st.aliArmState = 0; st.aliFreezeLevel = 0.0; DeleteHLineSegment("AL_LVL_WAIT"); }
            if(st.aliArmState == -1 && !aliStrictBear) { st.aliArmState = 0; st.aliFreezeLevel = 0.0; DeleteHLineSegment("AL_LVL_WAIT"); }

            // Pullback
            if(st.aliArmState == 1)
            {
               if(maFastVal > maSigVal && st.aliFreezeLevel == 0.0) st.aliExtPrice = MathMax(st.aliExtPrice, cHigh);
               else if(maFastVal <= maSigVal && st.aliFreezeLevel == 0.0) { st.aliFreezeLevel = st.aliExtPrice; st.aliFreezeTime = cTime; }

               if(st.aliFreezeLevel > 0.0)
               {
                  double plannedSL = (val3 + val4) / 2.0;
                  if(cHigh > st.aliFreezeLevel)
                  {
                     bool passFilt = true;
                     if(filterActiveALI)
                     {
                        double fVal = mFilt[k];
                        if(i < InpFilterMA - 1 || fVal <= 0.0 || fVal == EMPTY_VALUE || !fBuyALI)
                           passFilt = false;
                     }

                     if(!passFilt)
                     {
                        double markP = cLow - InpPriceMarkOffsetATR * curATR;
                        DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "ALI Filtré 81920", true, curATR);
                        DeleteHLineSegment("AL_LVL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        double entryP = MathMax(cOpen, st.aliFreezeLevel);
                        double slDist = entryP - plannedSL;
                        if(plannedSL < entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                        {
                           st.tradeALI.active      = true;
                           st.tradeALI.tradeDir    = 1;
                           st.tradeALI.entryTime   = cTime;
                           st.tradeALI.entryPrice  = entryP;
                           st.tradeALI.slPrice     = plannedSL;
                           st.tradeALI.initialRisk = slDist;

                           color cAli = InpColorAliBuy; // Point 5
                           double markP = cLow - InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_E_" + IntegerToString((long)cTime), cTime, markP, 233, cAli, "ALI Achat " + DoubleToString(entryP, _Digits), true, curATR);

                           string slTag = "AL_SL_" + IntegerToString((long)cTime);
                           DrawHLineSegment(slTag, cTime, cTime, plannedSL, cAli, STYLE_SOLID, 2, "SL ALI");
                           DrawCustomText("AL_SL_TXT_" + IntegerToString((long)cTime), cTime, plannedSL, "ALI SL " + DoubleToString(plannedSL, _Digits), cAli, ANCHOR_LEFT_LOWER);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                        else
                        {
                           double markP = cLow - InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "ALI Ignoré", true, curATR);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                     }
                     st.aliArmState = 0; st.aliFreezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("AL_LVL_WAIT", st.aliFreezeTime, cTime, st.aliFreezeLevel, InpColorAliBuy, STYLE_DOT, 1, "ALI Entrée si cassure: " + DoubleToString(st.aliFreezeLevel, _Digits));
                  }
               }
            }
            else if(st.aliArmState == -1)
            {
               if(maFastVal < maSigVal && st.aliFreezeLevel == 0.0) st.aliExtPrice = (st.aliExtPrice == 0.0) ? cLow : MathMin(st.aliExtPrice, cLow);
               else if(maFastVal >= maSigVal && st.aliFreezeLevel == 0.0) { st.aliFreezeLevel = st.aliExtPrice; st.aliFreezeTime = cTime; }

               if(st.aliFreezeLevel > 0.0)
               {
                  double plannedSL = (val3 + val4) / 2.0;
                  if(cLow < st.aliFreezeLevel)
                  {
                     bool passFilt = true;
                     if(filterActiveALI)
                     {
                        double fVal = mFilt[k];
                        if(i < InpFilterMA - 1 || fVal <= 0.0 || fVal == EMPTY_VALUE || !fSellALI)
                           passFilt = false;
                     }

                     if(!passFilt)
                     {
                        double markP = cHigh + InpPriceMarkOffsetATR * curATR;
                        DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "ALI Filtré 81920", false, curATR);
                        DeleteHLineSegment("AL_LVL_WAIT");
                        objChanged = true;
                     }
                     else
                     {
                        double entryP = MathMin(cOpen, st.aliFreezeLevel);
                        double slDist = plannedSL - entryP;
                        if(plannedSL > entryP && (slDist / entryP) >= (InpMinSLPercent / 100.0))
                        {
                           st.tradeALI.active      = true;
                           st.tradeALI.tradeDir    = -1;
                           st.tradeALI.entryTime   = cTime;
                           st.tradeALI.entryPrice  = entryP;
                           st.tradeALI.slPrice     = plannedSL;
                           st.tradeALI.initialRisk = slDist;

                           color cAli = InpColorAliSell; // Point 5
                           double markP = cHigh + InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_E_" + IntegerToString((long)cTime), cTime, markP, 234, cAli, "ALI Vente " + DoubleToString(entryP, _Digits), false, curATR);

                           string slTag = "AL_SL_" + IntegerToString((long)cTime);
                           DrawHLineSegment(slTag, cTime, cTime, plannedSL, cAli, STYLE_SOLID, 2, "SL ALI");
                           DrawCustomText("AL_SL_TXT_" + IntegerToString((long)cTime), cTime, plannedSL, "ALI SL " + DoubleToString(plannedSL, _Digits), cAli, ANCHOR_LEFT_UPPER);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                        else
                        {
                           double markP = cHigh + InpPriceMarkOffsetATR * curATR;
                           DrawSignal("AL_IGN_" + IntegerToString((long)cTime), cTime, markP, 251, clrGray, "ALI Ignoré", false, curATR);
                           DeleteHLineSegment("AL_LVL_WAIT");
                           objChanged = true;
                        }
                     }
                     st.aliArmState = 0; st.aliFreezeLevel = 0.0;
                  }
                  else
                  {
                     DrawHLineSegment("AL_LVL_WAIT", st.aliFreezeTime, cTime, st.aliFreezeLevel, InpColorAliSell, STYLE_DOT, 1, "ALI Entrée si cassure: " + DoubleToString(st.aliFreezeLevel, _Digits));
                  }
               }
            }
         }
         else // Trade ALI active
         {
            // CORRECTION 5 : Couleur constante SL ALI
            color cAli = (st.tradeALI.tradeDir == 1) ? InpColorAliBuy : InpColorAliSell;
            string slTag = "AL_SL_" + IntegerToString((long)st.tradeALI.entryTime);
            DrawHLineSegment(slTag, st.tradeALI.entryTime, cTime, st.tradeALI.slPrice, cAli, STYLE_SOLID, 2, "SL ALI");

            bool slHit = (cTime > st.tradeALI.entryTime) ? ((st.tradeALI.tradeDir == 1) ? (cLow <= st.tradeALI.slPrice) : (cHigh >= st.tradeALI.slPrice)) : false;
            bool ribbonExit = (st.tradeALI.tradeDir == 1) ? (aliHoldSt <= 0) : (aliHoldSt >= 0);

            if(slHit)
            {
               double exitP = (st.tradeALI.tradeDir == 1) ? MathMin(cOpen, st.tradeALI.slPrice) : MathMax(cOpen, st.tradeALI.slPrice);
               DrawSignal("AL_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrRed, "ALI Stop -1.0R", (st.tradeALI.tradeDir == 1), curATR);
               st.tradeALI.active = false;
               st.tradeALI.exitReason = 1; // SL
               st.tradeALI.exitR = -1.0;
               objChanged = true;
            }
            else if(ribbonExit)
            {
               double exitP = cClose;
               double rRes  = (exitP - st.tradeALI.entryPrice) * (double)st.tradeALI.tradeDir / st.tradeALI.initialRisk;
               string sign  = (rRes > 0.0) ? "+" : "";
               DrawSignal("AL_X_" + IntegerToString((long)cTime), cTime, exitP, 251, clrOrange, StringFormat("ALI %s%.1fR", sign, rRes), (st.tradeALI.tradeDir == 1), curATR);
               st.tradeALI.active = false;
               
               // Distinction de cause : pullback profond vs croisement 1280-5120
               bool deepCross = (val3 < val4 && st.tradeALI.tradeDir == 1) || (val3 > val4 && st.tradeALI.tradeDir == -1);
               st.tradeALI.exitReason = deepCross ? 4 : 3;
               st.tradeALI.exitR = rRes;
               objChanged = true;
            }
         }
      }

      // Evaluation aliFilterOK
      bool aliFilterOK = true;
      if(filterActiveALI)
      {
         double fVal = mFilt[k];
         if(i < InpFilterMA - 1 || fVal <= 0.0 || fVal == EMPTY_VALUE)
            aliFilterOK = false;
         else
         {
            if(st.aliArmState == 1 && !fBuyALI) aliFilterOK = false;
            else if(st.aliArmState == -1 && !fSellALI) aliFilterOK = false;
            else if(st.aliRibbonState == 1 && !fBuyALI) aliFilterOK = false;
            else if(st.aliRibbonState == -1 && !fSellALI) aliFilterOK = false;
         }
      }

      lastPolFilterOK = polFilterOK;
      lastAliFilterOK = aliFilterOK;
      g_stateHistory[i] = st;
   }

   // ==============================================================
   // SUBWINDOW STATUS LINES (L1: Polarity, L2: Alignment)
   // ==============================================================
   FullState curSt = g_stateHistory[rates_total - 1];

   // 1. Line 1: Polarity
   color colL1 = (curSt.polState == 1) ? clrLimeGreen : (curSt.polState == -1 ? clrCrimson : clrDimGray);
   string txtL1 = "";

   if(curSt.tradeE1.active && curSt.tradeD2.active)
   {
      double r1 = (close[rates_total-1] - curSt.tradeE1.entryPrice) * (double)curSt.tradeE1.tradeDir / curSt.tradeE1.initialRisk;
      double r2 = (close[rates_total-1] - curSt.tradeD2.entryPrice) * (double)curSt.tradeD2.tradeDir / curSt.tradeD2.initialRisk;
      txtL1 = StringFormat("POL: E1 %s%.1fR | D2 %s%.1fR | %s", (r1>0?"+":""), r1, (r2>0?"+":""), r2, (curSt.polState==1?"Haussière":"Vendeuse"));
   }
   else if(curSt.tradeE1.active)
   {
      double r1 = (close[rates_total-1] - curSt.tradeE1.entryPrice) * (double)curSt.tradeE1.tradeDir / curSt.tradeE1.initialRisk;
      txtL1 = StringFormat("POL: %s E1 %s | SL %s | %s%.1fR", (curSt.tradeE1.tradeDir==1?"Achat":"Vente"), DoubleToString(curSt.tradeE1.entryPrice, _Digits), DoubleToString(curSt.tradeE1.slPrice, _Digits), (r1>0?"+":""), r1);
   }
   else if(curSt.tradeD2.active)
   {
      double r2 = (close[rates_total-1] - curSt.tradeD2.entryPrice) * (double)curSt.tradeD2.tradeDir / curSt.tradeD2.initialRisk;
      txtL1 = StringFormat("POL: %s D2 %s | SL %s | %s%.1fR", (curSt.tradeD2.tradeDir==1?"Achat":"Vente"), DoubleToString(curSt.tradeD2.entryPrice, _Digits), DoubleToString(curSt.tradeD2.slPrice, _Digits), (r2>0?"+":""), r2);
   }
   else if(curSt.polState != 0)
   {
      if(!lastPolFilterOK)
         txtL1 = isFrench ? "POL: Filtre 81920 bloque" : "POL: Filter 81920 blocks";
      else if(curSt.setupE1.freezeLevel > 0.0)
         txtL1 = StringFormat("POL: Cassure %s | SL %s", DoubleToString(curSt.setupE1.freezeLevel, _Digits), DoubleToString(curSt.prevExt, _Digits));
      // CORRECTION 6 : Affichage D2 dans la ligne d'état
      else if(curSt.setupD2.freezeLevel > 0.0 && curSt.d2_profond && curSt.d2_realigne)
      {
         double d2SL = (a3[rates_total - 1 - base_idx] + a4[rates_total - 1 - base_idx]) / 2.0;
         txtL1 = StringFormat("POL: D2 cassure %s | SL %s", DoubleToString(curSt.setupD2.freezeLevel, _Digits), DoubleToString(d2SL, _Digits));
      }
      else
         txtL1 = isFrench ? StringFormat("POL: %s, attente pullback 5/20", (curSt.polState==1?"Haussière":"Vendeuse"))
                          : StringFormat("POL: %s, waiting 5/20 pullback", (curSt.polState==1?"Bullish":"Bearish"));
   }
   else
   {
      txtL1 = isFrench ? "POL: Attente polarité | Gris" : "POL: Waiting polarity | Gray";
   }

   // 2. Line 2: Alignment
   color colL2 = (curSt.aliRibbonState == 1) ? InpColorAliBuy : (curSt.aliRibbonState == -1 ? InpColorAliSell : clrOrange);
   string txtL2 = "";

   if(curSt.tradeALI.active)
   {
      double rAli = (close[rates_total-1] - curSt.tradeALI.entryPrice) * (double)curSt.tradeALI.tradeDir / curSt.tradeALI.initialRisk;
      txtL2 = StringFormat("ALI: %s %s | SL %s | %s%.1fR", (curSt.tradeALI.tradeDir==1?"Achat":"Vente"), DoubleToString(curSt.tradeALI.entryPrice, _Digits), DoubleToString(curSt.tradeALI.slPrice, _Digits), (rAli>0?"+":""), rAli);
   }
   else if(curSt.aliArmState != 0 && curSt.aliFreezeLevel > 0.0)
   {
      if(!lastAliFilterOK)
      {
         txtL2 = isFrench ? StringFormat("ALI: Cassure %s | Filtre 81920 bloque", DoubleToString(curSt.aliFreezeLevel, _Digits))
                          : StringFormat("ALI: Breakout %s | Filter 81920 blocks", DoubleToString(curSt.aliFreezeLevel, _Digits));
      }
      else
      {
         double plannedSL = (a3[rates_total - 1 - base_idx] + a4[rates_total - 1 - base_idx]) / 2.0;
         txtL2 = StringFormat("ALI: Cassure %s | SL %s", DoubleToString(curSt.aliFreezeLevel, _Digits), DoubleToString(plannedSL, _Digits));
      }
   }
   else if(curSt.aliArmState != 0)
   {
      txtL2 = isFrench ? StringFormat("ALI: Armé %s, attente 5/20", (curSt.aliArmState==1?"achat":"vente"))
                       : StringFormat("ALI: Armed %s, waiting 5/20", (curSt.aliArmState==1?"buy":"sell"));
   }
   else
   {
      string rTag = (curSt.aliRibbonState==1) ? (isFrench?"Haussier":"Bullish") : ((curSt.aliRibbonState==-1)?(isFrench?"Baissier":"Bearish"):"Orange");
      txtL2 = isFrench ? StringFormat("ALI: Attente alignement | %s", rTag)
                       : StringFormat("ALI: Waiting alignment | %s", rTag);
   }

   RenderStackedStatus(txtL1, txtL2, colL1, colL2);

   if(objChanged) ChartRedraw(0);

   // ==============================================================
   // CORRECTION 4 : ALERTES SUR BARRE CLÔTURÉE (UNE ALERTE PAR ÉVÉNEMENT)
   // ==============================================================
   if(InpAlerts && rates_total > 2 && prev_calculated > 0)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime  = time[lastClosedBar];

      if(barTime != lastAlertTime)
      {
         FullState stClosed = g_stateHistory[lastClosedBar];
         FullState stPrior  = g_stateHistory[lastClosedBar - 1];

         // 1. [POL] Changement de Polarité
         if(stClosed.polState != stPrior.polState && stPrior.polState != 0)
         {
            string alertMsg = isFrench ? StringFormat("[POL] Inversion de Polarité -> %s", (stClosed.polState==1?"Acheteuse":"Vendeuse"))
                                       : StringFormat("[POL] Polarity Reversal -> %s", (stClosed.polState==1?"Bullish":"Bearish"));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, EnumToString(_Period));
            Alert(fullAlert);
            if(InpEnablePush) SendNotification(fullAlert);
         }

         // 2. [POL1] Événements (Sortie traitée avant éventuelle ré-entrée)
         if(stClosed.tradeE1.exitReason != 0)
         {
            string alertMsg = "";
            if(stClosed.tradeE1.exitReason == 1)
               alertMsg = StringFormat("[POL1] Stop -1.0R sur %s", _Symbol);
            else if(stClosed.tradeE1.exitReason == 2)
               alertMsg = StringFormat("[POL1] Sortie %+.1fR sur %s", stClosed.tradeE1.exitR, _Symbol);

            if(alertMsg != "")
            {
               string fullAlert = StringFormat("%s [%s]", alertMsg, EnumToString(_Period));
               Alert(fullAlert);
               if(InpEnablePush) SendNotification(fullAlert);
            }
         }
         if(stClosed.tradeE1.active && (!stPrior.tradeE1.active || stClosed.tradeE1.entryTime != stPrior.tradeE1.entryTime))
         {
            string alertMsg = StringFormat("[POL1] Signal %s %s | SL: %s", (stClosed.tradeE1.tradeDir==1?"ACHAT":"VENTE"), DoubleToString(stClosed.tradeE1.entryPrice, _Digits), DoubleToString(stClosed.tradeE1.slPrice, _Digits));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, EnumToString(_Period));
            Alert(fullAlert);
            if(InpEnablePush) SendNotification(fullAlert);
         }

         // 3. [POL2] Événements (Sortie traitée avant éventuelle ré-entrée)
         if(stClosed.tradeD2.exitReason != 0)
         {
            string alertMsg = "";
            if(stClosed.tradeD2.exitReason == 1)
               alertMsg = StringFormat("[POL2] Stop -1.0R sur %s", _Symbol);
            else if(stClosed.tradeD2.exitReason == 2)
               alertMsg = StringFormat("[POL2] Sortie %+.1fR sur %s", stClosed.tradeD2.exitR, _Symbol);

            if(alertMsg != "")
            {
               string fullAlert = StringFormat("%s [%s]", alertMsg, EnumToString(_Period));
               Alert(fullAlert);
               if(InpEnablePush) SendNotification(fullAlert);
            }
         }
         if(stClosed.tradeD2.active && (!stPrior.tradeD2.active || stClosed.tradeD2.entryTime != stPrior.tradeD2.entryTime))
         {
            string alertMsg = StringFormat("[POL2] Signal %s D2 %s | SL: %s", (stClosed.tradeD2.tradeDir==1?"ACHAT":"VENTE"), DoubleToString(stClosed.tradeD2.entryPrice, _Digits), DoubleToString(stClosed.tradeD2.slPrice, _Digits));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, EnumToString(_Period));
            Alert(fullAlert);
            if(InpEnablePush) SendNotification(fullAlert);
         }

         // 4. [ALI] Événements (Sortie traitée avant éventuelle ré-entrée)
         if(stClosed.tradeALI.exitReason != 0)
         {
            string alertMsg = "";
            if(stClosed.tradeALI.exitReason == 1)
               alertMsg = StringFormat("[ALI] Stop -1.0R sur %s", _Symbol);
            else if(stClosed.tradeALI.exitReason == 3)
               alertMsg = isFrench ? StringFormat("[ALI] Sortie ruban orange (pullback profond) %+.1fR sur %s", stClosed.tradeALI.exitR, _Symbol)
                                   : StringFormat("[ALI] Exit orange ribbon (deep pullback) %+.1fR on %s", stClosed.tradeALI.exitR, _Symbol);
            else if(stClosed.tradeALI.exitReason == 4)
               alertMsg = isFrench ? StringFormat("[ALI] Sortie ruban orange (croisement 1280-5120) %+.1fR sur %s", stClosed.tradeALI.exitR, _Symbol)
                                   : StringFormat("[ALI] Exit orange ribbon (1280-5120 cross) %+.1fR on %s", stClosed.tradeALI.exitR, _Symbol);

            if(alertMsg != "")
            {
               string fullAlert = StringFormat("%s [%s]", alertMsg, EnumToString(_Period));
               Alert(fullAlert);
               if(InpEnablePush) SendNotification(fullAlert);
            }
         }
         if(stClosed.tradeALI.active && (!stPrior.tradeALI.active || stClosed.tradeALI.entryTime != stPrior.tradeALI.entryTime))
         {
            string alertMsg = StringFormat("[ALI] Signal %s %s | SL: %s", (stClosed.tradeALI.tradeDir==1?"ACHAT":"VENTE"), DoubleToString(stClosed.tradeALI.entryPrice, _Digits), DoubleToString(stClosed.tradeALI.slPrice, _Digits));
            string fullAlert = StringFormat("%s [%s] [%s]", alertMsg, _Symbol, EnumToString(_Period));
            Alert(fullAlert);
            if(InpEnablePush) SendNotification(fullAlert);
         }

         lastAlertTime = barTime;
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
