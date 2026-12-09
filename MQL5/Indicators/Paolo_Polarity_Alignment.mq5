//+------------------------------------------------------------------+
//|                                     Paolo_Polarity_Alignment.mq5 |
//|                                  Copyright 2026, MOBIDEAL SARL.  |
//|                                             https://mobideal.ma  |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, MOBIDEAL SARL"
#property link        "https://mobideal.ma"
#property version     "1.00"
#property description "Indicateur combiné Paolo Polarity (E1 + D2) & MA Alignment"
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   2

#property indicator_minimum 0.0
#property indicator_maximum 2.4

//--- Plot 1 : Ruban Polarite (1.1 -> 1.5)
#property indicator_label1  "Polarity Ribbon"
#property indicator_type1   DRAW_COLOR_HISTOGRAM2
#property indicator_color1  clrGray,clrSeaGreen,clrCrimson
#property indicator_style1  STYLE_SOLID
#property indicator_width1  3

//--- Plot 2 : Ruban Alignement (0.0 -> 1.0)
#property indicator_label2  "Alignment Ribbon"
#property indicator_type2   DRAW_COLOR_HISTOGRAM2
#property indicator_color2  clrGray,clrForestGreen,clrDarkOrange,clrFireBrick
#property indicator_style2  STYLE_SOLID
#property indicator_width2  3

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_FILTER_MODE
{
   FILTER_AUTO = 0, // AUTO (Actif en M1 uniquement)
   FILTER_ON   = 1, // ON (Toujours actif)
   FILTER_OFF  = 2  // OFF (Desactive)
};

enum ENUM_EXIT_REASON
{
   EXIT_NONE = 0,
   EXIT_SL,
   EXIT_POL_CHANGE,
   EXIT_ORANGE_DEEP,
   EXIT_ORANGE_CROSS
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== Moyennes Mobiles (SMA Close) ==="
input int              InpFast         = 5;          // Fast (Entree pullback)
input int              InpSignal       = 20;         // Signal (Nuage / Entree)
input int              InpMA1          = 80;         // MA1 (Alignement)
input int              InpMA2          = 320;        // MA2 (Nuage Polarite / Alignement)
input int              InpMA3          = 1280;       // MA3 (Nuage Polarite / Alignement)
input int              InpMA4          = 5120;       // MA4 (Nuage Polarite / Alignement)
input int              InpFilterMA     = 81920;      // MA Filtre Polarite
input ENUM_FILTER_MODE InpFilterMode   = FILTER_AUTO;// Mode Filtre 81920

input group "=== Regles & Parametres ==="
input double           InpMinSLPercent = 0.15;       // Stop minimum (% du prix)
input bool             InpShowPOL      = true;       // Afficher trades Polarite (E1 & D2)
input bool             InpShowALI      = true;       // Afficher trades Alignement

input group "=== Couleurs Graphique ==="
input color            InpColorPol1Buy = clrDodgerBlue;   // POL1 Achat
input color            InpColorPol1Sell= clrOrangeRed;    // POL1 Vente
input color            InpColorPol2Buy = clrDeepSkyBlue;  // POL2 Achat
input color            InpColorPol2Sell= clrTomato;       // POL2 Vente
input color            InpColorAliBuy  = clrLime;         // ALI Achat
input color            InpColorAliSell = clrRed;          // ALI Vente

input group "=== Alertes ==="
input bool             InpAlerts       = true;       // Activer alertes sonores/popup
input bool             InpEnablePush   = false;      // Notifications Push MT5

//+------------------------------------------------------------------+
//| Buffers                                                          |
//+------------------------------------------------------------------+
double BufferPolTop[];
double BufferPolBottom[];
double BufferPolColor[];

double BufferAliTop[];
double BufferAliBottom[];
double BufferAliColor[];

// Handles
int hFast, hSignal, hMA1, hMA2, hMA3, hMA4, hFilter;

// Structures Trade & Setup
struct TradeRecord
{
   bool             active;
   int              dir;          // +1 Achat, -1 Vente
   datetime         entryTime;
   double           entryPrice;
   double           sl;
   double           risk;
   ENUM_EXIT_REASON lastExitReason;
   double           lastExitR;
   string           lineId;
};

struct PolSetup
{
   double extPrice;
   double freezeLevel;
   int    entriesCount;
};

struct BarState
{
   datetime    time;
   int         polState;         // +1 Bull, -1 Bear, 0 Neutre
   double      curExt;
   double      prevExt;
   
   // D2 Flags
   bool        d2_vu;
   bool        d2_profond;
   bool        d2_realigne;
   
   PolSetup    setupE1;
   PolSetup    setupD2;
   
   TradeRecord tradeE1;
   TradeRecord tradeD2;
   
   // Alignement
   int         aliRibbon;        // 0 Neutre, 1 Vert, 2 Orange, 3 Rouge
   bool        aliArmed;
   int         aliArmDir;
   double      aliExtPrice;
   double      aliFreezeLevel;
   TradeRecord tradeAli;
};

BarState g_states[];
int      g_stateCount = 0;
string   g_prefix = "";
datetime g_lastAlertTime = 0;

//+------------------------------------------------------------------+
//| Prototypes Helpers Affichage                                    |
//+------------------------------------------------------------------+
void CreateOrUpdateLabel(string name, int subWin, int x, int y, string text, color clr)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, subWin, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Lucida Console");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
}

void UpdateStatusLabels(int subWin, const BarState &st, double cPrice, double ma1280, double ma5120)
{
   string namePol = g_prefix + "LBL_POL";
   string nameAli = g_prefix + "LBL_ALI";
   
   // --- Ligne 1 : POLARITE ---
   string polTxt = "";
   color  polClr = clrGray;
   
   if(st.polState == 1)       { polTxt = "POL: Haussiere"; polClr = clrSeaGreen; }
   else if(st.polState == -1) { polTxt = "POL: Vendeuse";  polClr = clrCrimson; }
   else                       { polTxt = "POL: Neutre";    polClr = clrGray; }
   
   if(st.tradeE1.active && st.tradeD2.active)
   {
      double rE1 = (st.tradeE1.dir == 1 ? cPrice - st.tradeE1.entryPrice : st.tradeE1.entryPrice - cPrice) / (st.tradeE1.risk > 0 ? st.tradeE1.risk : 1.0);
      double rD2 = (st.tradeD2.dir == 1 ? cPrice - st.tradeD2.entryPrice : st.tradeD2.entryPrice - cPrice) / (st.tradeD2.risk > 0 ? st.tradeD2.risk : 1.0);
      polTxt = StringFormat("POL: E1 %+.1fR | D2 %+.1fR | %s", rE1, rD2, (st.polState == 1 ? "Haussiere" : "Vendeuse"));
   }
   else if(st.tradeE1.active)
   {
      double rE1 = (st.tradeE1.dir == 1 ? cPrice - st.tradeE1.entryPrice : st.tradeE1.entryPrice - cPrice) / (st.tradeE1.risk > 0 ? st.tradeE1.risk : 1.0);
      polTxt = StringFormat("POL: E1 %s %.2f | SL %.2f | %+.1fR", (st.tradeE1.dir == 1 ? "Achat" : "Vente"), st.tradeE1.entryPrice, st.tradeE1.sl, rE1);
   }
   else if(st.tradeD2.active)
   {
      double rD2 = (st.tradeD2.dir == 1 ? cPrice - st.tradeD2.entryPrice : st.tradeD2.entryPrice - cPrice) / (st.tradeD2.risk > 0 ? st.tradeD2.risk : 1.0);
      polTxt = StringFormat("POL: D2 %s %.2f | SL %.2f | %+.1fR", (st.tradeD2.dir == 1 ? "Achat" : "Vente"), st.tradeD2.entryPrice, st.tradeD2.sl, rD2);
   }
   else if(st.setupE1.freezeLevel > 0.0)
   {
      polTxt = StringFormat("POL: E1 cassure %.2f | SL %.2f", st.setupE1.freezeLevel, st.prevExt);
   }
   else if(st.setupD2.freezeLevel > 0.0 && st.d2_profond && st.d2_realigne)
   {
      // Correction 6 : Affichage du setup D2 arme si pas de trade POL en cours
      double d2SL = (ma1280 + ma5120) / 2.0;
      polTxt = StringFormat("POL: D2 cassure %.2f | SL %.2f", st.setupD2.freezeLevel, d2SL);
   }
   
   if(StringLen(polTxt) > 63) polTxt = StringSubstr(polTxt, 0, 63);
   CreateOrUpdateLabel(namePol, subWin, 10, 4, polTxt, polClr);
   
   // --- Ligne 2 : ALIGNEMENT ---
   string aliTxt = "";
   color  aliClr = clrGray;
   
   if(st.aliRibbon == 1)      { aliTxt = "ALI: Alignement Strict Vert"; aliClr = clrForestGreen; }
   else if(st.aliRibbon == 2) { aliTxt = "ALI: Neutre / Maintien Orange"; aliClr = clrDarkOrange; }
   else if(st.aliRibbon == 3) { aliTxt = "ALI: Alignement Strict Rouge"; aliClr = clrFireBrick; }
   else                       { aliTxt = "ALI: Non Aligne"; aliClr = clrGray; }
   
   if(st.tradeAli.active)
   {
      double rAli = (st.tradeAli.dir == 1 ? cPrice - st.tradeAli.entryPrice : st.tradeAli.entryPrice - cPrice) / (st.tradeAli.risk > 0 ? st.tradeAli.risk : 1.0);
      aliTxt = StringFormat("ALI: %s %.2f | SL %.2f | %+.1fR", (st.tradeAli.dir == 1 ? "Achat" : "Vente"), st.tradeAli.entryPrice, st.tradeAli.sl, rAli);
   }
   else if(st.aliFreezeLevel > 0.0 && st.aliArmed)
   {
      double aliSL = (ma1280 + ma5120) / 2.0;
      aliTxt = StringFormat("ALI: Cassure %.2f | SL %.2f", st.aliFreezeLevel, aliSL);
   }
   
   if(StringLen(aliTxt) > 63) aliTxt = StringSubstr(aliTxt, 0, 63);
   CreateOrUpdateLabel(nameAli, subWin, 10, 20, aliTxt, aliClr);
}

void DrawSignal(string id, datetime t, double price, int dir, string text, color clr)
{
   string arrowName = g_prefix + id + "_ARR";
   string textName  = g_prefix + id + "_TXT";
   
   if(ObjectFind(0, arrowName) < 0)
   {
      ObjectCreate(0, arrowName, OBJ_ARROW, 0, t, price);
      ObjectSetInteger(0, arrowName, OBJPROP_ARROWCODE, (dir == 1 ? 233 : 234));
      ObjectSetInteger(0, arrowName, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, arrowName, OBJPROP_WIDTH, 2);
   }
   
   if(ObjectFind(0, textName) < 0)
   {
      ObjectCreate(0, textName, OBJ_TEXT, 0, t, price);
      ObjectSetString(0, textName, OBJPROP_TEXT, text);
      ObjectSetInteger(0, textName, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, textName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, textName, OBJPROP_ANCHOR, (dir == 1 ? ANCHOR_TOP : ANCHOR_BOTTOM));
   }
}

// Correction 5 : Couleur coherente assignee au debut et conservee sans reecrasement
void ExtendSLLine(string id, datetime tStart, datetime tEnd, double sl, color clr)
{
   string name = g_prefix + id + "_SL";
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TREND, 0, tStart, sl, tEnd, sl);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   }
   else
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, tEnd);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 1, sl);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   }
}

//+------------------------------------------------------------------+
//| OnInit                                                           |
//+------------------------------------------------------------------+
int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME, "Paolo_Polarity_Alignment");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   
   g_prefix = "PPA_" + IntegerToString(ChartID()) + "_";
   
   // Plot 1 : Polarity (3 buffers requis pour DRAW_COLOR_HISTOGRAM2)
   SetIndexBuffer(0, BufferPolTop, INDICATOR_DATA);
   SetIndexBuffer(1, BufferPolBottom, INDICATOR_DATA);
   SetIndexBuffer(2, BufferPolColor, INDICATOR_COLOR_INDEX);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpMA4);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   
   // Plot 2 : Alignment (3 buffers requis pour DRAW_COLOR_HISTOGRAM2)
   SetIndexBuffer(3, BufferAliTop, INDICATOR_DATA);
   SetIndexBuffer(4, BufferAliBottom, INDICATOR_DATA);
   SetIndexBuffer(5, BufferAliColor, INDICATOR_COLOR_INDEX);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, InpMA4);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   
   // Handles SMA
   hFast   = iMA(_Symbol, _Period, InpFast, 0, MODE_SMA, PRICE_CLOSE);
   hSignal = iMA(_Symbol, _Period, InpSignal, 0, MODE_SMA, PRICE_CLOSE);
   hMA1    = iMA(_Symbol, _Period, InpMA1, 0, MODE_SMA, PRICE_CLOSE);
   hMA2    = iMA(_Symbol, _Period, InpMA2, 0, MODE_SMA, PRICE_CLOSE);
   hMA3    = iMA(_Symbol, _Period, InpMA3, 0, MODE_SMA, PRICE_CLOSE);
   hMA4    = iMA(_Symbol, _Period, InpMA4, 0, MODE_SMA, PRICE_CLOSE);
   hFilter = iMA(_Symbol, _Period, InpFilterMA, 0, MODE_SMA, PRICE_CLOSE);
   
   if(hFast == INVALID_HANDLE || hSignal == INVALID_HANDLE || hMA1 == INVALID_HANDLE ||
      hMA2 == INVALID_HANDLE || hMA3 == INVALID_HANDLE || hMA4 == INVALID_HANDLE || hFilter == INVALID_HANDLE)
   {
      Print("[PPA] Erreur lors de l'initialisation des handles MA.");
      return(INIT_FAILED);
   }
   
   ArrayResize(g_states, 0);
   g_stateCount = 0;
   
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| OnDeinit                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, g_prefix);
   IndicatorRelease(hFast);
   IndicatorRelease(hSignal);
   IndicatorRelease(hMA1);
   IndicatorRelease(hMA2);
   IndicatorRelease(hMA3);
   IndicatorRelease(hMA4);
   IndicatorRelease(hFilter);
}

//+------------------------------------------------------------------+
//| OnCalculate                                                      |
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
   if(rates_total < InpMA4 + 5) return(0);
   
   int subWin = ChartWindowFind();
   
   double fVal[], sigVal[], m1Val[], m2Val[], m3Val[], m4Val[], filtVal[];
   ArraySetAsSeries(fVal, false);   ArraySetAsSeries(sigVal, false);
   ArraySetAsSeries(m1Val, false);  ArraySetAsSeries(m2Val, false);
   ArraySetAsSeries(m3Val, false);  ArraySetAsSeries(m4Val, false);
   ArraySetAsSeries(filtVal, false);
   
   if(CopyBuffer(hFast, 0, 0, rates_total, fVal) <= 0) return(0);
   if(CopyBuffer(hSignal, 0, 0, rates_total, sigVal) <= 0) return(0);
   if(CopyBuffer(hMA1, 0, 0, rates_total, m1Val) <= 0) return(0);
   if(CopyBuffer(hMA2, 0, 0, rates_total, m2Val) <= 0) return(0);
   if(CopyBuffer(hMA3, 0, 0, rates_total, m3Val) <= 0) return(0);
   if(CopyBuffer(hMA4, 0, 0, rates_total, m4Val) <= 0) return(0);
   
   bool hasFilter = false;
   if(InpFilterMode == FILTER_ON || (InpFilterMode == FILTER_AUTO && _Period == PERIOD_M1))
   {
      if(CopyBuffer(hFilter, 0, 0, rates_total, filtVal) > 0) hasFilter = true;
   }
   
   int startBar = prev_calculated - 1;
   if(startBar < 1)
   {
      startBar = 1;
      ArrayResize(g_states, rates_total);
      g_stateCount = rates_total;
      ZeroMemory(g_states[0]);
   }
   
   if(rates_total > g_stateCount)
   {
      ArrayResize(g_states, rates_total);
      g_stateCount = rates_total;
   }
   
   for(int i = startBar; i < rates_total; i++)
   {
      bool isCurrentBar = (i == rates_total - 1);
      
      // Nettoyage visuel de la barre en cours
      if(isCurrentBar)
      {
         string tempPat = g_prefix + "TEMP_" + IntegerToString((long)time[i]);
         ObjectsDeleteAll(0, tempPat);
      }
      
      // Repartir de l'etat n-1
      BarState st = g_states[i - 1];
      st.time = time[i];
      st.tradeE1.lastExitReason = EXIT_NONE;
      st.tradeD2.lastExitReason = EXIT_NONE;
      st.tradeAli.lastExitReason = EXIT_NONE;
      
      double cOpen  = open[i];
      double cHigh  = high[i];
      double cLow   = low[i];
      double cClose = close[i];
      datetime cTime = time[i];
      
      double maF   = fVal[i];
      double maSig = sigVal[i];
      double ma1   = m1Val[i];
      double ma2   = m2Val[i];
      double ma3   = m3Val[i];
      double ma4   = m4Val[i];
      
      // =================================================================
      // 1. SYSTEME POLARITE : Nuage et Polarite
      // =================================================================
      double cloudTop = MathMax(ma2, MathMax(ma3, ma4));
      double cloudBot = MathMin(ma2, MathMin(ma3, ma4));
      
      int prevPol = st.polState;
      if(maSig > cloudTop) st.polState = 1;
      else if(maSig < cloudBot) st.polState = -1;
      
      bool polChanged = (st.polState != prevPol && prevPol != 0);
      
      if(polChanged)
      {
         // Sortie forcee de E1 et D2 au changement de polarite
         if(st.tradeE1.active)
         {
            st.tradeE1.active = false;
            st.tradeE1.lastExitReason = EXIT_POL_CHANGE;
            double r = (st.tradeE1.dir == 1 ? cClose - st.tradeE1.entryPrice : st.tradeE1.entryPrice - cClose) / (st.tradeE1.risk > 0 ? st.tradeE1.risk : 1.0);
            st.tradeE1.lastExitR = r;
            if(InpShowPOL)
            {
               color cPol1 = (st.tradeE1.dir == 1) ? InpColorPol1Buy : InpColorPol1Sell;
               DrawSignal("P1_OUT_" + IntegerToString((long)cTime), cTime, cClose, -st.tradeE1.dir, StringFormat("POL1 Sortie %+.1fR", r), cPol1);
            }
         }
         if(st.tradeD2.active)
         {
            st.tradeD2.active = false;
            st.tradeD2.lastExitReason = EXIT_POL_CHANGE;
            double r = (st.tradeD2.dir == 1 ? cClose - st.tradeD2.entryPrice : st.tradeD2.entryPrice - cClose) / (st.tradeD2.risk > 0 ? st.tradeD2.risk : 1.0);
            st.tradeD2.lastExitR = r;
            if(InpShowPOL)
            {
               color cPol2 = (st.tradeD2.dir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
               DrawSignal("P2_OUT_" + IntegerToString((long)cTime), cTime, cClose, -st.tradeD2.dir, StringFormat("POL2 Sortie %+.1fR", r), cPol2);
            }
         }
         
         st.prevExt = st.curExt;
         st.curExt  = (st.polState == 1) ? cHigh : cLow;
         
         // Remise a zero des setups
         st.setupE1.freezeLevel = 0.0;
         st.setupE1.entriesCount = 0;
         st.setupE1.extPrice = (st.polState == 1) ? cHigh : cLow;
         
         st.setupD2.freezeLevel = 0.0;
         st.setupD2.entriesCount = 0;
         st.setupD2.extPrice = (st.polState == 1) ? cHigh : cLow;
         st.d2_vu = false;
         st.d2_profond = false;
         st.d2_realigne = false;
      }
      else
      {
         if(st.polState == 1) st.curExt = MathMax(st.curExt, cHigh);
         else if(st.polState == -1) st.curExt = MathMin(st.curExt, cLow);
      }
      
      // =================================================================
      // CORRECTION 1 : VERIFIER LES STOPS (E1 & D2) AVANT LES ENTREES
      // =================================================================
      if(st.tradeE1.active && cTime > st.tradeE1.entryTime)
      {
         bool slHit = (st.tradeE1.dir == 1 && cLow <= st.tradeE1.sl) || (st.tradeE1.dir == -1 && cHigh >= st.tradeE1.sl);
         if(slHit)
         {
            st.tradeE1.active = false;
            st.tradeE1.lastExitReason = EXIT_SL;
            st.tradeE1.lastExitR = -1.0;
            double exitP = (st.tradeE1.dir == 1) ? MathMin(cOpen, st.tradeE1.sl) : MathMax(cOpen, st.tradeE1.sl);
            if(InpShowPOL)
            {
               color cPol1 = (st.tradeE1.dir == 1) ? InpColorPol1Buy : InpColorPol1Sell;
               DrawSignal("P1_SL_" + IntegerToString((long)cTime), cTime, exitP, -st.tradeE1.dir, "POL1 Stop -1.0R", cPol1);
               ExtendSLLine(st.tradeE1.lineId, st.tradeE1.entryTime, cTime, st.tradeE1.sl, cPol1);
            }
         }
         else if(InpShowPOL)
         {
            color cPol1 = (st.tradeE1.dir == 1) ? InpColorPol1Buy : InpColorPol1Sell;
            ExtendSLLine(st.tradeE1.lineId, st.tradeE1.entryTime, cTime, st.tradeE1.sl, cPol1);
         }
      }
      
      if(st.tradeD2.active && cTime > st.tradeD2.entryTime)
      {
         bool slHit = (st.tradeD2.dir == 1 && cLow <= st.tradeD2.sl) || (st.tradeD2.dir == -1 && cHigh >= st.tradeD2.sl);
         if(slHit)
         {
            st.tradeD2.active = false;
            st.tradeD2.lastExitReason = EXIT_SL;
            st.tradeD2.lastExitR = -1.0;
            double exitP = (st.tradeD2.dir == 1) ? MathMin(cOpen, st.tradeD2.sl) : MathMax(cOpen, st.tradeD2.sl);
            if(InpShowPOL)
            {
               color cPol2 = (st.tradeD2.dir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
               DrawSignal("P2_SL_" + IntegerToString((long)cTime), cTime, exitP, -st.tradeD2.dir, "POL2 Stop -1.0R", cPol2);
               ExtendSLLine(st.tradeD2.lineId, st.tradeD2.entryTime, cTime, st.tradeD2.sl, cPol2);
            }
         }
         else if(InpShowPOL)
         {
            color cPol2 = (st.tradeD2.dir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
            ExtendSLLine(st.tradeD2.lineId, st.tradeD2.entryTime, cTime, st.tradeD2.sl, cPol2);
         }
      }
      
      // =================================================================
      // 2. LOGIQUE D2 (FLAGS MIS A JOUR AVANT AU_DESSUS)
      // =================================================================
      bool strictBull = (ma1 > ma2 && ma2 > ma3 && ma3 > ma4);
      bool strictBear = (ma1 < ma2 && ma2 < ma3 && ma3 < ma4);
      
      if(st.polState == 1)
      {
         if(strictBull && !st.d2_profond) st.d2_vu = true;
         if(st.d2_vu && ma1 < ma3 && ma2 < ma3) { st.d2_profond = true; st.d2_realigne = false; }
         if(st.d2_profond && strictBull) st.d2_realigne = true;
      }
      else if(st.polState == -1)
      {
         if(strictBear && !st.d2_profond) st.d2_vu = true;
         if(st.d2_vu && ma1 > ma3 && ma2 > ma3) { st.d2_profond = true; st.d2_realigne = false; }
         if(st.d2_profond && strictBear) st.d2_realigne = true;
      }
      
      // Condition Filtre MM81920
      bool filterOk = true;
      if(hasFilter && ArraySize(filtVal) > i && filtVal[i] > 0)
      {
         if(st.polState == 1 && cClose <= filtVal[i]) filterOk = false;
         if(st.polState == -1 && cClose >= filtVal[i]) filterOk = false;
      }
      else if(hasFilter) filterOk = false;
      
      bool auDessus = (st.polState == 1) ? (maF > cloudTop && maSig > cloudTop) : (st.polState == -1 ? (maF < cloudBot && maSig < cloudBot) : false);
      
      // =================================================================
      // 3. PROCESS E1 PULLBACK & ENTREE
      // =================================================================
      if(!auDessus)
      {
         st.setupE1.freezeLevel = 0.0;
         st.setupE1.extPrice = (st.polState == 1) ? cHigh : cLow;
      }
      else
      {
         if(st.polState == 1)
         {
            if(maF > maSig && st.setupE1.freezeLevel == 0.0)
               st.setupE1.extPrice = MathMax(st.setupE1.extPrice, cHigh);
            else if(st.setupE1.freezeLevel == 0.0)
               st.setupE1.freezeLevel = st.setupE1.extPrice;
         }
         else if(st.polState == -1)
         {
            if(maF < maSig && st.setupE1.freezeLevel == 0.0)
               st.setupE1.extPrice = MathMin(st.setupE1.extPrice, cLow);
            else if(st.setupE1.freezeLevel == 0.0)
               st.setupE1.freezeLevel = st.setupE1.extPrice;
         }
         
         // Tentative d'entree E1
         if(st.setupE1.freezeLevel > 0.0 && !st.tradeE1.active && st.setupE1.entriesCount < 2 && filterOk && st.prevExt > 0.0)
         {
            bool breakout = (st.polState == 1 && cHigh > st.setupE1.freezeLevel) || (st.polState == -1 && cLow < st.setupE1.freezeLevel);
            if(breakout)
            {
               double entryP = (st.polState == 1) ? MathMax(cOpen, st.setupE1.freezeLevel) : MathMin(cOpen, st.setupE1.freezeLevel);
               double slP    = st.prevExt;
               double riskDist = MathAbs(entryP - slP);
               double minSL  = entryP * (InpMinSLPercent / 100.0);
               
               // CORRECTION 2 : Remettre extPrice sur la barre courante apres tentative
               st.setupE1.freezeLevel = 0.0;
               st.setupE1.extPrice = (st.polState == 1) ? cHigh : cLow;
               
               if(riskDist <= 0 || riskDist < minSL || (st.polState == 1 && slP >= entryP) || (st.polState == -1 && slP <= entryP))
               {
                  if(InpShowPOL) DrawSignal("P1_IGN_" + IntegerToString((long)cTime), cTime, entryP, st.polState, "POL1 Ignore", clrGray);
               }
               else
               {
                  st.tradeE1.active = true;
                  st.tradeE1.dir = st.polState;
                  st.tradeE1.entryTime = cTime;
                  st.tradeE1.entryPrice = entryP;
                  st.tradeE1.sl = slP;
                  st.tradeE1.risk = riskDist;
                  st.tradeE1.lineId = "P1_TR_" + IntegerToString((long)cTime);
                  st.setupE1.entriesCount++;
                  
                  if(InpShowPOL)
                  {
                     color cPol1 = (st.tradeE1.dir == 1) ? InpColorPol1Buy : InpColorPol1Sell;
                     DrawSignal("P1_IN_" + IntegerToString((long)cTime), cTime, entryP, st.polState, StringFormat("POL1 %s %.2f", (st.polState == 1 ? "Achat" : "Vente"), entryP), cPol1);
                     ExtendSLLine(st.tradeE1.lineId, cTime, cTime, slP, cPol1);
                  }
               }
            }
         }
      }
      
      // =================================================================
      // 4. PROCESS D2 PULLBACK & ENTREE
      // =================================================================
      if(!auDessus)
      {
         st.setupD2.freezeLevel = 0.0;
         st.setupD2.extPrice = (st.polState == 1) ? cHigh : cLow;
      }
      else
      {
         if(st.polState == 1)
         {
            if(maF > maSig && st.setupD2.freezeLevel == 0.0)
               st.setupD2.extPrice = MathMax(st.setupD2.extPrice, cHigh);
            else if(st.setupD2.freezeLevel == 0.0)
               st.setupD2.freezeLevel = st.setupD2.extPrice;
         }
         else if(st.polState == -1)
         {
            if(maF < maSig && st.setupD2.freezeLevel == 0.0)
               st.setupD2.extPrice = MathMin(st.setupD2.extPrice, cLow);
            else if(st.setupD2.freezeLevel == 0.0)
               st.setupD2.freezeLevel = st.setupD2.extPrice;
         }
         
         // CORRECTION 3 : st.prevExt > 0.0 ajoute a la condition d'entree D2
         if(st.setupD2.freezeLevel > 0.0 && !st.tradeD2.active && st.setupD2.entriesCount < 2 && filterOk &&
            st.prevExt > 0.0 && st.d2_profond && st.d2_realigne)
         {
            bool breakout = (st.polState == 1 && cHigh > st.setupD2.freezeLevel) || (st.polState == -1 && cLow < st.setupD2.freezeLevel);
            if(breakout)
            {
               double entryP = (st.polState == 1) ? MathMax(cOpen, st.setupD2.freezeLevel) : MathMin(cOpen, st.setupD2.freezeLevel);
               double slP    = (ma3 + ma4) / 2.0;
               double riskDist = MathAbs(entryP - slP);
               double minSL  = entryP * (InpMinSLPercent / 100.0);
               
               // CORRECTION 2 : Remettre extPrice apres tentative D2
               st.setupD2.freezeLevel = 0.0;
               st.setupD2.extPrice = (st.polState == 1) ? cHigh : cLow;
               
               if(riskDist <= 0 || riskDist < minSL || (st.polState == 1 && slP >= entryP) || (st.polState == -1 && slP <= entryP))
               {
                  if(InpShowPOL) DrawSignal("P2_IGN_" + IntegerToString((long)cTime), cTime, entryP, st.polState, "POL2 Ignore", clrGray);
               }
               else
               {
                  st.tradeD2.active = true;
                  st.tradeD2.dir = st.polState;
                  st.tradeD2.entryTime = cTime;
                  st.tradeD2.entryPrice = entryP;
                  st.tradeD2.sl = slP;
                  st.tradeD2.risk = riskDist;
                  st.tradeD2.lineId = "P2_TR_" + IntegerToString((long)cTime);
                  st.setupD2.entriesCount++;
                  
                  st.d2_profond = false;
                  st.d2_realigne = false;
                  
                  if(InpShowPOL)
                  {
                     color cPol2 = (st.tradeD2.dir == 1) ? InpColorPol2Buy : InpColorPol2Sell;
                     DrawSignal("P2_IN_" + IntegerToString((long)cTime), cTime, entryP, st.polState, StringFormat("POL2 %s %.2f", (st.polState == 1 ? "Achat" : "Vente"), entryP), cPol2);
                     ExtendSLLine(st.tradeD2.lineId, cTime, cTime, slP, cPol2);
                  }
               }
            }
         }
      }
      
      // =================================================================
      // 5. SYSTEME ALIGNEMENT (REGLES STRICTES PAOLO_MA_ALIGNMENT)
      // =================================================================
      bool aliStrictBuy  = (ma1 > ma2 && ma2 > ma3 && ma3 > ma4);
      bool aliStrictSell = (ma1 < ma2 && ma2 < ma3 && ma3 < ma4);
      
      bool aliDeepBuy  = (ma1 < ma3 && ma2 < ma3) || (ma3 < ma4);
      bool aliDeepSell = (ma1 > ma3 && ma2 > ma3) || (ma3 > ma4);
      
      if(aliStrictBuy)       st.aliRibbon = 1;
      else if(aliStrictSell) st.aliRibbon = 3;
      else
      {
         if(st.aliRibbon == 1 && aliDeepBuy)       st.aliRibbon = 2; // Orange
         else if(st.aliRibbon == 3 && aliDeepSell) st.aliRibbon = 2; // Orange
      }
      
      // Armement Alignement
      if(!st.tradeAli.active)
      {
         if(aliStrictBuy)
         {
            st.aliArmed = true;
            st.aliArmDir = 1;
         }
         else if(aliStrictSell)
         {
            st.aliArmed = true;
            st.aliArmDir = -1;
         }
         else if(!aliStrictBuy && !aliStrictSell && st.aliFreezeLevel == 0.0)
         {
            st.aliArmed = false;
         }
      }
      
      // Pullback 5/20 pour Alignement
      if(st.aliArmed && !st.tradeAli.active)
      {
         if(st.aliArmDir == 1)
         {
            if(maF > maSig && st.aliFreezeLevel == 0.0)
               st.aliExtPrice = MathMax(st.aliExtPrice, cHigh);
            else if(st.aliFreezeLevel == 0.0)
               st.aliFreezeLevel = st.aliExtPrice;
         }
         else if(st.aliArmDir == -1)
         {
            if(maF < maSig && st.aliFreezeLevel == 0.0)
               st.aliExtPrice = MathMin(st.aliExtPrice, cLow);
            else if(st.aliFreezeLevel == 0.0)
               st.aliFreezeLevel = st.aliExtPrice;
         }
         
         // Cassure Alignement
         if(st.aliFreezeLevel > 0.0)
         {
            bool aliBreak = (st.aliArmDir == 1 && cHigh > st.aliFreezeLevel) || (st.aliArmDir == -1 && cLow < st.aliFreezeLevel);
            if(aliBreak)
            {
               double entryP = (st.aliArmDir == 1) ? MathMax(cOpen, st.aliFreezeLevel) : MathMin(cOpen, st.aliFreezeLevel);
               double slP    = (ma3 + ma4) / 2.0;
               double riskDist = MathAbs(entryP - slP);
               double minSL  = entryP * (InpMinSLPercent / 100.0);
               
               st.aliFreezeLevel = 0.0;
               st.aliArmed = false;
               st.aliExtPrice = (st.aliArmDir == 1) ? cHigh : cLow;
               
               if(riskDist > 0 && riskDist >= minSL && ((st.aliArmDir == 1 && slP < entryP) || (st.aliArmDir == -1 && slP > entryP)))
               {
                  st.tradeAli.active = true;
                  st.tradeAli.dir = st.aliArmDir;
                  st.tradeAli.entryTime = cTime;
                  st.tradeAli.entryPrice = entryP;
                  st.tradeAli.sl = slP;
                  st.tradeAli.risk = riskDist;
                  st.tradeAli.lineId = "AL_TR_" + IntegerToString((long)cTime);
                  
                  if(InpShowALI)
                  {
                     color cAli = (st.tradeAli.dir == 1) ? InpColorAliBuy : InpColorAliSell;
                     DrawSignal("AL_IN_" + IntegerToString((long)cTime), cTime, entryP, st.tradeAli.dir, StringFormat("ALI %s %.2f", (st.tradeAli.dir == 1 ? "Achat" : "Vente"), entryP), cAli);
                     ExtendSLLine(st.tradeAli.lineId, cTime, cTime, slP, cAli);
                  }
               }
            }
         }
      }
      
      // Sortie Trade Alignement
      if(st.tradeAli.active && cTime > st.tradeAli.entryTime)
      {
         bool slHit = (st.tradeAli.dir == 1 && cLow <= st.tradeAli.sl) || (st.tradeAli.dir == -1 && cHigh >= st.tradeAli.sl);
         if(slHit)
         {
            st.tradeAli.active = false;
            st.tradeAli.lastExitReason = EXIT_SL;
            st.tradeAli.lastExitR = -1.0;
            double exitP = (st.tradeAli.dir == 1) ? MathMin(cOpen, st.tradeAli.sl) : MathMax(cOpen, st.tradeAli.sl);
            if(InpShowALI)
            {
               color cAli = (st.tradeAli.dir == 1) ? InpColorAliBuy : InpColorAliSell;
               DrawSignal("AL_SL_" + IntegerToString((long)cTime), cTime, exitP, -st.tradeAli.dir, "ALI Stop -1.0R", cAli);
               ExtendSLLine(st.tradeAli.lineId, st.tradeAli.entryTime, cTime, st.tradeAli.sl, cAli);
            }
         }
         else if(st.aliRibbon == 2 || (st.tradeAli.dir == 1 && st.aliRibbon == 3) || (st.tradeAli.dir == -1 && st.aliRibbon == 1))
         {
            st.tradeAli.active = false;
            ENUM_EXIT_REASON reason = ((ma3 < ma4 && st.tradeAli.dir == 1) || (ma3 > ma4 && st.tradeAli.dir == -1)) ? EXIT_ORANGE_CROSS : EXIT_ORANGE_DEEP;
            st.tradeAli.lastExitReason = reason;
            double r = (st.tradeAli.dir == 1 ? cClose - st.tradeAli.entryPrice : st.tradeAli.entryPrice - cClose) / (st.tradeAli.risk > 0 ? st.tradeAli.risk : 1.0);
            st.tradeAli.lastExitR = r;
            if(InpShowALI)
            {
               color cAli = (st.tradeAli.dir == 1) ? InpColorAliBuy : InpColorAliSell;
               DrawSignal("AL_OUT_" + IntegerToString((long)cTime), cTime, cClose, -st.tradeAli.dir, StringFormat("ALI %+.1fR", r), cAli);
               ExtendSLLine(st.tradeAli.lineId, st.tradeAli.entryTime, cTime, st.tradeAli.sl, cAli);
            }
         }
         else if(InpShowALI)
         {
            color cAli = (st.tradeAli.dir == 1) ? InpColorAliBuy : InpColorAliSell;
            ExtendSLLine(st.tradeAli.lineId, st.tradeAli.entryTime, cTime, st.tradeAli.sl, cAli);
         }
      }
      
      // Assignation Buffers Histogramme 2 (Top, Bottom, Color)
      BufferPolTop[i]    = 1.5;
      BufferPolBottom[i] = 1.1;
      BufferPolColor[i]  = (st.polState == 1) ? 1 : (st.polState == -1 ? 2 : 0);
      
      BufferAliTop[i]    = 1.0;
      BufferAliBottom[i] = 0.0;
      BufferAliColor[i]  = (st.aliRibbon == 1) ? 1 : (st.aliRibbon == 2 ? 2 : (st.aliRibbon == 3 ? 3 : 0));
      
      // Sauvegarde etat
      g_states[i] = st;
      
      // =================================================================
      // CORRECTION 4 : GESTION DES ALERTES INDEPENDANTES PAR EVENEMENT
      // =================================================================
      if(i == rates_total - 2 && InpAlerts && time[i] != g_lastAlertTime)
      {
         BarState stPrior = g_states[i - 1];
         BarState stClosed = g_states[i];
         
         // 1. [POL] Inversion de polarite
         if(stClosed.polState != stPrior.polState && stPrior.polState != 0)
         {
            string msg = StringFormat("[POL] Inversion Polarite %s sur %s", (stClosed.polState == 1 ? "Haussiere" : "Vendeuse"), _Symbol);
            Alert(msg);
            if(InpEnablePush) SendNotification(msg);
         }
         
         // 2. [POL1] Evenements
         if(!stPrior.tradeE1.active && stClosed.tradeE1.active)
         {
            string msg = StringFormat("[POL1] Entree %s @ %.2f | SL %.2f", (stClosed.tradeE1.dir == 1 ? "ACHAT" : "VENTE"), stClosed.tradeE1.entryPrice, stClosed.tradeE1.sl);
            Alert(msg);
            if(InpEnablePush) SendNotification(msg);
         }
         if(stPrior.tradeE1.active && !stClosed.tradeE1.active)
         {
            string msg = "";
            if(stClosed.tradeE1.lastExitReason == EXIT_SL)
               msg = StringFormat("[POL1] Stop -1.0R sur %s", _Symbol);
            else if(stClosed.tradeE1.lastExitReason == EXIT_POL_CHANGE)
               msg = StringFormat("[POL1] Sortie +%.1fR sur %s", stClosed.tradeE1.lastExitR, _Symbol);
            
            if(msg != "") { Alert(msg); if(InpEnablePush) SendNotification(msg); }
         }
         
         // 3. [POL2] Evenements
         if(!stPrior.tradeD2.active && stClosed.tradeD2.active)
         {
            string msg = StringFormat("[POL2] Entree %s @ %.2f | SL %.2f", (stClosed.tradeD2.dir == 1 ? "ACHAT" : "VENTE"), stClosed.tradeD2.entryPrice, stClosed.tradeD2.sl);
            Alert(msg);
            if(InpEnablePush) SendNotification(msg);
         }
         if(stPrior.tradeD2.active && !stClosed.tradeD2.active)
         {
            string msg = "";
            if(stClosed.tradeD2.lastExitReason == EXIT_SL)
               msg = StringFormat("[POL2] Stop -1.0R sur %s", _Symbol);
            else if(stClosed.tradeD2.lastExitReason == EXIT_POL_CHANGE)
               msg = StringFormat("[POL2] Sortie +%.1fR sur %s", stClosed.tradeD2.lastExitR, _Symbol);
            
            if(msg != "") { Alert(msg); if(InpEnablePush) SendNotification(msg); }
         }
         
         // 4. [ALI] Evenements
         if(!stPrior.tradeAli.active && stClosed.tradeAli.active)
         {
            string msg = StringFormat("[ALI] Entree %s @ %.2f | SL %.2f", (stClosed.tradeAli.dir == 1 ? "ACHAT" : "VENTE"), stClosed.tradeAli.entryPrice, stClosed.tradeAli.sl);
            Alert(msg);
            if(InpEnablePush) SendNotification(msg);
         }
         if(stPrior.tradeAli.active && !stClosed.tradeAli.active)
         {
            string msg = "";
            if(stClosed.tradeAli.lastExitReason == EXIT_SL)
               msg = StringFormat("[ALI] Stop -1.0R sur %s", _Symbol);
            else if(stClosed.tradeAli.lastExitReason == EXIT_ORANGE_DEEP)
               msg = StringFormat("[ALI] Sortie ruban orange (pullback profond) %+.1fR sur %s", stClosed.tradeAli.lastExitR, _Symbol);
            else if(stClosed.tradeAli.lastExitReason == EXIT_ORANGE_CROSS)
               msg = StringFormat("[ALI] Sortie ruban orange (croisement 1280-5120) %+.1fR sur %s", stClosed.tradeAli.lastExitR, _Symbol);
            
            if(msg != "") { Alert(msg); if(InpEnablePush) SendNotification(msg); }
         }
         
         g_lastAlertTime = time[i];
      }
      
      // Rafraichissement labels sur tick courant
      if(isCurrentBar)
      {
         UpdateStatusLabels(subWin, st, cClose, ma3, ma4);
      }
   }
   
   return(rates_total);
}
//+------------------------------------------------------------------+
