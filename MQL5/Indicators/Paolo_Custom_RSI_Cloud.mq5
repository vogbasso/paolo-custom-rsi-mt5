//+------------------------------------------------------------------+
//|                                       Paolo_Custom_RSI_Cloud.mq5 |
//|                   Copyright 2026, Vogel Sessien Paolo BASSO     |
//|                     https://www.mql5.com/en/users/vogelpaolo     |
//+------------------------------------------------------------------+
#property copyright "Vogel Sessien Paolo BASSO"
#property link      "https://www.mql5.com/en/users/vogelpaolo"
#property version   "1.00"
#property indicator_separate_window

#property indicator_minimum 0.0
#property indicator_maximum 100.0

#property indicator_buffers 17
#property indicator_plots   10

//--- Plot 1 : Nuage Zone Neutre (45 à 55 en fond)
#property indicator_label1  "Cloud Neutral (45-55)"
#property indicator_type1   DRAW_FILLING
#property indicator_color1  C'32,32,38', C'32,32,38'

//--- Plot 2 : Nuage Haussier (50 vers RSI)
#property indicator_label2  "Cloud Bullish (50 -> RSI)"
#property indicator_type2   DRAW_FILLING
#property indicator_color2  C'18,50,25', C'18,50,25'

//--- Plot 3 : Nuage Baissier (50 vers RSI)
#property indicator_label3  "Cloud Bearish (50 -> RSI)"
#property indicator_type3   DRAW_FILLING
#property indicator_color3  C'55,18,22', C'55,18,22'

//--- Plot 4 : Nuage Surachat Extrême (> 70)
#property indicator_label4  "Cloud Overbought (> 70)"
#property indicator_type4   DRAW_FILLING
#property indicator_color4  clrLimeGreen, clrLimeGreen

//--- Plot 5 : Nuage Survente Extrême (< 30)
#property indicator_label5  "Cloud Oversold (< 30)"
#property indicator_type5   DRAW_FILLING
#property indicator_color5  clrCrimson, clrCrimson

//--- Plot 6 : Ligne RSI Principale Multi-Couleurs (MAÎTRE)
#property indicator_label6  "RSI Line"
#property indicator_type6   DRAW_COLOR_LINE
#property indicator_style6  STYLE_SOLID
#property indicator_width6  3

//--- Plot 7 : Moyenne Mobile sur le RSI (Optionnelle)
#property indicator_label7  "RSI Moving Average"
#property indicator_type7   DRAW_LINE
#property indicator_style7  STYLE_SOLID
#property indicator_width7  2
#property indicator_color7  clrYellow

//--- Plot 8 : Courbe RVOL (Secondaire - Fine)
#property indicator_label8  "RVOL Curve"
#property indicator_type8   DRAW_LINE
#property indicator_style8  STYLE_SOLID
#property indicator_width8  1
#property indicator_color8  clrAqua

//--- Plot 9 : Flèche Signal Achat (Cycle Survente -> Surachat Confirmé)
#property indicator_label9  "Buy Breakout Arrow (OS -> OB)"
#property indicator_type9   DRAW_ARROW
#property indicator_color9  clrLime
#property indicator_width9  3

//--- Plot 10 : Flèche Signal Vente (Cycle Surachat -> Survente Confirmée)
#property indicator_label10 "Sell Breakdown Arrow (OB -> OS)"
#property indicator_type10  DRAW_ARROW
#property indicator_color10 clrRed
#property indicator_width10 3

//+------------------------------------------------------------------+
//| Énumération des Langues                                          |
//+------------------------------------------------------------------+
enum ENUM_APP_LANG
{
   LANG_AUTO = 0, // Auto (Terminal Language)
   LANG_EN   = 1, // English
   LANG_FR   = 2  // Français
};

//+------------------------------------------------------------------+
//| Paramètres d'Entrée                                              |
//+------------------------------------------------------------------+
input group "=== 0. Language / Langue ==="
input ENUM_APP_LANG      InpLanguage         = LANG_AUTO;   // Language / Langue (Auto/EN/FR)

input group "=== 1. Paramètres du RSI / RSI Settings ==="
input int                InpRSIPeriod        = 21;          // Période RSI / RSI Period
input ENUM_APPLIED_PRICE InpRSIAppliedPrice  = PRICE_CLOSE; // Prix appliqué / Applied Price
input int                InpWidthRSILine     = 3;           // Épaisseur Ligne RSI / Line Width

input group "=== 2. Stratégie Signaux Cycle Complet / Full-Cycle Signals ==="
input bool               InpShowSignals      = true;        // [✔] Afficher Signaux (Survente->Surachat) ?
input color              InpColorSignalBuy   = clrLime;     // Couleur Signal Achat (OB Confirmé)
input color              InpColorSignalSell  = clrRed;      // Couleur Signal Vente (OS Confirmé)
input int                InpArrowCodeBuy     = 233;         // Code Flèche Achat (Wingdings 233 = ▲)
input int                InpArrowCodeSell    = 234;         // Code Flèche Vente (Wingdings 234 = ▼)
input int                InpSignalArrowSize  = 3;           // Taille des Flèches / Arrow Size
input double             InpSignalArrowLevel = 92.0;        // Hauteur des Flèches (Zone Haute 80-98) / Arrow Level
input bool               InpAlertOnSignal    = true;        // [✔] Alerte Sonore & Pop-up sur Signal ?

input group "=== 3. Aperçu Volume & RVOL / Volume Telemetry ==="
input bool               InpShowRVOLText     = true;        // [✔] Afficher Vol & RVOL dans le Badge ?
input int                InpVolMAPeriod      = 21;          // Période de référence RVOL / Lookback
input int                InpSmoothRVOL       = 2;           // Lissage RVOL / RVOL Smoothing
input bool               InpShowRVOLCurve    = true;        // [✔] Afficher courbe RVOL / Draw Curve ?
input color              InpColorRVOLCurve   = clrAqua;     // Couleur courbe RVOL / Curve Color
input int                InpWidthRVOLCurve   = 1;           // Épaisseur courbe RVOL / Curve Width

input group "=== 4. Moyenne Mobile sur le RSI / RSI Moving Average ==="
input bool               InpShowRSIMA        = false;       // [ ] Afficher MM sur RSI / Show RSI MA ?
input int                InpRSIMAPeriod      = 5120;        // Période de la MM / MA Period
input ENUM_MA_METHOD     InpRSIMAMethod      = MODE_SMA;    // Méthode de la MM / MA Method
input color              InpColorRSIMA       = clrYellow;   // Couleur de la MM / MA Color

input group "=== 5. Niveaux Personnalisables / Custom Levels ==="
input double             InpLevelOverbought  = 70.0;        // Surachat / Overbought (> 70)
input double             InpLevelNeutralHigh = 55.0;        // Neutre Haut / Neutral High
input double             InpLevelMid         = 50.0;        // Médian / Midline (50)
input double             InpLevelNeutralLow  = 45.0;        // Neutre Bas / Neutral Low
input double             InpLevelOversold    = 30.0;        // Survente / Oversold (< 30)

input group "=== 6. Badge HUD ==="
input bool               InpShowHUD          = true;        // [✔] Afficher le Badge HUD ?
input bool               InpHUDOnMainChart   = false;       // Afficher sur le Graphique Principal ?
input ENUM_BASE_CORNER   InpHUDCorner        = CORNER_LEFT_UPPER; // Coin d'affichage / Corner
input int                InpHUDSize          = 10;          // Taille de police / Font Size
input int                InpHUDWidth         = 660;         // Largeur minimale HUD / Min Width
input bool               InpHUDOnlyExtreme   = false;       // Uniquement en Surachat / Survente ?

input group "=== 7. Alertes de Zone / Zone Alerts ==="
input bool               InpEnableAlerts     = true;        // Alertes Pop-up sonores / Pop-up Alerts
input bool               InpEnablePush       = false;       // Notifications Push mobile / Push Alerts

input group "=== 8. Couleurs des Nuages / Cloud Colors ==="
input bool               InpShowClouds       = true;        // Afficher les nuages / Show Clouds ?
input color              InpColorCloudBull   = C'18,55,25'; // Nuage Hausse / Bullish Cloud
input color              InpColorCloudBear   = C'60,18,22'; // Nuage Baisse / Bearish Cloud
input color              InpColorCloudOB     = clrLimeGreen;// Nuage Surachat / Overbought
input color              InpColorCloudOS     = clrCrimson;  // Nuage Survente / Oversold
input color              InpColorCloudNeut   = C'32,32,38'; // Nuage Neutre / Neutral Corridor

input group "=== 9. Couleurs de la Ligne / Line Colors ==="
input color              InpColorLineOB      = clrLimeGreen;     // Ligne Surachat / Overbought
input color              InpColorLineBull    = clrMediumSeaGreen;// Ligne Hausse / Bullish
input color              InpColorLineNeut    = clrSilver;        // Ligne Neutre / Neutral
input color              InpColorLineBear    = clrCoral;         // Ligne Baisse / Bearish
input color              InpColorLineOS      = clrCrimson;       // Ligne Survente / Oversold

//+------------------------------------------------------------------+
//| Buffers                                                          |
//+------------------------------------------------------------------+
double BufferNeutTop[];
double BufferNeutBot[];
double BufferBullRSI[];
double BufferBullMid[];
double BufferBearMid[];
double BufferBearRSI[];
double BufferOB_RSI[];
double BufferOB_Level[];
double BufferOS_Level[];
double BufferOS_RSI[];
double RSIBuffer[];
double ColorBuffer[];
double BufferRSIMA[];
double BufferRVOLCurve[];
double BufferBuySignal[];
double BufferSellSignal[];
double BufferState[]; // 0: Neutre/Inconnu, 1: Vient de Survente (Chasse Surachat), 2: Vient de Surachat (Chasse Survente)

int    h_rsi;
bool   isFrench = false;
string objHudBG   = "Paolo_RSI_HUD_BG";
string objHudTXT1 = "Paolo_RSI_HUD_T1";
string objHudTXT2 = "Paolo_RSI_HUD_T2";
datetime lastAlertTime = 0;
datetime lastSignalAlertTime = 0;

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
      if(StringFind(lang, "French") >= 0 || StringFind(lang, "Français") >= 0 || StringFind(lang, "french") >= 0)
         isFrench = true;
      else
         isFrench = false;
   }
}

//+------------------------------------------------------------------+
int OnInit()
{
   InitLanguage();
   ObjectsDeleteAll(0, "Paolo_RSI_HUD_");

   SetIndexBuffer(0,  BufferNeutTop,     INDICATOR_DATA);
   SetIndexBuffer(1,  BufferNeutBot,     INDICATOR_DATA);
   SetIndexBuffer(2,  BufferBullRSI,     INDICATOR_DATA);
   SetIndexBuffer(3,  BufferBullMid,     INDICATOR_DATA);
   SetIndexBuffer(4,  BufferBearMid,     INDICATOR_DATA);
   SetIndexBuffer(5,  BufferBearRSI,     INDICATOR_DATA);
   SetIndexBuffer(6,  BufferOB_RSI,      INDICATOR_DATA);
   SetIndexBuffer(7,  BufferOB_Level,    INDICATOR_DATA);
   SetIndexBuffer(8,  BufferOS_Level,    INDICATOR_DATA);
   SetIndexBuffer(9,  BufferOS_RSI,      INDICATOR_DATA);
   SetIndexBuffer(10, RSIBuffer,         INDICATOR_DATA);
   SetIndexBuffer(11, ColorBuffer,       INDICATOR_COLOR_INDEX);
   SetIndexBuffer(12, BufferRSIMA,       INDICATOR_DATA);
   SetIndexBuffer(13, BufferRVOLCurve,   INDICATOR_DATA);
   SetIndexBuffer(14, BufferBuySignal,   INDICATOR_DATA);
   SetIndexBuffer(15, BufferSellSignal,  INDICATOR_DATA);
   SetIndexBuffer(16, BufferState,       INDICATOR_CALCULATIONS);

   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorCloudNeut);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorCloudNeut);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 0, InpColorCloudBull);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 1, InpColorCloudBull);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 0, InpColorCloudBear);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, 1, InpColorCloudBear);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, 0, InpColorCloudOB);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, 1, InpColorCloudOB);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, 0, InpColorCloudOS);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, 1, InpColorCloudOS);

   PlotIndexSetInteger(5, PLOT_COLOR_INDEXES, 5);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 0, InpColorLineOB);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 1, InpColorLineBull);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 2, InpColorLineNeut);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 3, InpColorLineBear);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, 4, InpColorLineOS);
   PlotIndexSetInteger(5, PLOT_LINE_WIDTH, InpWidthRSILine);

   PlotIndexSetInteger(6, PLOT_DRAW_TYPE, InpShowRSIMA ? DRAW_LINE : DRAW_NONE);
   PlotIndexSetInteger(6, PLOT_LINE_COLOR, InpColorRSIMA);
   PlotIndexSetInteger(6, PLOT_LINE_STYLE, STYLE_SOLID);
   PlotIndexSetInteger(6, PLOT_LINE_WIDTH, 2);
   PlotIndexSetDouble(6,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(7, PLOT_DRAW_TYPE, InpShowRVOLCurve ? DRAW_LINE : DRAW_NONE);
   PlotIndexSetInteger(7, PLOT_LINE_COLOR, InpColorRVOLCurve);
   PlotIndexSetInteger(7, PLOT_LINE_STYLE, STYLE_SOLID);
   PlotIndexSetInteger(7, PLOT_LINE_WIDTH, InpWidthRVOLCurve);
   PlotIndexSetDouble(7,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   // Flèches de Signaux
   PlotIndexSetInteger(8, PLOT_DRAW_TYPE, InpShowSignals ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(8, PLOT_ARROW, InpArrowCodeBuy);
   PlotIndexSetInteger(8, PLOT_LINE_COLOR, InpColorSignalBuy);
   PlotIndexSetInteger(8, PLOT_LINE_WIDTH, InpSignalArrowSize);
   PlotIndexSetDouble(8,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetInteger(9, PLOT_DRAW_TYPE, InpShowSignals ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(9, PLOT_ARROW, InpArrowCodeSell);
   PlotIndexSetInteger(9, PLOT_LINE_COLOR, InpColorSignalSell);
   PlotIndexSetInteger(9, PLOT_LINE_WIDTH, InpSignalArrowSize);
   PlotIndexSetDouble(9,  PLOT_EMPTY_VALUE, EMPTY_VALUE);

   IndicatorSetInteger(INDICATOR_LEVELS, 5);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, InpLevelOversold);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, InpLevelNeutralLow);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, InpLevelMid);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 3, InpLevelNeutralHigh);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 4, InpLevelOverbought);

   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, InpColorLineOS);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 1, clrDimGray);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 2, clrGray);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 3, clrDimGray);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 4, InpColorLineOB);

   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_SOLID);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 1, STYLE_DOT);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 2, STYLE_DASH);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 3, STYLE_DOT);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 4, STYLE_SOLID);

   string shortName = StringFormat("Paolo RSI Cloud (%d)", InpRSIPeriod);
   IndicatorSetString(INDICATOR_SHORTNAME, shortName);
   IndicatorSetInteger(INDICATOR_DIGITS, 2);

   h_rsi = iRSI(_Symbol, _Period, InpRSIPeriod, InpRSIAppliedPrice);
   if(h_rsi == INVALID_HANDLE)
   {
      Print(isFrench ? "Erreur création handle RSI." : "Failed to create RSI handle.");
      return INIT_FAILED;
   }

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(h_rsi);
   ObjectDelete(0, objHudBG);
   ObjectDelete(0, objHudTXT1);
   ObjectDelete(0, objHudTXT2);
}

//+------------------------------------------------------------------+
void DrawHUD(string block1, string block2, color textColor, color bgColor, color borderColor)
{
   if(!InpShowHUD || block1 == "")
   {
      ObjectDelete(0, objHudBG);
      ObjectDelete(0, objHudTXT1);
      ObjectDelete(0, objHudTXT2);
      return;
   }

   int targetWindow = InpHUDOnMainChart ? 0 : ChartWindowFind();
   int xPos = 15;
   int yPos = InpHUDOnMainChart ? 20 : 25;

   uint w1 = 0, h1 = 0;
   if(!TextSetFont("Segoe UI", -InpHUDSize * 10, FW_BOLD) || !TextGetSize(block1, w1, h1) || w1 == 0)
   {
      w1 = (uint)(StringLen(block1) * (InpHUDSize * 0.88));
   }

   int xOffset2 = 10 + (int)w1 + 12;

   uint w2 = 0, h2 = 0;
   if(!TextSetFont("Segoe UI", -InpHUDSize * 10, FW_NORMAL) || !TextGetSize(block2, w2, h2) || w2 == 0)
   {
      w2 = (uint)(StringLen(block2) * (InpHUDSize * 0.82));
   }

   int boxWidth  = (block2 != "") ? MathMax(InpHUDWidth, xOffset2 + (int)w2 + 20) : 200;
   int boxHeight = 36;

   if(ObjectFind(0, objHudBG) < 0)
   {
      ObjectCreate(0, objHudBG, OBJ_RECTANGLE_LABEL, targetWindow, 0, 0);
      ObjectSetInteger(0, objHudBG, OBJPROP_CORNER, InpHUDCorner);
      ObjectSetInteger(0, objHudBG, OBJPROP_XDISTANCE, xPos);
      ObjectSetInteger(0, objHudBG, OBJPROP_YDISTANCE, yPos);
      ObjectSetInteger(0, objHudBG, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, objHudBG, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, objHudBG, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, objHudBG, OBJPROP_XSIZE, boxWidth);
   ObjectSetInteger(0, objHudBG, OBJPROP_YSIZE, boxHeight);
   ObjectSetInteger(0, objHudBG, OBJPROP_BGCOLOR, bgColor);
   ObjectSetInteger(0, objHudBG, OBJPROP_COLOR, borderColor);

   if(ObjectFind(0, objHudTXT1) < 0)
   {
      ObjectCreate(0, objHudTXT1, OBJ_LABEL, targetWindow, 0, 0);
      ObjectSetInteger(0, objHudTXT1, OBJPROP_CORNER, InpHUDCorner);
      ObjectSetInteger(0, objHudTXT1, OBJPROP_XDISTANCE, xPos + 10);
      ObjectSetInteger(0, objHudTXT1, OBJPROP_YDISTANCE, yPos + 9);
      ObjectSetString(0, objHudTXT1, OBJPROP_FONT, "Segoe UI Bold");
      ObjectSetInteger(0, objHudTXT1, OBJPROP_SELECTABLE, false);
   }
   ObjectSetString(0, objHudTXT1, OBJPROP_TEXT, block1);
   ObjectSetInteger(0, objHudTXT1, OBJPROP_FONTSIZE, InpHUDSize);
   ObjectSetInteger(0, objHudTXT1, OBJPROP_COLOR, textColor);

   if(block2 != "")
   {
      if(ObjectFind(0, objHudTXT2) < 0)
      {
         ObjectCreate(0, objHudTXT2, OBJ_LABEL, targetWindow, 0, 0);
         ObjectSetInteger(0, objHudTXT2, OBJPROP_CORNER, InpHUDCorner);
         ObjectSetInteger(0, objHudTXT2, OBJPROP_YDISTANCE, yPos + 9);
         ObjectSetString(0, objHudTXT2, OBJPROP_FONT, "Segoe UI");
         ObjectSetInteger(0, objHudTXT2, OBJPROP_SELECTABLE, false);
      }
      ObjectSetInteger(0, objHudTXT2, OBJPROP_XDISTANCE, xPos + xOffset2);
      ObjectSetString(0, objHudTXT2, OBJPROP_TEXT, block2);
      ObjectSetInteger(0, objHudTXT2, OBJPROP_FONTSIZE, InpHUDSize);
      ObjectSetInteger(0, objHudTXT2, OBJPROP_COLOR, textColor);
   }
   else
   {
      ObjectDelete(0, objHudTXT2);
   }

   ChartRedraw(0);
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
   if(rates_total < InpRSIPeriod + 5)
      return 0;

   int copied = CopyBuffer(h_rsi, 0, 0, rates_total, RSIBuffer);
   if(copied <= 0)
      return 0;

   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;

   for(int i = start; i < rates_total; i++)
   {
      double rsi = RSIBuffer[i];

      if(InpShowClouds)
      {
         BufferNeutTop[i] = InpLevelNeutralHigh;
         BufferNeutBot[i] = InpLevelNeutralLow;

         if(rsi > InpLevelMid)
         {
            BufferBullRSI[i] = rsi;
            BufferBullMid[i] = InpLevelMid;
         }
         else
         {
            BufferBullRSI[i] = InpLevelMid;
            BufferBullMid[i] = InpLevelMid;
         }

         if(rsi < InpLevelMid)
         {
            BufferBearMid[i] = InpLevelMid;
            BufferBearRSI[i] = rsi;
         }
         else
         {
            BufferBearMid[i] = InpLevelMid;
            BufferBearRSI[i] = InpLevelMid;
         }

         if(rsi > InpLevelOverbought)
         {
            BufferOB_RSI[i]   = rsi;
            BufferOB_Level[i] = InpLevelOverbought;
         }
         else
         {
            BufferOB_RSI[i]   = InpLevelOverbought;
            BufferOB_Level[i] = InpLevelOverbought;
         }

         if(rsi < InpLevelOversold)
         {
            BufferOS_Level[i] = InpLevelOversold;
            BufferOS_RSI[i]   = rsi;
         }
         else
         {
            BufferOS_Level[i] = InpLevelOversold;
            BufferOS_RSI[i]   = InpLevelOversold;
         }
      }
      else
      {
         BufferNeutTop[i]  = EMPTY_VALUE;
         BufferNeutBot[i]  = EMPTY_VALUE;
         BufferBullRSI[i]  = EMPTY_VALUE;
         BufferBullMid[i]  = EMPTY_VALUE;
         BufferBearMid[i]  = EMPTY_VALUE;
         BufferBearRSI[i]  = EMPTY_VALUE;
         BufferOB_RSI[i]   = EMPTY_VALUE;
         BufferOB_Level[i] = EMPTY_VALUE;
         BufferOS_Level[i] = EMPTY_VALUE;
         BufferOS_RSI[i]   = EMPTY_VALUE;
      }

      if(rsi >= InpLevelOverbought)
         ColorBuffer[i] = 0;
      else if(rsi <= InpLevelOversold)
         ColorBuffer[i] = 4;
      else if(rsi >= InpLevelNeutralLow && rsi <= InpLevelNeutralHigh)
         ColorBuffer[i] = 2;
      else if(rsi > InpLevelNeutralHigh && rsi < InpLevelOverbought)
         ColorBuffer[i] = 1;
      else
         ColorBuffer[i] = 3;

      // ==============================================================
      // MACHINE D'ÉTAT : STRATÉGIE CYCLE COMPLET (SURVENTE -> SURACHAT)
      // ==============================================================
      BufferBuySignal[i]  = EMPTY_VALUE;
      BufferSellSignal[i] = EMPTY_VALUE;

      int prevState = (i > 0) ? (int)BufferState[i - 1] : 0;
      int currState = prevState;

      if(rsi <= InpLevelOversold)
      {
         // Si le marché venait d'un cycle en Surachat (State 2) -> Signal de Vente Confirmé !
         if(prevState == 2 && InpShowSignals)
         {
            BufferSellSignal[i] = InpSignalArrowLevel; // Flèche positionnée en zone haute (ex: 92)
         }
         currState = 1; // Désormais en Survente (prêt pour chasser un Surachat)
      }
      else if(rsi >= InpLevelOverbought)
      {
         // Si le marché venait d'un cycle en Survente (State 1) -> Signal d'Achat Confirmé !
         if(prevState == 1 && InpShowSignals)
         {
            BufferBuySignal[i] = InpSignalArrowLevel; // Flèche positionnée en zone haute (ex: 92)
         }
         currState = 2; // Désormais en Surachat (prêt pour chasser une Survente)
      }

      BufferState[i] = (double)currState;
   }

   // 2. Moyenne Mobile sur RSI
   if(InpShowRSIMA)
   {
      int maStart = MathMax(start, InpRSIPeriod + InpRSIMAPeriod);
      for(int i = maStart; i < rates_total; i++)
      {
         double sum = 0.0;
         for(int k = 0; k < InpRSIMAPeriod; k++) sum += RSIBuffer[i - k];
         BufferRSIMA[i] = sum / InpRSIMAPeriod;
      }
   }
   else
   {
      for(int i = start; i < rates_total; i++) BufferRSIMA[i] = EMPTY_VALUE;
   }

   // 3. Courbe RVOL
   if(InpShowRVOLCurve)
   {
      int rvolStart = MathMax(start, InpVolMAPeriod + 1);
      if(prev_calculated == 0)
      {
         for(int c = 0; c < rvolStart && c < rates_total; c++)
            BufferRVOLCurve[c] = EMPTY_VALUE;
      }

      for(int i = rvolStart; i < rates_total; i++)
      {
         int count = 0;
         double sumVol = 0.0;
         for(int v = 1; v <= InpVolMAPeriod && (i - v) >= 0; v++)
         {
            sumVol += (double)tick_volume[i - v];
            count++;
         }
         double avgVol_i = (count > 0) ? (sumVol / (double)count) : (double)tick_volume[i];
         double rvol_i   = (avgVol_i > 0.0) ? ((double)tick_volume[i] / avgVol_i) : 1.0;

         double curveVal = rvol_i * InpLevelMid;
         if(curveVal > 100.0) curveVal = 100.0;
         if(curveVal < 0.0)   curveVal = 0.0;

         BufferRVOLCurve[i] = curveVal;
      }
   }
   else
   {
      for(int i = start; i < rates_total; i++)
         BufferRVOLCurve[i] = EMPTY_VALUE;
   }

   // 4. Calcul RVOL
   double currentRSI = RSIBuffer[rates_total - 1];
   long   currentVol = tick_volume[rates_total - 1];

   int c1 = 0; double sV1 = 0.0;
   for(int v = 1; v <= InpVolMAPeriod && (rates_total - 1 - v) >= 0; v++)
   {
      sV1 += (double)tick_volume[rates_total - 1 - v];
      c1++;
   }
   double avgVol1 = (c1 > 0) ? (sV1 / (double)c1) : (double)currentVol;
   double rvolRaw1 = (avgVol1 > 0.0) ? ((double)currentVol / avgVol1) : 1.0;

   int c2 = 0; double sV2 = 0.0;
   for(int v = 1; v <= InpVolMAPeriod && (rates_total - 2 - v) >= 0; v++)
   {
      sV2 += (double)tick_volume[rates_total - 2 - v];
      c2++;
   }
   double avgVol2 = (c2 > 0) ? (sV2 / (double)c2) : (double)tick_volume[rates_total - 2];
   double rvolRaw2 = (avgVol2 > 0.0) ? ((double)tick_volume[rates_total - 2] / avgVol2) : 1.0;

   double liveRVOL = rvolRaw1;
   double prevRVOL = rvolRaw2;
   if(InpSmoothRVOL > 1)
   {
      liveRVOL = (rvolRaw1 + rvolRaw2) / 2.0;
      int c3 = 0; double sV3 = 0.0;
      for(int v = 1; v <= InpVolMAPeriod && (rates_total - 3 - v) >= 0; v++) { sV3 += (double)tick_volume[rates_total - 3 - v]; c3++; }
      double avgVol3 = (c3 > 0) ? (sV3 / (double)c3) : (double)tick_volume[rates_total - 3];
      double rvolRaw3 = (avgVol3 > 0.0) ? ((double)tick_volume[rates_total - 3] / avgVol3) : 1.0;
      prevRVOL = (rvolRaw2 + rvolRaw3) / 2.0;
   }

   double rvolDiffPct = (prevRVOL > 0.0) ? (((liveRVOL - prevRVOL) / prevRVOL) * 100.0) : 0.0;
   int    diffInt     = (int)MathRound(rvolDiffPct);
   string signStr     = (diffInt > 0) ? "+" : "";
   string pctStr      = signStr + IntegerToString(diffInt) + "%";

   bool isLiveProgression = (liveRVOL >= prevRVOL);
   string statusTag = "";
   if(isFrench)
   {
      statusTag = isLiveProgression ? ((liveRVOL >= 1.0) ? "▲ Fort" : "▲ Réveil")
                                   : ((liveRVOL >= 1.0) ? "▼ Échec" : "▼ Contrac");
   }
   else
   {
      statusTag = isLiveProgression ? ((liveRVOL >= 1.0) ? "▲ Strong" : "▲ Surge")
                                   : ((liveRVOL >= 1.0) ? "▼ Failure" : "▼ Contrac");
   }

   // 5. Textes HUD
   string block1 = "";
   string block2 = "";
   color  uniformColor = clrSilver;
   color  bgColor      = C'18,18,24';
   color  borderColor  = clrDimGray;

   string labelAvg = isFrench ? "Moy" : "Avg";
   string labelPrev = isFrench ? "Préc" : "Prev";

   if(currentRSI >= InpLevelOverbought)
   {
      uniformColor = clrLime;
      bgColor      = C'10,38,15';
      borderColor  = clrLimeGreen;
      string obTag = isFrench ? "⚡ SURACHAT" : "⚡ OVERBOUGHT";
      block1       = StringFormat("%s : %.2f  |  Vol: %d (%s: %.0f)  |", obTag, currentRSI, currentVol, labelAvg, avgVol1);
   }
   else if(currentRSI <= InpLevelOversold)
   {
      uniformColor = clrRed;
      bgColor      = C'42,10,14';
      borderColor  = clrCrimson;
      string osTag = isFrench ? "⚡ SURVENTE" : "⚡ OVERSOLD";
      block1       = StringFormat("%s : %.2f  |  Vol: %d (%s: %.0f)  |", osTag, currentRSI, currentVol, labelAvg, avgVol1);
   }
   else
   {
      if(!InpHUDOnlyExtreme)
      {
         if(currentRSI >= InpLevelNeutralHigh)      uniformColor = clrMediumSeaGreen;
         else if(currentRSI <= InpLevelNeutralLow) uniformColor = clrCoral;
         else                                      uniformColor = clrSilver;

         bgColor     = C'18,18,24';
         borderColor = clrDimGray;
         block1      = StringFormat("RSI (%d) : %.2f  |  Vol: %d (%s: %.0f)  |", InpRSIPeriod, currentRSI, currentVol, labelAvg, avgVol1);
      }
   }

   if(InpShowRVOLText && block1 != "")
   {
      block2 = StringFormat("RVOL: %.2fx (%s: %.2fx)  %s [%s]", 
                            liveRVOL, labelPrev, prevRVOL, statusTag, pctStr);
   }

   DrawHUD(block1, block2, uniformColor, bgColor, borderColor);

   // 6. Alertes sur Bougie Fermée (Anti-Repeinte)
   if(rates_total > 2)
   {
      int lastClosedBar = rates_total - 2;
      datetime barTime = time[lastClosedBar];

      // A. Alertes Signaux de Cycle Complet (Achat: Survente -> Surachat | Vente: Surachat -> Survente)
      if(InpAlertOnSignal && barTime != lastSignalAlertTime)
      {
         if(BufferBuySignal[lastClosedBar] != EMPTY_VALUE)
         {
            lastSignalAlertTime = barTime;
            string signalMsg = isFrench
               ? StringFormat("🚀 SIGNAL ACHAT CONFIRMÉ - %s [%s] : Le RSI entre en Surachat (%.2f >= %.0f) après un cycle complet depuis la Survente !", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOverbought)
               : StringFormat("🚀 BUY BREAKOUT SIGNAL - %s [%s] : RSI entered Overbought (%.2f >= %.0f) after a full cycle from Oversold!", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOverbought);
            Alert(signalMsg);
            if(InpEnablePush) SendNotification(signalMsg);
         }
         else if(BufferSellSignal[lastClosedBar] != EMPTY_VALUE)
         {
            lastSignalAlertTime = barTime;
            string signalMsg = isFrench
               ? StringFormat("🔻 SIGNAL VENTE CONFIRMÉ - %s [%s] : Le RSI entre en Survente (%.2f <= %.0f) après un cycle complet depuis le Surachat !", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOversold)
               : StringFormat("🔻 SELL BREAKDOWN SIGNAL - %s [%s] : RSI entered Oversold (%.2f <= %.0f) after a full cycle from Overbought!", _Symbol, EnumToString(_Period), RSIBuffer[lastClosedBar], InpLevelOversold);
            Alert(signalMsg);
            if(InpEnablePush) SendNotification(signalMsg);
         }
      }

      // B. Alertes Niveaux Extrêmes Standard
      if(InpEnableAlerts && barTime != lastAlertTime)
      {
         double closedRSI = RSIBuffer[lastClosedBar];
         double prevRSI   = RSIBuffer[rates_total - 3];

         if(prevRSI < InpLevelOverbought && closedRSI >= InpLevelOverbought)
         {
            lastAlertTime = barTime;
            string alertMsg = isFrench 
               ? StringFormat("%s [%s] - RSI (%d) EN SURACHAT (> %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOverbought, closedRSI)
               : StringFormat("%s [%s] - RSI (%d) OVERBOUGHT (> %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOverbought, closedRSI);
            Alert(alertMsg);
            if(InpEnablePush) SendNotification(alertMsg);
         }
         else if(prevRSI > InpLevelOversold && closedRSI <= InpLevelOversold)
         {
            lastAlertTime = barTime;
            string alertMsg = isFrench
               ? StringFormat("%s [%s] - RSI (%d) EN SURVENTE (< %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOversold, closedRSI)
               : StringFormat("%s [%s] - RSI (%d) OVERSOLD (< %.0f) : %.2f", _Symbol, EnumToString(_Period), InpRSIPeriod, InpLevelOversold, closedRSI);
            Alert(alertMsg);
            if(InpEnablePush) SendNotification(alertMsg);
         }
      }
   }

   return rates_total;
}
//+------------------------------------------------------------------+
