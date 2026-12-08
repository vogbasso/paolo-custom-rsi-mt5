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
#property indicator_maximum 1.0

#property indicator_buffers 2
#property indicator_plots   1

//--- Plot 1: 4-MA Alignment Ribbon
#property indicator_label1  "Alignment"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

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
input ENUM_APP_LANG      InpLanguage       = LANG_AUTO;    // Langue / Language (Auto/EN/FR)

input group "=== 1. Moyennes Mobiles / Moving Averages ==="
input int                InpMA1            = 80;           // Période MM 1 / MA 1 Period
input int                InpMA2            = 320;          // Période MM 2 / MA 2 Period
input int                InpMA3            = 1280;         // Période MM 3 / MA 3 Period
input int                InpMA4            = 5120;         // Période MM 4 / MA 4 Period
input ENUM_MA_METHOD     InpMAMethod       = MODE_SMA;     // Méthode de la MM / MA Method
input ENUM_APPLIED_PRICE InpPrice          = PRICE_CLOSE;  // Prix appliqué / Applied Price

input group "=== 2. Affichage & Couleurs / Display & Colors ==="
input color              InpColorBull      = clrLimeGreen; // Couleur alignement haussier / Bullish color
input color              InpColorBear      = clrCrimson;   // Couleur alignement baissier / Bearish color
input color              InpColorNeutral   = clrOrange;    // Couleur neutre / Neutral color
input int                InpRibbonWidth    = 4;            // Épaisseur du ruban (1-5) / Ribbon width (1-5)

input group "=== 3. Alertes / Alerts ==="
input bool               InpAlertOnChange  = false;        // Alerte sur changement d'alignement / Alert on change
input bool               InpEnablePush     = false;        // Notifications push mobiles / Mobile push notifications

//+------------------------------------------------------------------+
//| Indicator Buffers                                                |
//+------------------------------------------------------------------+
double BufferRibbon[];
double BufferColors[];

int    h_ma1, h_ma2, h_ma3, h_ma4;
bool   isFrench = false;
bool   firstRun = true;
datetime lastAlertTime = 0;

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

   SetIndexBuffer(0, BufferRibbon, INDICATOR_DATA);
   SetIndexBuffer(1, BufferColors, INDICATOR_COLOR_INDEX);

   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorBull);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorBear);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColorNeutral);
   PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpRibbonWidth);
   PlotIndexSetDouble(0,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   int maxMA = MathMax(MathMax(InpMA1, InpMA2), MathMax(InpMA3, InpMA4));
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, maxMA);

   IndicatorSetInteger(INDICATOR_LEVELS, 0);

   string shortName = StringFormat("Paolo MA Alignment (%d/%d/%d/%d)", InpMA1, InpMA2, InpMA3, InpMA4);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);
   PlotIndexSetString(0, PLOT_LABEL, isFrench ? "Ruban d'Alignement" : "Alignment Ribbon");

   h_ma1 = iMA(_Symbol, _Period, InpMA1, 0, InpMAMethod, InpPrice);
   h_ma2 = iMA(_Symbol, _Period, InpMA2, 0, InpMAMethod, InpPrice);
   h_ma3 = iMA(_Symbol, _Period, InpMA3, 0, InpMAMethod, InpPrice);
   h_ma4 = iMA(_Symbol, _Period, InpMA4, 0, InpMAMethod, InpPrice);

   if(h_ma1 == INVALID_HANDLE || h_ma2 == INVALID_HANDLE || h_ma3 == INVALID_HANDLE || h_ma4 == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur création handles MA." : "Failed to create MA handles.");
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

   if(BarsCalculated(h_ma1) < rates_total || BarsCalculated(h_ma2) < rates_total ||
      BarsCalculated(h_ma3) < rates_total || BarsCalculated(h_ma4) < rates_total)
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

   double ma1[], ma2[], ma3[], ma4[];
   ArraySetAsSeries(ma1, false);
   ArraySetAsSeries(ma2, false);
   ArraySetAsSeries(ma3, false);
   ArraySetAsSeries(ma4, false);

   if(CopyBuffer(h_ma1, 0, 0, to_copy, ma1) <= 0) return 0;
   if(CopyBuffer(h_ma2, 0, 0, to_copy, ma2) <= 0) return 0;
   if(CopyBuffer(h_ma3, 0, 0, to_copy, ma3) <= 0) return 0;
   if(CopyBuffer(h_ma4, 0, 0, to_copy, ma4) <= 0) return 0;

   int base_idx = rates_total - to_copy;

   for(int i = start; i < rates_total; i++)
   {
      if(i < maxMA - 1)
      {
         BufferRibbon[i] = EMPTY_VALUE;
         BufferColors[i] = 2;
         continue;
      }

      int k = i - base_idx;

      BufferRibbon[i] = 1.0;
      if(ma1[k] > ma2[k] && ma2[k] > ma3[k] && ma3[k] > ma4[k])
         BufferColors[i] = 0; // Green
      else if(ma1[k] < ma2[k] && ma2[k] < ma3[k] && ma3[k] < ma4[k])
         BufferColors[i] = 1; // Red
      else
         BufferColors[i] = 2; // Orange
   }

   return rates_total;
}
//+------------------------------------------------------------------+
