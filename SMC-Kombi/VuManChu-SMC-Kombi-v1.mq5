//+------------------------------------------------------------------+
//|                                        VuManChu-SMC-Kombi-v1.mq5 |
//|           VuManChu B Divergences V13 + SMC Lite für MetaTrader 5 |
//+------------------------------------------------------------------+
// Verbindet zwei Indikatoren: Ein Signal gibt es nur, wenn beide übereinstimmen.
//
//   VuManChu (Fassung "VuManChu-Cipher-B-V13") löst aus: BUY, BUY Div, GOLD, SELL, SELL Div ...
//   SMC Lite (Fassung "SMCLite_v1") muss an derselben Kerze zustimmen. Die Regel ist einstellbar:
//      Zone      Long nur an einer Demand-Zone, Short nur an einer Supply-Zone (Standard)
//      BOS       der letzte Bruch einer Zone zeigt in die Signalrichtung
//      Struktur  letztes Hoch und Tief sind HH + HL (Long) oder LH + LL (Short)
//      und Mischungen daraus. "Aus" = alle VuManChu-Signale wie in V13.
//   Das gilt für Labels, Positions-Boxen, beide Tabellen, die Alarme 1 bis 3 und die Buffer 0, 1, 11 und 12.
//   Eine Zone zählt erst ab der Kerze, an der sie wirklich feststand. Es gibt also keinen Blick in die Zukunft.
//
// Der Indikator läuft im eigenen Fenster und zeichnet Zonen, Labels, Positions-Boxen und Tabellen in den Preis-Chart.
// VuManChu-Cipher-B-V13 und SMCLite_v1 müssen dafür nicht geladen sein.
//
// BUFFER FÜR EAs (iCustom + CopyBuffer, ab Kerze 1 lesen, denn Kerze 0 kann sich noch ändern):
//    0 Long-Signal                 1 Short-Signal                  beide stimmen überein: Signal = 1, sonst 0
//    2 Buy klein    3 BUY groß     4 BUY Div     5 GOLD      6 Sommi Long      (nur VuManChu, ohne SMC Lite)
//    7 Sell klein   8 SELL groß    9 SELL Div   10 Sommi Short
//   11 Div-Vorwarnung Long        12 Div-Vorwarnung Short
//   13 WT1   14 WT2   15 Fast WT   16 Money Flow   17 RSI   18 Stoch K   19 Stoch D   20 Schaff TC
//   21 SMC Lite stimmt Long zu    22 SMC Lite stimmt Short zu     (nach der gewählten Regel)
//   Alle Signale stehen an der Kerze, an der sie wirklich feststanden (Div und Gold also 2 Kerzen nach dem Punkt).
//   Sommi (6 und 10) wird gerechnet, wenn es irgendwo eingeschaltet ist, und immer, wenn ein EA den Indikator lädt.
//
// AUS EINEM EA LADEN:
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v1",true);          // true = nur rechnen, nichts zeichnen
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v1",true,"",1);     // dasselbe mit Regel 1 = BOS
//   Weitere Einstellungen folgen in der Reihenfolge der Liste unten. MT5 zählt dabei jede Überschrift (input group)
//   als eigenen Text-Parameter mit: dort "" übergeben.
//
// CIRCLES & TRIANGLES (aus dem VuManChu-Original):
//    - LITTLE CIRCLE: bei allen WaveTrend-Kreuzungen.
//    - GREEN CIRCLE: WaveTrend im Oversold-Bereich und nach oben gekreuzt (bullish).
//    - RED CIRCLE: WaveTrend im Overbought-Bereich und nach unten gekreuzt (bearish).
//    - GOLD/ORANGE CIRCLE: RSI < 20, WaveTrend <= -80 und nach guter bullisher Divergenz nach oben gekreuzt.
//    - Keiner dieser Kreise ist ein sicheres Handelssignal.
//
// VuManChu: Original (Pine v4) von vumanchu. Danke an dynausmaux, falconCoin, LazyBear, RicardoSantos, LucemAnb und
// andreholanda73, auf deren Code das Original aufbaut. QQE-Filter nach "QQE MOD" von Mihkel00.
// SMC Lite: "FluidTrades - SMC Lite" (Pine v5) von Pmgjiv.
// Lizenz: Mozilla Public License 2.0 (https://mozilla.org/MPL/2.0/)
//+------------------------------------------------------------------+
#property copyright   "Originale (TradingView): VuManChu Cipher B von vumanchu, FluidTrades - SMC Lite von Pmgjiv"
#property link        "https://mozilla.org/MPL/2.0/"
#property version     "1.00"
#property description "VuManChu B Divergences V13 + SMC Lite in einem Indikator"
#property description "Signal nur, wenn beide übereinstimmen: VuManChu löst aus, SMC Lite (Zone, BOS oder Struktur) stimmt zu."
#property description "Kein sicheres Handelssignal, keine Anlageberatung."
#property indicator_separate_window
#property indicator_buffers 59
#property indicator_plots   52

//--- 1 bis 23: Signale und Werte (nur Datenfenster und EAs, werden nicht gezeichnet)
#property indicator_type1  DRAW_NONE
#property indicator_label1 "Long-Signal (beide)"
#property indicator_type2  DRAW_NONE
#property indicator_label2 "Short-Signal (beide)"
#property indicator_type3  DRAW_NONE
#property indicator_label3 "Buy klein"
#property indicator_type4  DRAW_NONE
#property indicator_label4 "BUY"
#property indicator_type5  DRAW_NONE
#property indicator_label5 "BUY Div"
#property indicator_type6  DRAW_NONE
#property indicator_label6 "GOLD"
#property indicator_type7  DRAW_NONE
#property indicator_label7 "Sommi Long"
#property indicator_type8  DRAW_NONE
#property indicator_label8 "Sell klein"
#property indicator_type9  DRAW_NONE
#property indicator_label9 "SELL"
#property indicator_type10 DRAW_NONE
#property indicator_label10 "SELL Div"
#property indicator_type11 DRAW_NONE
#property indicator_label11 "Sommi Short"
#property indicator_type12 DRAW_NONE
#property indicator_label12 "Vorwarnung Long"
#property indicator_type13 DRAW_NONE
#property indicator_label13 "Vorwarnung Short"
#property indicator_type14 DRAW_NONE
#property indicator_label14 "WT1"
#property indicator_type15 DRAW_NONE
#property indicator_label15 "WT2"
#property indicator_type16 DRAW_NONE
#property indicator_label16 "Fast WT"
#property indicator_type17 DRAW_NONE
#property indicator_label17 "Money Flow"
#property indicator_type18 DRAW_NONE
#property indicator_label18 "RSI"
#property indicator_type19 DRAW_NONE
#property indicator_label19 "Stoch K"
#property indicator_type20 DRAW_NONE
#property indicator_label20 "Stoch D"
#property indicator_type21 DRAW_NONE
#property indicator_label21 "Schaff TC"
#property indicator_type22 DRAW_NONE
#property indicator_label22 "SMC Long"
#property indicator_type23 DRAW_NONE
#property indicator_label23 "SMC Short"
//--- 24 bis 52: Zeichnung für die Darstellung "Einfach"
#property indicator_type24 DRAW_FILLING
#property indicator_type25 DRAW_FILLING
#property indicator_type26 DRAW_FILLING
#property indicator_type27 DRAW_COLOR_HISTOGRAM
#property indicator_type28 DRAW_LINE
#property indicator_type29 DRAW_FILLING
#property indicator_type30 DRAW_LINE
#property indicator_type31 DRAW_LINE
#property indicator_type32 DRAW_LINE
#property indicator_type33 DRAW_LINE
#property indicator_type34 DRAW_COLOR_LINE
#property indicator_type35 DRAW_LINE
#property indicator_type36 DRAW_LINE
#property indicator_type37 DRAW_LINE
#property indicator_type38 DRAW_LINE
#property indicator_type39 DRAW_LINE
#property indicator_type40 DRAW_LINE
#property indicator_type41 DRAW_LINE
#property indicator_type42 DRAW_LINE
#property indicator_type43 DRAW_ARROW
#property indicator_type44 DRAW_ARROW
#property indicator_type45 DRAW_ARROW
#property indicator_type46 DRAW_ARROW
#property indicator_type47 DRAW_COLOR_ARROW
#property indicator_type48 DRAW_ARROW
#property indicator_type49 DRAW_ARROW
#property indicator_type50 DRAW_ARROW
#property indicator_type51 DRAW_ARROW
#property indicator_type52 DRAW_ARROW

//+------------------------------------------------------------------+
//| Auswahllisten                                                    |
//+------------------------------------------------------------------+
enum ENUM_SMC_REGEL
  {
   SMC_ZONE = 0,        // Zone: Long an Demand, Short an Supply
   SMC_BOS,             // BOS: letzter Bruch in Signalrichtung
   SMC_ODER,            // Zone oder BOS
   SMC_UND,             // Zone und BOS
   SMC_STRUKTUR,        // Struktur: HH + HL = Long, LH + LL = Short
   SMC_ZONE_STRUKTUR,   // Zone und Struktur
   SMC_BOS_STRUKTUR,    // BOS und Struktur
   SMC_ALLE,            // Zone, BOS und Struktur
   SMC_AUS              // Aus (alle VuManChu-Signale)
  };
enum ENUM_SMC_LIVE
  {
   SMC_LIVE = 0,        // Wie TradingView (laufende Kerze zählt mit)
   SMC_FEST             // Nur geschlossene Kerzen (nichts verschwindet wieder)
  };
enum ENUM_CB_LOOK
  {
   LOOK_STD = 0,        // VuManChu (Standard)
   LOOK_MCB = 1         // MCB
  };
enum ENUM_CB_RENDER
  {
   REND_TV  = 0,        // Wie TradingView (mit Transparenz)
   REND_MT5 = 1         // Einfach (normale MT5-Linien und Flächen)
  };
enum ENUM_CB_SRC
  {
   SRC_OPEN = 0,        // open
   SRC_HIGH,            // high
   SRC_LOW,             // low
   SRC_CLOSE,           // close
   SRC_HL2,             // hl2
   SRC_HLC3,            // hlc3
   SRC_OHLC4,           // ohlc4
   SRC_HLCC4            // hlcc4
  };
enum ENUM_CB_SOMMI
  {
   SOM_REAL = 0,        // Realistisch (nur was bei Kerzenschluss bekannt war)
   SOM_TV   = 1         // Wie TradingView im Verlauf (kennt schon die ganze Kerze)
  };
enum ENUM_CB_SIZE
  {
   SZ_TINY = 0,         // sehr klein
   SZ_SMALL,            // klein
   SZ_NORMAL,           // normal
   SZ_LARGE             // groß
  };
enum ENUM_CB_DIVANZ
  {
   DIV_PKT = 0,         // Nur am Punkt (rückwirkend)
   DIV_FIX,             // Nur wo es feststeht
   DIV_BEI              // Beide, verbunden
  };
enum ENUM_CB_FR
  {
   FR_AUS = 0,          // Aus
   FR_WARN,             // Als Vorwarnung zeigen (?)
   FR_SIG               // Als Signal nutzen
  };
enum ENUM_CB_SU
  {
   SU_AUS = 0,          // Aus
   SU_WARN,             // Als Vorwarnung zeigen (%)
   SU_SIG               // Als Signal nutzen
  };
enum ENUM_CB_QQE
  {
   QQE_BALKEN = 0,      // Blaue/Rote Balken
   QQE_NULL             // Histogramm über/unter 0
  };
enum ENUM_CB_SL
  {
   SLM_SWING = 0,       // Swing-Hoch/Tief
   SLM_SIG,             // Hoch/Tief der Signalkerze
   SLM_SLEN,            // Länge der Signalkerze
   SLM_ELEN,            // Länge der Einstiegskerze
   SLM_ATR              // ATR
  };
enum ENUM_CB_POS
  {
   POS_OL = 0,          // oben links
   POS_OM,              // oben Mitte
   POS_OR,              // oben rechts
   POS_ML,              // Mitte links
   POS_MR,              // Mitte rechts
   POS_UL,              // unten links
   POS_UM,              // unten Mitte
   POS_UR               // unten rechts
  };
enum ENUM_CB_ALWANN
  {
   AL_SCHLUSS = 0,      // Bei Kerzenschluss (Signal steht fest)
   AL_SOFORT            // Sofort, 1x pro Kerze (Signal kann wieder verschwinden)
  };

//+------------------------------------------------------------------+
//| Einstellungen                                                    |
//+------------------------------------------------------------------+
input bool             InpOnlyCalc    = false;        // Nur rechnen, nichts zeichnen (für EAs)

input group "Kombi: Wann stimmen beide überein?"
input ENUM_SMC_REGEL   InpSmcRegel    = SMC_ZONE;     // SMC Lite muss zustimmen durch
input int              InpSmcKerzen   = 5;            // Zone: berührt in den letzten X Kerzen (1 = nur Signalkerze)
input double           InpSmcTol      = 0.0;          // Zone: auch knapp davor, bis x ATR (0 = muss berühren)
input int              InpSmcBosMax   = 0;            // BOS: nur in den letzten X Kerzen (0 = egal wie alt)
input bool             InpSmcPunkte   = false;        // Große Punkte unten auch nur zeigen, wenn beide übereinstimmen

input group "SMC Lite: Berechnung"
input int              InpSwingLength = 10;           // Swing High/Low Länge (1-50)
input int              InpHistory     = 20;           // Anzahl Zonen je Seite (5-50)
input double           InpBoxWidth    = 2.5;          // Supply/Demand Zonenhöhe (1-10)

input group "SMC Lite: Anzeige"
input bool             InpSmcShow     = true;         // Zonen und BOS anzeigen
input ENUM_SMC_LIVE    InpCalcMode    = SMC_LIVE;     // Zonen und BOS zeichnen
input bool             InpShowSwings  = false;        // HH/LH/HL/LL anzeigen
input bool             InpShowZigZag  = false;        // ZigZag anzeigen
input int              InpFontSize    = 8;            // Schriftgröße

input group "SMC Lite: Farben (Transparenz: 0 = deckend, 100 = unsichtbar)"
input color            InpSupplyColor = C'237,237,237'; // Supply Farbe
input int              InpSupplyTransp= 70;           // Supply Transparenz %
input color            InpSupplyOutline=clrWhite;     // Supply Rahmen Farbe
input int              InpSupplyOutTr = 75;           // Supply Rahmen Transparenz %
input color            InpDemandColor = clrAqua;      // Demand Farbe
input int              InpDemandTransp= 70;           // Demand Transparenz %
input color            InpDemandOutline=clrWhite;     // Demand Rahmen Farbe
input int              InpDemandOutTr = 75;           // Demand Rahmen Transparenz %
input color            InpBosColor    = clrWhite;     // BOS Text Farbe
input color            InpPoiColor    = clrWhite;     // POI / Zonen Text Farbe
input int              InpPoiTransp   = 90;           // POI Linie Transparenz %
input color            InpSwingColor  = clrBlack;     // HH/LH/HL/LL Farbe
input color            InpZigZagColor = clrBlack;     // ZigZag Farbe
input bool             InpAutoContrast= true;         // Unsichtbare Farben an Hintergrund anpassen

input group "VuManChu: Aussehen"
input ENUM_CB_LOOK     InpLook        = LOOK_STD;     // Aussehen (Preset)
input ENUM_CB_RENDER   InpRender      = REND_TV;      // Darstellung
input int              InpMaxBars     = 0;            // Nur die letzten X Kerzen auswerten (0 = alle)

input group "WaveTrend Settings"
input bool             InpWtShow      = true;         // Show WaveTrend
input bool             InpWtBuyShow   = true;         // Show Buy dots
input bool             InpWtGoldShow  = true;         // Show Gold dots
input bool             InpWtSellShow  = true;         // Show Sell dots
input bool             InpWtDivShow   = true;         // Show Div. dots
input bool             InpVwapShow    = true;         // Show Fast WT
input int              InpWtChLen     = 9;            // WT Channel Length
input int              InpWtAvgLen    = 12;           // WT Average Length
input ENUM_CB_SRC      InpWtSrc       = SRC_HLC3;     // WT MA Source
input int              InpWtMaLen     = 3;            // WT MA Length
input int              InpOb1         = 53;           // WT Overbought Level 1
input int              InpOb2         = 60;           // WT Overbought Level 2
input int              InpOb3         = 100;          // WT Overbought Level 3
input int              InpOs1         = -53;          // WT Oversold Level 1
input int              InpOs2         = -60;          // WT Oversold Level 2
input int              InpOs3         = -75;          // WT Oversold Level 3
input bool             InpWtShowDiv   = true;         // Show WT Regular Divergences
input bool             InpWtShowHid   = false;        // Show WT Hidden Divergences
input bool             InpHidNoLimit  = true;         // Not apply OB/OS Limits on Hidden Divergences
input int              InpDivOb       = 45;           // WT Bearish Divergence min
input int              InpDivOs       = -65;          // WT Bullish Divergence min
input bool             InpDiv2Show    = true;         // Show 2nd WT Regular Divergences
input int              InpDivOb2      = 15;           // WT 2nd Bearish Divergence
input int              InpDivOs2      = -40;          // WT 2nd Bullish Divergence 15 min

input group "MFI Settings"
input bool             InpMfiShow     = true;         // Show MFI
input int              InpMfiPeriod   = 60;           // MFI Period
input double           InpMfiMult     = 150.0;        // MFI Area multiplier
input double           InpMfiPosY     = 2.5;          // MFI Area Y Pos

input group "RSI Settings"
input bool             InpRsiShow     = true;         // Show RSI
input ENUM_CB_SRC      InpRsiSrc      = SRC_CLOSE;    // RSI Source
input int              InpRsiLen      = 14;           // RSI Length
input int              InpRsiOs       = 30;           // RSI Oversold (0-50)
input int              InpRsiOb       = 60;           // RSI Overbought (50-100)
input bool             InpRsiShowDiv  = false;        // Show RSI Regular Divergences
input bool             InpRsiShowHid  = false;        // Show RSI Hidden Divergences
input int              InpRsiDivOb    = 60;           // RSI Bearish Divergence min
input int              InpRsiDivOs    = 30;           // RSI Bullish Divergence min

input group "Stoch Settings"
input bool             InpStShow      = true;         // Show Stochastic RSI
input bool             InpStLog       = true;         // Use Log?
input bool             InpStAvg       = false;        // Use Average of both K & D
input ENUM_CB_SRC      InpStSrc       = SRC_CLOSE;    // Stochastic RSI Source
input int              InpStLen       = 14;           // Stochastic RSI Length
input int              InpStRsiLen    = 14;           // RSI Length
input int              InpStK         = 3;            // Stochastic RSI K Smooth
input int              InpStD         = 3;            // Stochastic RSI D Smooth
input bool             InpStShowDiv   = false;        // Show Stoch Regular Divergences
input bool             InpStShowHid   = false;        // Show Stoch Hidden Divergences

input group "Schaff Settings"
input bool             InpTcShow      = false;        // Show Schaff TC line
input ENUM_CB_SRC      InpTcSrc       = SRC_CLOSE;    // Schaff TC Source
input int              InpTcLen       = 10;           // Schaff TC
input int              InpTcFast      = 23;           // Schaff TC Fast Length
input int              InpTcSlow      = 50;           // Schaff TC Slow Length
input double           InpTcFactor    = 0.5;          // Schaff TC Factor

input group "Sommi Settings"
input bool             InpSoFlagShow  = false;        // Show Sommi flag
input bool             InpSoVwapShow  = false;        // Show Sommi F. Wave
input ENUM_TIMEFRAMES  InpSoVwapTF    = PERIOD_H12;   // Sommi F. Wave timeframe
input int              InpSoVwapBear  = 0;            // F. Wave Bear Level (less than)
input int              InpSoVwapBull  = 0;            // F. Wave Bull Level (more than)
input int              InpSoWtBear    = 0;            // WT Bear Level (more than)
input int              InpSoWtBull    = 0;            // WT Bull Level (less than)
input int              InpSoMfBear    = 0;            // Money flow Bear Level (less than)
input int              InpSoMfBull    = 0;            // Money flow Bull Level (more than)
input bool             InpSoDiaShow   = false;        // Show Sommi diamond
input ENUM_TIMEFRAMES  InpSoTF1       = PERIOD_H1;    // HTF Candle Res. 1
input ENUM_TIMEFRAMES  InpSoTF2       = PERIOD_H4;    // HTF Candle Res. 2
input int              InpSoDiaBear   = 0;            // Diamond: WT Bear Level (More than)
input int              InpSoDiaBull   = 0;            // Diamond: WT Bull Level (Less than)
input ENUM_CB_SOMMI    InpSoMode      = SOM_REAL;     // Diamond: höhere Kerze auswerten

input group "MACD Settings"
input bool             InpMacdShow    = false;        // Show MACD Colors (nur Darstellung wie TradingView)
input ENUM_TIMEFRAMES  InpMacdTF      = PERIOD_H4;    // MACD Colors MACD TF

input group "Mode Settings"
input bool             InpDark        = false;        // Dark mode

input group "VuManChu-Signale – Long (gilt für Labels, Trades, Tabellen und Alarme)"
input bool             InpSigBuySmall = false;        // Buy (Small green dot)
input bool             InpSigBuyBig   = true;         // Buy (Big green circle)
input bool             InpSigBuyDiv   = true;         // Buy (Big green circle + Div)
input bool             InpSigGold     = true;         // GOLD Buy (Big GOLDEN circle)
input bool             InpSigSomL     = false;        // Sommi bullish flag/diamond

input group "VuManChu-Signale – Short (gilt für Labels, Trades, Tabellen und Alarme)"
input bool             InpSigSelSmall = false;        // Sell (Small red dot)
input bool             InpSigSelBig   = true;         // Sell (Big red circle)
input bool             InpSigSelDiv   = true;         // Sell (Big red circle + Div)
input bool             InpSigSomS     = false;        // Sommi bearish flag/diamond

input group "Label Settings"
input bool             InpLblShow     = true;         // BUY/SELL Labels anzeigen
input bool             InpLblPrice    = true;         // Labels auf dem Preis-Chart (aus = im Indikator-Fenster)
input ENUM_CB_SIZE     InpLblSize     = SZ_SMALL;     // Label Größe

input group "Div-Anzeige"
input ENUM_CB_DIVANZ   InpDivAnz      = DIV_BEI;      // Div/Gold-Label anzeigen
input ENUM_CB_FR       InpDivFr       = FR_WARN;      // Frühe Div-Erkennung (1 Kerze eher)
input ENUM_CB_SU       InpDivSu       = SU_AUS;       // Super-Früherkennung (2 Kerzen eher, mit %)
input int              InpDivSuMin    = 70;           // Super-Früherkennung ab Wahrscheinlichkeit (10-99 %)

input group "QQE MOD Filter"
input bool             InpQqeUse      = false;        // QQE MOD Filter verwenden
input ENUM_CB_QQE      InpQqeMode     = QQE_BALKEN;   // Bedingung
input int              InpQqeRsi1     = 6;            // Primary RSI Length
input int              InpQqeSm1      = 5;            // Primary RSI Smoothing
input double           InpQqeF1       = 3.0;          // Primary QQE Factor
input ENUM_CB_SRC      InpQqeSrc1     = SRC_CLOSE;    // Primary RSI Source
input int              InpQqeRsi2     = 6;            // Secondary RSI Length
input int              InpQqeSm2      = 5;            // Secondary RSI Smoothing
input double           InpQqeF2       = 1.61;         // Secondary QQE Factor
input double           InpQqeThr      = 3.0;          // Secondary Threshold
input ENUM_CB_SRC      InpQqeSrc2     = SRC_CLOSE;    // Secondary RSI Source
input int              InpQqeBbLen    = 50;           // Bollinger Length
input double           InpQqeBbMult   = 0.35;         // Bollinger Multiplier

input group "Stop-Loss (gilt für Boxen und Tabellen)"
input ENUM_CB_SL       InpSlMode      = SLM_SWING;    // Stop-Loss Art
input double           InpSlMult      = 1.0;          // Faktor für Signalkerze, Kerzenlänge und ATR
input ENUM_TIMEFRAMES  InpSlAtrTF     = PERIOD_M5;    // ATR Timeframe (letzte geschlossene Kerze)
input int              InpSlAtrLen    = 14;           // ATR Periode
input int              InpSlLen       = 5;            // Swing: Lookback (Kerzen)
input double           InpSlAtrBuf    = 0.0;          // Swing: Puffer (x ATR 14 vom Chart)
input double           InpSlMinPct    = 0.0;          // Mindest-Abstand in % vom Preis (0 = aus)
input double           InpFeePct      = 0.05;         // Gebühr pro Seite in % (für die Zeile nach Gebühren)

input group "Dashboard"
input bool             InpDashShow    = true;         // Dashboard anzeigen
input string           InpDashRR      = "1, 1.5, 2, 2.5, 3, 4, 5, 6, 7, 8, 9, 10"; // RR-Stufen (Komma-getrennt, max. 15)
input ENUM_CB_POS      InpDashPos     = POS_OR;       // Dashboard Position
input ENUM_CB_SIZE     InpDashSize    = SZ_SMALL;     // Dashboard Textgröße

input group "Backtest-Tabelle"
input bool             InpTabShow     = true;         // Backtest-Tabelle je Signal anzeigen
input double           InpTp1         = 1.0;          // TP1 (R)
input double           InpTp2         = 2.0;          // TP2 (R)
input double           InpTp3         = 3.0;          // TP3 (R)
input ENUM_CB_POS      InpTabPos      = POS_UR;       // Position
input ENUM_CB_SIZE     InpTabSize     = SZ_SMALL;     // Textgröße

input group "Positions-Boxen"
input bool             InpPosShow     = true;         // Positions-Boxen anzeigen
input double           InpPosRR       = 2.0;          // Festes RR (Gewinnziel in R)
input bool             InpPosMulti    = true;         // Jedes Signal zeichnen (auch überlappend)
input bool             InpPosLoss     = true;         // Verlust-Trades auch zeigen
input int              InpPosMax      = 100;          // Anzahl gezeichneter Trades (die letzten, max. 150)
input int              InpPosBars     = 120;          // Lange Boxen ausblenden ab (Kerzen, 0 = nie)
input ENUM_CB_SIZE     InpPosTxt      = SZ_NORMAL;    // Textgröße Haken/RR
input color            InpPosColTP    = C'8,153,129'; // Farbe Gewinn-Bereich
input color            InpPosColSL    = C'242,54,69'; // Farbe Verlust-Bereich
input int              InpPosTransp   = 80;           // Transparenz der Boxen (0-100 %)

input group "Color Settings (nur im Standard-Aussehen)"
input color            InpColRsiOb    = C'225,62,62';   // RSI OverBought
input color            InpColRsiOs    = C'62,225,69';   // RSI OverSold
input color            InpColRsiNa    = C'195,62,225';  // RSI InBetween
input color            InpColMfUp     = C'62,225,69';   // MFI Color > 0
input color            InpColMfDn     = C'255,61,46';   // MFI Color < 0
input color            InpColDivBear  = C'230,0,0';     // WT Bear Div
input color            InpColDivBull  = C'0,230,118';   // WT Bull Div
input color            InpColDotUp    = C'0,230,118';   // WT Buy Dot
input color            InpColDotDn    = C'255,82,82';   // WT Sell Dot
input color            InpColWt1      = C'73,148,236';  // WT1 Fill
input color            InpColWt2      = C'31,21,89';    // WT2 Fill
input color            InpColVwap     = C'255,255,255'; // VWAP
input color            InpColStK      = C'33,186,243';  // Stoch K
input color            InpColStD      = C'103,58,183';  // Stoch D

input group "Alarme – wie melden?"
input bool             InpAlPopup     = false;        // Alarm-Fenster in MT5
input bool             InpAlPush      = false;        // Push aufs Handy (MetaQuotes-ID nötig)
input bool             InpAlMail      = false;        // E-Mail
input bool             InpAlSound     = false;        // Nur Ton abspielen
input string           InpAlFile      = "alert.wav";  // Ton-Datei
input ENUM_CB_ALWANN   InpAlWann      = AL_SCHLUSS;   // Wann melden?

input group "Alarme – welche?"
input bool             InpAl1         = true;         // Long-Signal (beide stimmen überein)
input bool             InpAl2         = true;         // Short-Signal (beide stimmen überein)
input bool             InpAl3         = false;        // Div-Vorwarnung (? oder %)
input bool             InpAl4         = false;        // Nur VuManChu: Buy (Big green circle)
input bool             InpAl5         = false;        // Nur VuManChu: Buy (Big green circle + Div)
input bool             InpAl6         = false;        // Nur VuManChu: GOLD Buy (Big GOLDEN circle)
input bool             InpAl7         = false;        // Nur VuManChu: Sommi bullish flag/diamond
input bool             InpAl8         = false;        // Nur VuManChu: Buy (Small green dot)
input bool             InpAl9         = false;        // Nur VuManChu: Sommi bearish flag/diamond
input bool             InpAl10        = false;        // Nur VuManChu: Sell (Big red circle)
input bool             InpAl11        = false;        // Nur VuManChu: Sell (Big red circle + Div)
input bool             InpAl12        = false;        // Nur VuManChu: Sell (Small red dot)

//+------------------------------------------------------------------+
//| Feste Werte                                                      |
//+------------------------------------------------------------------+
#define NAMEKURZ   "VMC + SMC Kombi v1"
#define PRAEFIX    "VMCSMC1_"         // Anfang aller Objektnamen
#define PLOTS      52
#define PLOTS_WERT 23                 // so viele Plots sind reine Werte
#define RESERVE    4096
#define MAXLABELS  500                // wie max_labels_count in Pine
#define PORTION    80                 // so viele Zeichnungen je Sorte werden höchstens auf einmal angelegt

//--- Farben wie im Pine-Code
#define COL_RED     C'255,0,0'
#define COL_PURPLE  C'230,0,230'
#define COL_GREEN   C'63,255,0'
#define COL_ORANGE  C'226,164,0'
#define COL_YELLOW  C'255,229,0'
#define COL_PINK    C'255,0,240'
#define COL_BLUEL   C'49,192,255'
#define COL_TXT     C'209,212,220'
#define COL_POS     C'0,230,118'
#define COL_NEG     C'255,82,82'
#define COL_TABBG   C'19,23,34'
#define COL_BEST    C'28,58,122'

//--- Bits der Signale je Kerze (0 bis 8 = Signal-Arten, 9 = Gesamt)
#define S_BUYS  0x00001
#define S_BUYB  0x00002
#define S_BUYD  0x00004
#define S_GOLD  0x00008
#define S_SOML  0x00010
#define S_SELS  0x00020
#define S_SELB  0x00040
#define S_SELD  0x00080
#define S_SOMS  0x00100
#define S_ALLE  0x00200
#define S_LONG  0x0001F
#define S_SHORT 0x001E0
#define S_SUL   0x00400   // Super-Früherkennung als Long-Signal genutzt
#define S_SUS   0x00800
#define S_SUPL  0x01000   // Super-Früherkennung schlägt an (Long)
#define S_SUPS  0x02000
#define S_EARL  0x04000   // frühe Divergenz (Long)
#define S_EARS  0x08000
#define S_WARL  0x10000   // Vorwarnung aktiv (Long)
#define S_WARS  0x20000

//--- Bits von SMC Lite je Kerze
#define M_ZL    0x01      // Demand-Zone berührt
#define M_ZS    0x02      // Supply-Zone berührt
#define M_BL    0x04      // letzter BOS nach oben
#define M_BS    0x08      // letzter BOS nach unten
#define M_TL    0x10      // HH und HL
#define M_TS    0x20      // LH und LL
#define M_OL    0x40      // SMC Lite stimmt Long zu (gewählte Regel)
#define M_OS    0x80      // SMC Lite stimmt Short zu
#define SMC_ATR   50      // ta.atr(50)
#define SMC_ZONEN 50      // Obergrenze für die Anzahl Zonen je Seite
#define SMC_LISTE 500     // wie max_lines_count und max_labels_count in Pine

//+------------------------------------------------------------------+
//| Buffer                                                           |
//+------------------------------------------------------------------+
double bLong[],bShort[],bBuyS[],bBuyB[],bBuyD[],bGold[],bSomL[],bSelS[],bSelB[],bSelD[],bSomS[],bWarnL[],bWarnS[];
double bWt1[],bWt2[],bVwap[],bMfi[],bRsi[],bStK[],bStD[],bTc[];
double dA1[],dA1z[],dA2[],dA2z[],dA3[],dA3z[],dAm[],dAmC[],dVl[],dMb1[],dMb2[];
double dLb[],dLu[],dLb2[],dLu2[],dRsi[],dRsiC[],dRb[],dRu[],dStK[],dStD[],dSb[],dSu[],dTc[],dSv[];
double dFb[],dFu[],dDb[],dDu[],dX[],dXc[],dCb[],dCs[],dVb[],dVs[],dGo[];
double bSmcL[],bSmcS[];

//+------------------------------------------------------------------+
//| Rechen-Bausteine, die wie die Pine-Funktionen arbeiten           |
//+------------------------------------------------------------------+
double NaN=0.0;                       // wie "na" in Pine: jeder Vergleich damit ist falsch

union UDbl
  {
   double            d;
   ulong             u;
  };

bool   Ok(const double x) { return(MathIsValidNumber(x)); }
double Ev(const double x) { return(MathIsValidNumber(x) ? x : EMPTY_VALUE); }
//--- Pine rundet Kommazahlen bei jedem Vergleich auf 9 Nachkommastellen. Ohne das würden winzige Rechenreste entscheiden,
//    zum Beispiel ob ein Stop-Loss auf den Tick genau berührt wurde.
double R9(const double x) { return(MathRound(x*1000000000.0)/1000000000.0); }

//--- ta.sma: Mittel der letzten len gültigen Werte
double SmaAt(const double &a[],const int k,const int len)
  {
   double s=0.0;
   int    c=0;
   const int stop=MathMax(0,k-len*4-200);
   for(int j=k; j>=stop && c<len; j--)
      if(Ok(a[j]))
        {
         s+=a[j];
         c++;
        }
   return(c==len ? s/len : NaN);
  }

//--- ta.stdev (Grundgesamtheit wie in Pine)
double StdAt(const double &a[],const int k,const int len)
  {
   if(k-len+1<0)
      return(NaN);
   double s=0.0,q=0.0;
   for(int j=k; j>k-len; j--)
     {
      if(!Ok(a[j]))
         return(NaN);
      s+=a[j];
     }
   const double m=s/len;
   for(int j=k; j>k-len; j--)
      q+=(a[j]-m)*(a[j]-m);
   return(MathSqrt(q/len));
  }

double LowestAt(const double &a[],const int k,const int len)
  {
   if(k-len+1<0)
      return(NaN);
   double r=DBL_MAX;
   for(int j=k; j>k-len; j--)
     {
      if(!Ok(a[j]))
         return(NaN);
      if(a[j]<r)
         r=a[j];
     }
   return(r);
  }

double HighestAt(const double &a[],const int k,const int len)
  {
   if(k-len+1<0)
      return(NaN);
   double r=-DBL_MAX;
   for(int j=k; j>k-len; j--)
     {
      if(!Ok(a[j]))
         return(NaN);
      if(a[j]>r)
         r=a[j];
     }
   return(r);
  }

//--- ta.ema
class CEma
  {
   double            m_a;
   double            m_v[];
public:
   void              Init(const int len) { m_a=2.0/(MathMax(1,len)+1.0); }
   void              Size(const int n)   { ArrayResize(m_v,n,RESERVE); }
   double            Calc(const int k,const double x)
     {
      const double p=(k>0 ? m_v[k-1] : NaN);
      double r;
      if(!Ok(p))
         r=x;
      else
         r=(Ok(x) ? m_a*x+(1.0-m_a)*p : p);
      m_v[k]=r;
      return(r);
     }
  };

//--- ta.rma (startet mit dem Mittel der ersten len Werte)
class CRma
  {
   int               m_len,m_first;
   double            m_v[];
public:
   void              Init(const int len) { m_len=MathMax(1,len); m_first=-1; }
   void              Size(const int n)   { ArrayResize(m_v,n,RESERVE); }
   double            Calc(const int k,const double x)
     {
      if(m_first<0 || k<=m_first)
        {
         if(!Ok(x))
           {
            m_v[k]=0.0;
            if(k==m_first)
               m_first=-1;
            return(NaN);
           }
         m_first=k;
         m_v[k]=x;
         return(m_len==1 ? x : NaN);
        }
      const int c=k-m_first+1;
      if(c<m_len)
        {
         m_v[k]=m_v[k-1]+(Ok(x) ? x : 0.0);
         return(NaN);
        }
      if(c==m_len)
         m_v[k]=(m_v[k-1]+(Ok(x) ? x : 0.0))/m_len;
      else
         m_v[k]=(Ok(x) ? (x+(m_len-1.0)*m_v[k-1])/m_len : m_v[k-1]);
      return(m_v[k]);
     }
  };

//--- ta.rsi
class CRsi
  {
   CRma              m_u,m_d;
public:
   void              Init(const int len) { m_u.Init(len); m_d.Init(len); }
   void              Size(const int n)   { m_u.Size(n); m_d.Size(n); }
   double            Calc(const int k,const double x,const double xp)
     {
      const double ch=x-xp;
      const double u=m_u.Calc(k,Ok(ch) ? MathMax(ch,0.0) : NaN);
      const double d=m_d.Calc(k,Ok(ch) ? MathMax(-ch,0.0) : NaN);
      if(!Ok(u) || !Ok(d))
         return(NaN);
      if(d==0.0)
         return(100.0);
      if(u==0.0)
         return(0.0);
      return(100.0-100.0/(1.0+u/d));
     }
  };

//--- QQE MOD (f_qqe)
class CQqe
  {
   CRsi              m_rsi;
   CEma              m_sm,m_at;
   double            m_f;
   double            m_l[],m_s[];
   int               m_t[];
public:
   double            sr[];           // geglätteter RSI
   double            tl[];           // Trendlinie minus 50
   void              Init(const int len,const int smooth,const double f)
     {
      m_rsi.Init(len);
      m_sm.Init(smooth);
      m_at.Init(MathMax(1,len)*2-1);
      m_f=f;
     }
   void              Size(const int n)
     {
      m_rsi.Size(n);
      m_sm.Size(n);
      m_at.Size(n);
      ArrayResize(m_l,n,RESERVE);
      ArrayResize(m_s,n,RESERVE);
      ArrayResize(m_t,n,RESERVE);
      ArrayResize(sr,n,RESERVE);
      ArrayResize(tl,n,RESERVE);
     }
   void              Calc(const int k,const double x,const double xp)
     {
      const double s =m_sm.Calc(k,m_rsi.Calc(k,x,xp));
      const double s1=(k>0 ? sr[k-1] : NaN);
      sr[k]=s;
      const double d =m_at.Calc(k,MathAbs(s1-s))*m_f;
      const double nl=s-d,ns=s+d;
      const double l1=(k>0 ? m_l[k-1] : NaN),h1=(k>0 ? m_s[k-1] : NaN);
      const double l2=(k>1 ? m_l[k-2] : NaN),h2=(k>1 ? m_s[k-2] : NaN);
      const double a0=R9(s),a1=R9(s1),t1=R9(l1),t2=R9(l2),o1=R9(h1),o2=R9(h2);
      m_l[k]=((a1>t1 && a0>t1) ? MathMax(l1,nl) : nl);
      m_s[k]=((a1<o1 && a0<o1) ? MathMin(h1,ns) : ns);
      const bool sc=((a0>o1 && a1<=o2) || (a0<o1 && a1>=o2));
      const bool lc=((t1>a0 && t2<=a1) || (t1<a0 && t2>=a1));
      m_t[k]=(sc ? 1 : lc ? -1 : (k>0 ? m_t[k-1] : 0));
      tl[k]=(m_t[k]==1 ? m_l[k] : m_s[k])-50.0;
     }
  };

//+------------------------------------------------------------------+
//| Kursdaten (älteste Kerze zuerst)                                 |
//+------------------------------------------------------------------+
datetime gT[];
double   gO[],gH[],gL[],gC[];
int      g_n=0;                       // Anzahl ausgewerteter Kerzen
int      g_off=0;                     // Kerze k hier = Kerze k+g_off im Chart
int      g_sec=60;                    // Sekunden je Kerze

double Src(const ENUM_CB_SRC s,const int k)
  {
   switch(s)
     {
      case SRC_OPEN:  return(gO[k]);
      case SRC_HIGH:  return(gH[k]);
      case SRC_LOW:   return(gL[k]);
      case SRC_HL2:   return((gH[k]+gL[k])/2.0);
      case SRC_HLC3:  return((gH[k]+gL[k]+gC[k])/3.0);
      case SRC_OHLC4: return((gO[k]+gH[k]+gL[k]+gC[k])/4.0);
      case SRC_HLCC4: return((gH[k]+gL[k]+gC[k]+gC[k])/4.0);
      default:        break;
     }
   return(gC[k]);
  }
double SrcP(const ENUM_CB_SRC s,const int k) { return(k>0 ? Src(s,k-1) : NaN); }

//+------------------------------------------------------------------+
//| Divergenzen (f_findDivs, f_divEarly, f_divSuper)                 |
//+------------------------------------------------------------------+
struct SDiv
  {
   bool              fTop,fBot;       // Fraktal bestätigt (Punkt liegt 2 Kerzen zurück)
   bool              bear,bull;       // reguläre Divergenz
   bool              bearH,bullH;     // versteckte Divergenz
   double            lowPrev;         // Wert am Tief davor
   int               kTop,kBot;       // Fraktal davor (Kerze, an der es feststand), -1 = keins
  };

class CDivs
  {
   bool              m_lim;
   double            m_top,m_bot;
   double            m_ts[],m_tp[],m_bs[],m_bp[];   // Wert und Preis am letzten Hoch/Tief
   int               m_kt[],m_kb[];
public:
   void              Init(const double top,const double bot,const bool lim) { m_top=top; m_bot=bot; m_lim=lim; }
   void              Size(const int n)
     {
      ArrayResize(m_ts,n,RESERVE);
      ArrayResize(m_tp,n,RESERVE);
      ArrayResize(m_bs,n,RESERVE);
      ArrayResize(m_bp,n,RESERVE);
      ArrayResize(m_kt,n,RESERVE);
      ArrayResize(m_kb,n,RESERVE);
     }
   void              Calc(const int k,const double &s[],SDiv &o)
     {
      o.fTop=false;
      o.fBot=false;
      double s2=NaN;
      double h2=NaN,l2=NaN;
      if(k>=4)
        {
         s2=R9(s[k-2]);
         h2=R9(gH[k-2]);
         l2=R9(gL[k-2]);
         const double s0=R9(s[k]),s1=R9(s[k-1]),s3=R9(s[k-3]),s4=R9(s[k-4]);
         o.fTop=(s4<s2 && s3<s2 && s2>s1 && s2>s0 && (!m_lim || s2>=m_top));
         o.fBot=(s4>s2 && s3>s2 && s2<s1 && s2<s0 && (!m_lim || s2<=m_bot));
        }
      const bool v=(k>0);
      m_ts[k]=(o.fTop ? s2 : v ? m_ts[k-1] : NaN);
      m_tp[k]=(o.fTop ? h2 : v ? m_tp[k-1] : NaN);
      m_bs[k]=(o.fBot ? s2 : v ? m_bs[k-1] : NaN);
      m_bp[k]=(o.fBot ? l2 : v ? m_bp[k-1] : NaN);
      o.kTop=(v ? m_kt[k-1] : -1);
      o.kBot=(v ? m_kb[k-1] : -1);
      m_kt[k]=(o.fTop ? k : o.kTop);
      m_kb[k]=(o.fBot ? k : o.kBot);
      const double hs=(k>1 ? m_ts[k-2] : NaN),hp=(k>1 ? m_tp[k-2] : NaN);
      const double ls=(k>1 ? m_bs[k-2] : NaN),lp=(k>1 ? m_bp[k-2] : NaN);
      o.lowPrev=ls;
      o.bear =(o.fTop && h2>hp && s2<hs);
      o.bull =(o.fBot && l2<lp && s2>ls);
      o.bearH=(o.fTop && h2<hp && s2>hs);
      o.bullH=(o.fBot && l2>lp && s2<ls);
     }
   //--- Punkt lag auf der letzten Kerze, es fehlt noch eine Kerze zur Bestätigung
   void              Early(const int k,const double &s[],bool &bear,bool &bull) const
     {
      bear=false;
      bull=false;
      if(k<3)
         return;
      const double p=R9(s[k-1]),s0=R9(s[k]),s2=R9(s[k-2]),s3=R9(s[k-3]);
      bear=(s3<p && s2<p && p>s0 && p>=m_top && R9(gH[k-1])>m_tp[k-1] && p<m_ts[k-1]);
      bull=(s3>p && s2>p && p<s0 && p<=m_bot && R9(gL[k-1])<m_bp[k-1] && p>m_bs[k-1]);
     }
   //--- die Kerze selbst könnte der Punkt sein, beide Folgekerzen fehlen noch
   void              Super(const int k,const double &s[],bool &bear,bool &bull) const
     {
      bear=false;
      bull=false;
      if(k<2)
         return;
      const double p=R9(s[k]),s1=R9(s[k-1]),s2=R9(s[k-2]);
      bear=(p>s1 && p>s2 && p>=m_top && R9(gH[k])>m_tp[k] && p<m_ts[k]);
      bull=(p<s1 && p<s2 && p<=m_bot && R9(gL[k])<m_bp[k] && p>m_bs[k]);
     }
  };

//+------------------------------------------------------------------+
//| Höhere Zeitrahmen (request.security)                             |
//+------------------------------------------------------------------+
class CHtf
  {
public:
   ENUM_TIMEFRAMES   tf;
   int               sec,n;
   bool              need,mehr;       // mehr = es ist älterer Verlauf dazugekommen
   MqlRates          r[];
   double            a[],b[],c[];     // berechnete Reihen
                     CHtf(void) { tf=PERIOD_CURRENT; sec=60; n=0; need=false; mehr=false; }
   void              Set(const ENUM_TIMEFRAMES t,const bool gebraucht)
     {
      tf=(t==PERIOD_CURRENT ? _Period : t);
      sec=PeriodSeconds(tf);
      n=0;
      mehr=false;
      need=gebraucht;
     }
   //--- false = Daten noch nicht da; solange gelten die zuletzt geladenen weiter
   bool              Load(const datetime from,const datetime to)
     {
      if(!need)
         return(true);
      MqlRates x[];
      ResetLastError();
      const int got=CopyRates(_Symbol,tf,(datetime)MathMax(0,(long)from-(long)sec*600),to,x);
      if(got<=0)
         return(false);
      mehr=(n>0 && x[0].time<r[0].time);
      ArraySwap(r,x);
      n=got;
      ArrayResize(a,n);
      ArrayResize(b,n);
      ArrayResize(c,n);
      return(true);
     }
   //--- letzte Kerze, die zum Zeitpunkt t abgeschlossen ist (-1 = keine)
   int               Closed(const datetime t) const
     {
      int lo=0,hi=n-1,f=-1;
      while(lo<=hi)
        {
         const int m=(lo+hi)/2;
         if(r[m].time+sec<=t)
           {
            f=m;
            lo=m+1;
           }
         else
            hi=m-1;
        }
      return(f);
     }
   //--- Kerze, in der der Zeitpunkt t liegt (-1 = keine)
   int               Containing(const datetime t) const
     {
      int lo=0,hi=n-1,f=-1;
      while(lo<=hi)
        {
         const int m=(lo+hi)/2;
         if(r[m].time<=t)
           {
            f=m;
            lo=m+1;
           }
         else
            hi=m-1;
        }
      return(f);
     }
   double            Price(const ENUM_CB_SRC s,const int j) const
     {
      switch(s)
        {
         case SRC_OPEN:  return(r[j].open);
         case SRC_HIGH:  return(r[j].high);
         case SRC_LOW:   return(r[j].low);
         case SRC_HL2:   return((r[j].high+r[j].low)/2.0);
         case SRC_HLC3:  return((r[j].high+r[j].low+r[j].close)/3.0);
         case SRC_OHLC4: return((r[j].open+r[j].high+r[j].low+r[j].close)/4.0);
         case SRC_HLCC4: return((r[j].high+r[j].low+2.0*r[j].close)/4.0);
         default:        break;
        }
      return(r[j].close);
     }
   //--- a = WT1 - WT2
   void              CalcWave(void)
     {
      CEma e1,e2,e3;
      e1.Init(g_chLen);
      e2.Init(g_chLen);
      e3.Init(g_avgLen);
      e1.Size(n);
      e2.Size(n);
      e3.Size(n);
      for(int j=0; j<n; j++)
        {
         const double x=Price(InpWtSrc,j);
         const double es=e1.Calc(j,x);
         const double de=e2.Calc(j,MathAbs(x-es));
         b[j]=e3.Calc(j,de>0.0 ? (x-es)/(0.015*de) : NaN);
         a[j]=b[j]-SmaAt(b,j,g_wtMaLen);
        }
     }
   //--- a = ATR
   void              CalcAtr(const int len)
     {
      CRma m;
      m.Init(len);
      m.Size(n);
      for(int j=0; j<n; j++)
        {
         double tr=r[j].high-r[j].low;
         if(j>0)
            tr=MathMax(tr,MathMax(MathAbs(r[j].high-r[j-1].close),MathAbs(r[j].low-r[j-1].close)));
         a[j]=m.Calc(j,tr);
        }
     }
   //--- Heikin Ashi: b = Eröffnung, c = Schluss
   void              CalcHa(void)
     {
      for(int j=0; j<n; j++)
        {
         c[j]=(r[j].open+r[j].high+r[j].low+r[j].close)/4.0;
         b[j]=(j>0 ? (b[j-1]+c[j-1])/2.0 : (r[j].open+r[j].close)/2.0);
        }
     }
   //--- a = Money Flow, b = MACD, c = Signallinie
   void              CalcMacd(void)
     {
      CEma f,s;
      f.Init(28);
      s.Init(42);
      f.Size(n);
      s.Size(n);
      double raw[];
      ArrayResize(raw,n);
      for(int j=0; j<n; j++)
        {
         const double rg=r[j].high-r[j].low;
         raw[j]=(rg>0.0 ? (r[j].close-r[j].open)/rg*InpMfiMult : NaN);
         a[j]=SmaAt(raw,j,g_mfiLen)-InpMfiPosY;
         b[j]=f.Calc(j,r[j].close)-s.Calc(j,r[j].close);
         c[j]=SmaAt(b,j,9);
        }
     }
  };

CHtf hWave,hTf1,hTf2,hMacd,hAtr;
bool g_htfWait=false;                 // Daten höherer Zeitrahmen fehlen noch

//+------------------------------------------------------------------+
//| Rechen-Reihen                                                    |
//+------------------------------------------------------------------+
CEma  eEsa,eDe,eWt,eMcb,eTc1,eTc2,eSv;
CRsi  rRsi,rSt,rMcb;
CRma  rAtr;
CDivs vWt,vWt2,vWtN,vRsi,vRsiN,vSt;
CQqe  q1,q2;
double aCi[],aWt1[],aWt2[],aRsi[],aGRsi[],aMfR[],aStR[],aStX[],aStKK[],aStK[],aAtr[];
double aTcM[],aTcG[],aTcD[],aTcE[],aTcS[];
double aH1o[],aH1h[],aH1l[],aH2o[],aH2h[],aH2l[];
datetime aH1t[],aH2t[];
uint  aSig[],aRaw[];
uchar aMac[];

//--- abgesicherte Einstellungen
int    g_chLen=9,g_avgLen=12,g_wtMaLen=3,g_mfiLen=60,g_stLen=14,g_stK=3,g_stD=3,g_tcLen=10,g_slLen=5,g_bbLen=50,g_posMax=100;
bool   g_mcb=false,g_needFlag=false,g_needDia=false;
double g_dpi=1.0;

void InitCalc(void)
  {
   eEsa.Init(g_chLen);
   eDe.Init(g_chLen);
   eWt.Init(g_avgLen);
   eMcb.Init(8);
   eTc1.Init(InpTcFast);
   eTc2.Init(InpTcSlow);
   eSv.Init(3);
   rRsi.Init(InpRsiLen);
   rSt.Init(InpStRsiLen);
   rMcb.Init(8);
   rAtr.Init(14);
   vWt.Init(InpDivOb,InpDivOs,true);
   vWt2.Init(InpDivOb2,InpDivOs2,true);
   vWtN.Init(0,0,false);
   vRsi.Init(InpRsiDivOb,InpRsiDivOs,true);
   vRsiN.Init(0,0,false);
   vSt.Init(0,0,false);
   q1.Init(InpQqeRsi1,InpQqeSm1,InpQqeF1);
   q2.Init(InpQqeRsi2,InpQqeSm2,InpQqeF2);
  }

void SizeCalc(const int n)
  {
   ArrayResize(gT,n,RESERVE);
   ArrayResize(gO,n,RESERVE);
   ArrayResize(gH,n,RESERVE);
   ArrayResize(gL,n,RESERVE);
   ArrayResize(gC,n,RESERVE);
   eEsa.Size(n);
   eDe.Size(n);
   eWt.Size(n);
   rRsi.Size(n);
   rSt.Size(n);
   rAtr.Size(n);
   vWt.Size(n);
   vWt2.Size(n);
   vWtN.Size(n);
   vRsi.Size(n);
   vRsiN.Size(n);
   vSt.Size(n);
   ArrayResize(aCi,n,RESERVE);
   ArrayResize(aWt1,n,RESERVE);
   ArrayResize(aWt2,n,RESERVE);
   ArrayResize(aRsi,n,RESERVE);
   ArrayResize(aGRsi,n,RESERVE);
   ArrayResize(aMfR,n,RESERVE);
   ArrayResize(aStR,n,RESERVE);
   ArrayResize(aStX,n,RESERVE);
   ArrayResize(aStKK,n,RESERVE);
   ArrayResize(aStK,n,RESERVE);
   ArrayResize(aAtr,n,RESERVE);
   ArrayResize(aSig,n,RESERVE);
   ArrayResize(aRaw,n,RESERVE);
   ArrayResize(aSmc,n,RESERVE);
   if(g_mcb)
     {
      rMcb.Size(n);
      eMcb.Size(n);
     }
   if(InpTcShow)
     {
      eTc1.Size(n);
      eTc2.Size(n);
      ArrayResize(aTcM,n,RESERVE);
      ArrayResize(aTcG,n,RESERVE);
      ArrayResize(aTcD,n,RESERVE);
      ArrayResize(aTcE,n,RESERVE);
      ArrayResize(aTcS,n,RESERVE);
     }
   if(InpQqeUse)
     {
      q1.Size(n);
      q2.Size(n);
     }
   if(InpSoVwapShow)
      eSv.Size(n);
   if(g_needDia)
     {
      ArrayResize(aH1o,n,RESERVE);
      ArrayResize(aH1h,n,RESERVE);
      ArrayResize(aH1l,n,RESERVE);
      ArrayResize(aH1t,n,RESERVE);
      ArrayResize(aH2o,n,RESERVE);
      ArrayResize(aH2h,n,RESERVE);
      ArrayResize(aH2l,n,RESERVE);
      ArrayResize(aH2t,n,RESERVE);
     }
   if(InpMacdShow)
      ArrayResize(aMac,n,RESERVE);
  }

//--- lädt alle gebrauchten höheren Zeitrahmen; false = Daten sind noch nicht da
bool LoadHtf(void)
  {
   if(g_n<1)
      return(true);
   const datetime a=gT[0],e=gT[g_n-1]+g_sec;
   bool ok=true;
   if(hWave.need)
      if(hWave.Load(a,e))
         hWave.CalcWave();
      else
         ok=false;
   if(hTf1.need)
      if(hTf1.Load(a,e))
         hTf1.CalcHa();
      else
         ok=false;
   if(hTf2.need)
      if(hTf2.Load(a,e))
         hTf2.CalcHa();
      else
         ok=false;
   if(hMacd.need)
      if(hMacd.Load(a,e))
         hMacd.CalcMacd();
      else
         ok=false;
   if(hAtr.need)
      if(hAtr.Load(a,e))
         hAtr.CalcAtr(MathMax(1,InpSlAtrLen));
      else
         ok=false;
//--- älterer Verlauf ist dazugekommen: noch einmal alles rechnen lassen
   if(hWave.mehr || hTf1.mehr || hTf2.mehr || hMacd.mehr || hAtr.mehr)
      ok=false;
   return(ok);
  }

//--- höhere Zeitrahmen nur laden, wenn sie gebraucht werden. Für EAs wird Sommi immer gerechnet, damit Buffer 6 und 10 stimmen.
void SetupHtf(void)
  {
   const bool ea=(InpOnlyCalc || MQLInfoInteger(MQL_TESTER)!=0 || ChartWindowFind()<0);
   const bool som=(InpSigSomL || InpSigSomS || InpAl7 || InpAl9 || ea);
   g_needFlag=(InpSoFlagShow || InpSoVwapShow || som);
   g_needDia=(InpSoDiaShow || som);
   hWave.Set(InpSoVwapTF,g_needFlag);
   hTf1.Set(InpSoTF1,g_needDia);
   hTf2.Set(InpSoTF2,g_needDia);
   hMacd.Set(InpMacdTF,InpMacdShow);
   hAtr.Set(InpSlAtrTF,InpSlMode==SLM_ATR);
  }

//--- Richtung der höheren Heikin-Ashi-Kerze zum Schluss der Kerze k
bool HaUp(const CHtf &h,const int k,double &o[],double &hi[],double &lo[],datetime &t[])
  {
   t[k]=0;
   if(h.n<1)
      return(false);
   if(h.sec<=g_sec)
     {
      const int j=h.Closed(gT[k]+g_sec);
      return(j>=0 && h.c[j]>h.b[j]);
     }
   const int j=h.Containing(gT[k]);
   if(j<0)
      return(false);
   t[k]=h.r[j].time;
   if(k>0 && t[k-1]==t[k])
     {
      o[k]=o[k-1];
      hi[k]=MathMax(hi[k-1],gH[k]);
      lo[k]=MathMin(lo[k-1],gL[k]);
     }
   else
     {
      o[k]=gO[k];
      hi[k]=gH[k];
      lo[k]=gL[k];
     }
   if(InpSoMode==SOM_TV && j<h.n-1)
      return(h.c[j]>h.b[j]);
   const double hc=(o[k]+hi[k]+lo[k]+gC[k])/4.0;
   const double ho=(j>0 ? (h.b[j-1]+h.c[j-1])/2.0 : (o[k]+gC[k])/2.0);
   return(hc>ho);
  }

//--- Wahrscheinlichkeit der Super-Früherkennung (f_prob), d = 1 Long, -1 Short
double Prob(const int k,const int d)
  {
   if(k<2)
      return(NaN);
   const double rg=(gH[k]>gL[k] ? gH[k]-gL[k] : 1.0);
   const double x=0.2896+1.1834*d*(aCi[k]-aWt1[k])/50.0+1.9214*d*(aWt1[k]-aWt1[k-2])/10.0+1.0759*d*(aWt1[k]-aWt1[k-1])/10.0
                  +0.7455*d*(aWt2[k]-aWt2[k-1])/10.0+1.7602*d*(gC[k]-(gH[k]+gL[k])/2.0)/rg;
   return(100.0/(1.0+MathExp(-x)));
  }

//--- Linie vom vorigen Fraktal zum aktuellen; beide Punkte liegen 2 Kerzen vor der Kerze, an der sie feststehen
void DivLine(double &buf[],const double &s[],const int k,const int kPrev,const bool an,const bool nochmal)
  {
   buf[k+g_off]=EMPTY_VALUE;
   if(kPrev<2 || k<2)
      return;
   const int a=kPrev-2,e=k-2;
   if(nochmal)                        // laufende Kerze wird neu gerechnet: Linie vom letzten Tick zurücknehmen
     {
      for(int j=a+1; j<=k; j++)
         buf[j+g_off]=EMPTY_VALUE;
      if(a<1 || buf[a-1+g_off]==EMPTY_VALUE)
         buf[a+g_off]=EMPTY_VALUE;
     }
   if(an && e>a)
      for(int j=a; j<=e; j++)
         buf[j+g_off]=s[a]+(s[e]-s[a])*(j-a)/(e-a);
  }

//+------------------------------------------------------------------+
//| SMC Lite rechnen: Zonen, BOS, HH/LH/HL/LL und ZigZag             |
//+------------------------------------------------------------------+
// Rechnet wie SMCLite_v1. Zusätzlich merkt sich jede Zone, wann sie zuletzt berührt wurde.
struct SZone
  {
   bool              an;
   double            top,bottom,poi;
   int               links;           // Kerze des Hochs oder Tiefs
   int               touch;           // letzte Kerze, die die Zone berührt hat
  };
struct SBos
  {
   int               typ;             // 1 = Supply gebrochen, -1 = Demand gebrochen
   double            y;
   int               a,e;
  };
struct SSwing
  {
   int               typ;             // 1 = Hoch, -1 = Tief
   bool              hoeher;          // mindestens so hoch wie das vorige
   double            y;
   int               k;
  };
struct SZig
  {
   int               kH,kL;
   double            yH,yL;
  };
struct SSmc
  {
   double            atr,trSum;
   int               trN;
   double            lastH,lastL;
   int               stH,stL;         // letztes Hoch: 1 = HH, -1 = LH; letztes Tief: 1 = HL, -1 = LL; 0 = noch keins
   int               bosTyp,bosK;
   SZone             sup[SMC_ZONEN],dem[SMC_ZONEN];      // 0 = neueste
   bool              auf;             // ZigZag
   double            zzH,zzL;
   int               zzHk,zzLk;
   SBos              bos[];           // Listen zum Zeichnen
   SSwing            sw[];
   SZig              zig[];
  };
SSmc g_smc;                           // Stand nach der letzten geschlossenen Kerze
SSmc g_smcV;                          // derselbe Stand samt laufender Kerze
uint aSmc[];
int  g_swing=10,g_zonen=20,g_kerzen=5;
double g_hoehe=2.5,g_tol=0.0;
bool g_smcZeig=true;

void SmcReset(void)
  {
   g_smc.atr=0.0;
   g_smc.trSum=0.0;
   g_smc.trN=0;
   g_smc.lastH=0.0;
   g_smc.lastL=0.0;
   g_smc.stH=0;
   g_smc.stL=0;
   g_smc.bosTyp=0;
   g_smc.bosK=0;
   g_smc.auf=false;
   g_smc.zzH=0.0;
   g_smc.zzL=DBL_MAX;
   g_smc.zzHk=-1;
   g_smc.zzLk=-1;
   for(int j=0; j<SMC_ZONEN; j++)
     {
      ZeroMemory(g_smc.sup[j]);
      ZeroMemory(g_smc.dem[j]);
     }
   ArrayResize(g_smc.bos,0,SMC_LISTE+1);
   ArrayResize(g_smc.sw,0,SMC_LISTE+1);
   ArrayResize(g_smc.zig,0,SMC_LISTE+1);
   g_smcV=g_smc;
  }

void SmcSwing(SSmc &s,const int typ,const double y,const int k,const bool hoeher)
  {
   if(typ==1)
      s.stH=(hoeher ? 1 : -1);
   else
      s.stL=(hoeher ? 1 : -1);
   if(!g_draw)
      return;
   const int n=ArraySize(s.sw);
   ArrayResize(s.sw,n+1,SMC_LISTE+1);
   s.sw[n].typ=typ;
   s.sw[n].hoeher=hoeher;
   s.sw[n].y=y;
   s.sw[n].k=k;
   if(n+1>SMC_LISTE)
      ArrayRemove(s.sw,0,1);
  }

//--- neue Zone, sofern im Umkreis von 2 ATR keine gleichartige liegt
void SmcZone(SZone &z[],const int typ,const double wert,const double atr,const int links)
  {
   const double b=atr*(g_hoehe/10.0);
   const double top=(typ==1 ? wert : wert+b),bottom=(typ==1 ? wert-b : wert);
   const double poi=(top+bottom)/2.0;
   const bool   da=(atr>0.0);
   if(da)
      for(int j=0; j<g_zonen; j++)
         if(z[j].an && poi>=z[j].poi-atr*2.0 && poi<=z[j].poi+atr*2.0)
            return;
//--- die älteste fällt heraus; gebrochene Zonen belegen ihren Platz weiter (wie im Original)
   for(int j=g_zonen-1; j>0; j--)
      z[j]=z[j-1];
   z[0].an=da;                        // ohne ATR (erste 50 Kerzen) bleibt die Zone unsichtbar
   z[0].top=top;
   z[0].bottom=bottom;
   z[0].poi=poi;
   z[0].links=links;
   z[0].touch=-1000000;
  }

//--- Schluss jenseits der Zone = BOS, sonst merken, ob die Kerze die Zone berührt
void SmcBruch(SSmc &s,SZone &z[],const int typ,const int i)
  {
   for(int j=0; j<g_zonen; j++)
     {
      if(!z[j].an)
         continue;
      if(typ==1 ? gC[i]<z[j].top : gC[i]>z[j].bottom)
        {
         if(typ==1 ? gH[i]>=z[j].bottom-g_tol*s.atr : gL[i]<=z[j].top+g_tol*s.atr)
            z[j].touch=i;
         continue;
        }
      z[j].an=false;
      s.bosTyp=typ;
      s.bosK=i;
      if(!g_draw)
         continue;
      const int n=ArraySize(s.bos);
      ArrayResize(s.bos,n+1,SMC_LISTE+1);
      s.bos[n].typ=typ;
      s.bos[n].y=z[j].poi;
      s.bos[n].a=z[j].links;
      s.bos[n].e=i;
      if(n+1>SMC_LISTE)
         ArrayRemove(s.bos,0,1);
     }
  }

void SmcZig(SSmc &s,const bool ersetzen)
  {
   if(!g_draw)
      return;
   int n=ArraySize(s.zig);
   if(ersetzen && n>0)
      n--;
   ArrayResize(s.zig,n+1,SMC_LISTE+1);
   s.zig[n].kH=s.zzHk;
   s.zig[n].yH=s.zzH;
   s.zig[n].kL=s.zzLk;
   s.zig[n].yL=s.zzL;
   if(n+1>SMC_LISTE)
      ArrayRemove(s.zig,0,1);
  }

void SmcZigZag(SSmc &s,const double hi,const double lo,const int c,const bool mx,const bool mn)
  {
   if(s.auf)
     {
      if(mn && lo<s.zzL)
        {
         s.zzL=lo;
         s.zzLk=c;
         SmcZig(s,true);
        }
      if(mx && hi>s.zzL)
        {
         s.zzH=hi;
         s.zzHk=c;
         s.auf=false;
         SmcZig(s,false);
        }
     }
   if(!s.auf)
     {
      if(mx && hi>s.zzH)
        {
         s.zzH=hi;
         s.zzHk=c;
         SmcZig(s,true);
        }
      if(mn && lo<s.zzH)
        {
         s.zzL=lo;
         s.zzLk=c;
         s.auf=true;
         SmcZig(s,false);
         if(mx && hi>s.zzL)
           {
            s.zzH=hi;
            s.zzHk=c;
            s.auf=false;
            SmcZig(s,false);
           }
        }
     }
  }

//--- eine Kerze verarbeiten
void SmcStep(SSmc &s,const int i)
  {
//--- ta.atr(50): Start mit SMA, danach RMA
   double tr=gH[i]-gL[i];
   if(i>0)
      tr=MathMax(tr,MathMax(MathAbs(gH[i]-gC[i-1]),MathAbs(gL[i]-gC[i-1])));
   if(s.trN<SMC_ATR)
     {
      s.trN++;
      s.trSum+=tr;
      if(s.trN==SMC_ATR)
         s.atr=s.trSum/SMC_ATR;
     }
   else
      s.atr=(s.atr*(SMC_ATR-1)+tr)/SMC_ATR;
//--- Hoch oder Tief in der Mitte des Fensters; bei Gleichstand gilt die neuere Kerze
   const int c=i-g_swing;
   if(c>=g_swing)
     {
      const double hi=gH[c],lo=gL[c];
      bool ph=true,pl=true,mx=true,mn=true;
      for(int j=1; j<=g_swing && (mx || mn); j++)
        {
         if(gH[c-j]>hi || gH[c+j]>hi)
            mx=false;
         if(gH[c+j]==hi)
            ph=false;
         if(gL[c-j]<lo || gL[c+j]<lo)
            mn=false;
         if(gL[c+j]==lo)
            pl=false;
        }
      if(ph && mx)
        {
         SmcSwing(s,1,hi,c,hi>=s.lastH);
         s.lastH=hi;
         SmcZone(s.sup,1,hi,s.atr,c);
        }
      else
         if(pl && mn)
           {
            SmcSwing(s,-1,lo,c,lo>=s.lastL);
            s.lastL=lo;
            SmcZone(s.dem,-1,lo,s.atr,c);
           }
      SmcZigZag(s,hi,lo,c,mx,mn);
     }
   SmcBruch(s,s.sup,1,i);
   SmcBruch(s,s.dem,-1,i);
  }

//--- was gilt nach der Kerze k, und stimmt SMC Lite nach der gewählten Regel zu?
uint SmcBits(const SSmc &s,const int k)
  {
   bool zl=false,zs=false;
   for(int j=0; j<g_zonen; j++)
     {
      if(s.dem[j].an && k-s.dem[j].touch<g_kerzen)
         zl=true;
      if(s.sup[j].an && k-s.sup[j].touch<g_kerzen)
         zs=true;
     }
   const bool frisch=(InpSmcBosMax<=0 || k-s.bosK<InpSmcBosMax);
   const bool bl=(s.bosTyp==1 && frisch),bs=(s.bosTyp==-1 && frisch);
   const bool tl=(s.stH==1 && s.stL==1),ts=(s.stH==-1 && s.stL==-1);
   bool l=true,h=true;
   switch(InpSmcRegel)
     {
      case SMC_ZONE:          l=zl;               h=zs;               break;
      case SMC_BOS:           l=bl;               h=bs;               break;
      case SMC_ODER:          l=(zl || bl);       h=(zs || bs);       break;
      case SMC_UND:           l=(zl && bl);       h=(zs && bs);       break;
      case SMC_STRUKTUR:      l=tl;               h=ts;               break;
      case SMC_ZONE_STRUKTUR: l=(zl && tl);       h=(zs && ts);       break;
      case SMC_BOS_STRUKTUR:  l=(bl && tl);       h=(bs && ts);       break;
      case SMC_ALLE:          l=(zl && bl && tl); h=(zs && bs && ts); break;
      default:                break;
     }
   return((zl ? M_ZL : 0)|(zs ? M_ZS : 0)|(bl ? M_BL : 0)|(bs ? M_BS : 0)|(tl ? M_TL : 0)|(ts ? M_TS : 0)|(l ? M_OL : 0)|(h ? M_OS : 0));
  }

//--- geschlossene Kerzen kommen genau einmal dran, die laufende bei jedem Tick auf einer Kopie
uint SmcBar(const int k)
  {
   if(k<g_n-1)
     {
      SmcStep(g_smc,k);
      return(SmcBits(g_smc,k));
     }
   g_smcV=g_smc;
   SmcStep(g_smcV,k);
   return(SmcBits(g_smcV,k));
  }

//--- wodurch SMC Lite an der Kerze k zustimmt (für Tooltips und Alarme)
string SmcGrund(const int k,const bool lang)
  {
   if(InpSmcRegel==SMC_AUS)
      return("");
   const uint m=aSmc[k];
   string t="";
   if((m&(lang ? M_ZL : M_ZS))!=0)
      t=(lang ? "Demand-Zone" : "Supply-Zone");
   if((m&(lang ? M_BL : M_BS))!=0)
      t+=(t=="" ? "" : ", ")+(lang ? "BOS nach oben" : "BOS nach unten");
   if((m&(lang ? M_TL : M_TS))!=0)
      t+=(t=="" ? "" : ", ")+(lang ? "HH + HL" : "LH + LL");
   return(t);
  }

//--- Regel als kurzer Text für das Dashboard
string SmcRegel(void)
  {
   const string z="Zone ("+IntegerToString(g_kerzen)+(g_kerzen==1 ? " Kerze" : " Kerzen")+(g_tol>0.0 ? ", bis "+Zahl(g_tol,4)+" ATR davor" : "")+")";
   const string b="BOS"+(InpSmcBosMax>0 ? " ("+IntegerToString(InpSmcBosMax)+" Kerzen)" : "");
   switch(InpSmcRegel)
     {
      case SMC_ZONE:          return(z);
      case SMC_BOS:           return(b);
      case SMC_ODER:          return(z+" oder "+b);
      case SMC_UND:           return(z+" + "+b);
      case SMC_STRUKTUR:      return("Struktur");
      case SMC_ZONE_STRUKTUR: return(z+" + Struktur");
      case SMC_BOS_STRUKTUR:  return(b+" + Struktur");
      case SMC_ALLE:          return(z+" + "+b+" + Struktur");
      default:                break;
     }
   return("aus");
  }

int g_liveK=-1;                       // zuletzt als laufende Kerze gerechnet

//+------------------------------------------------------------------+
//| Eine Kerze rechnen                                               |
//+------------------------------------------------------------------+
void CalcBar(const int k)
  {
   const int  i=k+g_off;
   const bool nochmal=(k==g_liveK);

//--- WaveTrend
   const double src=Src(InpWtSrc,k);
   const double esa=eEsa.Calc(k,src);
   const double de =eDe.Calc(k,MathAbs(src-esa));
   aCi[k]=(de>0.0 ? (src-esa)/(0.015*de) : NaN);
   const double wt1=eWt.Calc(k,aCi[k]);
   aWt1[k]=wt1;
   const double wt2=SmaAt(aWt1,k,g_wtMaLen);
   aWt2[k]=wt2;
   const double w1=R9(wt1),w2=R9(wt2),p1=(k>0 ? R9(aWt1[k-1]) : NaN),p2=(k>0 ? R9(aWt2[k-1]) : NaN);
   const bool   wtCross=((w1>w2 && p1<=p2) || (w1<w2 && p1>=p2));
   const bool   crossUp=(wtCross && w2-w1<=0.0),crossDn=(wtCross && w2-w1>=0.0);

//--- RSI und Money Flow
   const double rsi=rRsi.Calc(k,Src(InpRsiSrc,k),SrcP(InpRsiSrc,k));
   aRsi[k]=rsi;
   const double rg=gH[k]-gL[k];
   aMfR[k]=(rg>0.0 ? (gC[k]-gO[k])/rg*InpMfiMult : NaN);
   const double mfi=SmaAt(aMfR,k,g_mfiLen)-InpMfiPosY;

//--- Stochastic RSI
   double sx=Src(InpStSrc,k),sp=SrcP(InpStSrc,k);
   if(InpStLog)
     {
      sx=(sx>0.0 ? MathLog(sx) : NaN);
      sp=(sp>0.0 ? MathLog(sp) : NaN);
     }
   aStR[k]=rSt.Calc(k,sx,sp);
   const double slo=LowestAt(aStR,k,g_stLen),shi=HighestAt(aStR,k,g_stLen);
   aStX[k]=(R9(shi)>R9(slo) ? 100.0*(aStR[k]-slo)/(shi-slo) : NaN);
   aStKK[k]=SmaAt(aStX,k,g_stK);
   const double stD=SmaAt(aStKK,k,g_stD);
   const double stK=(InpStAvg ? (aStKK[k]+stD)/2.0 : aStKK[k]);
   aStK[k]=stK;

//--- Schaff Trend Cycle
   double tc=NaN;
   if(InpTcShow)
     {
      const double m=eTc1.Calc(k,Src(InpTcSrc,k))-eTc2.Calc(k,Src(InpTcSrc,k));
      aTcM[k]=m;
      const double al=LowestAt(aTcM,k,g_tcLen),be=HighestAt(aTcM,k,g_tcLen)-al;
      const double g0=(k>0 && Ok(aTcG[k-1]) ? aTcG[k-1] : 0.0);
      const double ga=(R9(be)>0.0 ? (m-al)/be*100.0 : g0);
      aTcG[k]=ga;
      const double d0=(k>0 ? aTcD[k-1] : NaN);
      aTcD[k]=(Ok(d0) ? d0+InpTcFactor*(ga-d0) : ga);
      const double ep=LowestAt(aTcD,k,g_tcLen),ze=HighestAt(aTcD,k,g_tcLen)-ep;
      const double e0=(k>0 && Ok(aTcE[k-1]) ? aTcE[k-1] : 0.0);
      const double et=(R9(ze)>0.0 ? (aTcD[k]-ep)/ze*100.0 : e0);
      aTcE[k]=et;
      const double s0=(k>0 ? aTcS[k-1] : NaN);
      tc=(Ok(s0) ? s0+InpTcFactor*(et-s0) : et);
      aTcS[k]=tc;
     }

//--- Divergenzen
   SDiv w,wb,wn,r,rn,st;
   vWt.Calc(k,aWt2,w);
   vWt2.Calc(k,aWt2,wb);
   vWtN.Calc(k,aWt2,wn);
   vRsi.Calc(k,aRsi,r);
   vRsiN.Calc(k,aRsi,rn);
   vSt.Calc(k,aStK,st);
   const bool wBearH=(InpHidNoLimit ? wn.bearH : w.bearH),wBullH=(InpHidNoLimit ? wn.bullH : w.bullH);
   const bool rBearH=(InpHidNoLimit ? rn.bearH : r.bearH),rBullH=(InpHidNoLimit ? rn.bullH : r.bullH);

//--- Signale wie im Original
   const bool buySignal =(crossUp && wt2<=InpOs1);
   const bool sellSignal=(crossDn && wt2>=InpOb1);
   const bool buyDiv =((InpWtShowDiv && (w.bull || wb.bull)) || (InpStShowDiv && st.bull) || (InpRsiShowDiv && r.bull));
   const bool sellDiv=((InpWtShowDiv && (w.bear || wb.bear)) || (InpStShowDiv && st.bear) || (InpRsiShowDiv && r.bear));

//--- Gold (im MCB-Preset liegt die Schwelle wie dort bei -100)
   const double osL3=(g_mcb ? -100.0 : InpOs3);
   aGRsi[k]=(w.fBot ? aRsi[k-2] : k>0 ? aGRsi[k-1] : NaN);
   const double lastRsi=(k>1 ? aGRsi[k-2] : NaN);
   const bool gold=(((InpWtShowDiv && w.bull) || (InpRsiShowDiv && r.bull)) && w.lowPrev<=osL3 && wt2>osL3
                    && w.lowPrev-wt2<=-5.0 && lastRsi<30.0);

//--- Sommi
   bool   soBear=false,soBull=false,diBear=false,diBull=false;
   double hv=NaN;
   if(g_needFlag)
     {
      const int j=hWave.Closed(gT[k]+g_sec);
      if(j>=0)
         hv=hWave.a[j];
      soBear=(mfi<InpSoMfBear && wt2>InpSoWtBear && crossDn && hv<InpSoVwapBear);
      soBull=(mfi>InpSoMfBull && wt2<InpSoWtBull && crossUp && hv>InpSoVwapBull);
     }
   if(g_needDia)
     {
      const bool u1=HaUp(hTf1,k,aH1o,aH1h,aH1l,aH1t);
      const bool u2=HaUp(hTf2,k,aH2o,aH2h,aH2l,aH2t);
      const bool da=(hTf1.n>0 && hTf2.n>0);
      diBear=(da && wt2>=InpSoDiaBear && crossDn && !u1 && !u2);
      diBull=(da && wt2<=InpSoDiaBull && crossUp && u1 && u2);
     }
   const bool somL=(soBull || diBull),somS=(soBear || diBear);

//--- MACD Colors
   if(InpMacdShow)
     {
      aMac[k]=0;
      const int j=(hMacd.n>0 ? hMacd.Closed(gT[k]+g_sec) : -1);
      if(j>=0 && Ok(hMacd.c[j]))
        {
         const bool up=(hMacd.b[j]>=hMacd.c[j]);
         const double mf=hMacd.a[j];
         aMac[k]=(uchar)(1+(up ? 0 : 8)+(mf>0.0 ? 1 : 0)+(mf<0.0 ? 2 : 0));
        }
     }

//--- QQE MOD
   bool lOk=true,sOk=true;
   if(InpQqeUse)
     {
      q1.Calc(k,Src(InpQqeSrc1,k),SrcP(InpQqeSrc1,k));
      q2.Calc(k,Src(InpQqeSrc2,k),SrcP(InpQqeSrc2,k));
      if(InpQqeMode==QQE_BALKEN)
        {
         const double ba=SmaAt(q1.tl,k,g_bbLen),dv=InpQqeBbMult*StdAt(q1.tl,k,g_bbLen);
         lOk=(q2.sr[k]-50.0>InpQqeThr && q1.sr[k]-50.0>ba+dv);
         sOk=(q2.sr[k]-50.0<-InpQqeThr && q1.sr[k]-50.0<ba-dv);
        }
      else
        {
         lOk=(q2.sr[k]-50.0>0.0);
         sOk=(q2.sr[k]-50.0<0.0);
        }
     }

//--- SMC Lite muss zustimmen
   const uint sm=SmcBar(k);
   aSmc[k]=sm;
   const bool jaL=((sm&M_OL)!=0),jaS=((sm&M_OS)!=0);
   lOk=(lOk && jaL);
   sOk=(sOk && jaS);

//--- frühe Divergenz und Super-Früherkennung (nur WT)
   bool e1b,e1u,e2b,e2u,s1b,s1u,s2b,s2u;
   vWt.Early(k,aWt2,e1b,e1u);
   vWt2.Early(k,aWt2,e2b,e2u);
   vWt.Super(k,aWt2,s1b,s1u);
   vWt2.Super(k,aWt2,s2b,s2u);
   const bool earBull=(InpWtShowDiv && (e1u || e2u)),earBear=(InpWtShowDiv && (e1b || e2b));
   const bool supL=(InpWtShowDiv && lOk && InpSigBuyDiv && (s1u || s2u) && Prob(k,1)>=InpDivSuMin);
   const bool supS=(InpWtShowDiv && sOk && InpSigSelDiv && (s1b || s2b) && Prob(k,-1)>=InpDivSuMin);
   const bool suL=(InpDivSu==SU_SIG && supL),suS=(InpDivSu==SU_SIG && supS);
   const uint v1=(k>0 ? aSig[k-1] : 0),v2=(k>1 ? aSig[k-2] : 0);
   const bool frSig=(InpDivFr==FR_SIG);

//--- gewählte Signale
   uint s=S_ALLE;
   if(lOk && InpSigBuySmall && crossUp)
      s|=S_BUYS;
   if(lOk && InpSigBuyBig && buySignal)
      s|=S_BUYB;
   if(lOk && InpSigBuyDiv && (suL || (frSig ? (earBull && (v1&S_SUL)==0) : (buyDiv && (v2&S_SUL)==0))))
      s|=S_BUYD;
   if(lOk && InpSigGold && gold)
      s|=S_GOLD;
   if(lOk && InpSigSomL && somL)
      s|=S_SOML;
   if(sOk && InpSigSelSmall && crossDn)
      s|=S_SELS;
   if(sOk && InpSigSelBig && sellSignal)
      s|=S_SELB;
   if(sOk && InpSigSelDiv && (suS || (frSig ? (earBear && (v1&S_SUS)==0) : (sellDiv && (v2&S_SUS)==0))))
      s|=S_SELD;
   if(sOk && InpSigSomS && somS)
      s|=S_SOMS;
   if(suL)
      s|=S_SUL;
   if(suS)
      s|=S_SUS;
   if(supL)
      s|=S_SUPL;
   if(supS)
      s|=S_SUPS;
   if(earBull && lOk && InpSigBuyDiv)
      s|=S_EARL;
   if(earBear && sOk && InpSigSelDiv)
      s|=S_EARS;
   if((InpDivFr==FR_WARN && (s&S_EARL)!=0) || (InpDivSu==SU_WARN && supL))
      s|=S_WARL;
   if((InpDivFr==FR_WARN && (s&S_EARS)!=0) || (InpDivSu==SU_WARN && supS))
      s|=S_WARS;
   aSig[k]=s;

//--- ungefilterte Signale (wie die Alarme im Original)
   aRaw[k]=(crossUp ? S_BUYS : 0)|(buySignal ? S_BUYB : 0)|(buyDiv ? S_BUYD : 0)|(gold ? S_GOLD : 0)|(somL ? S_SOML : 0)
           |(crossDn ? S_SELS : 0)|(sellSignal ? S_SELB : 0)|(sellDiv ? S_SELD : 0)|(somS ? S_SOMS : 0);

//--- ATR 14 für den Swing-Puffer
   double tr=rg;
   if(k>0)
      tr=MathMax(rg,MathMax(MathAbs(gH[k]-gC[k-1]),MathAbs(gL[k]-gC[k-1])));
   aAtr[k]=rAtr.Calc(k,tr);

//--- Buffer: Signale
   const bool lg=((s&S_LONG)!=0),sh=((s&S_SHORT)!=0);
   bLong[i] =(lg && !sh ? 1.0 : 0.0);
   bShort[i]=(sh && !lg ? 1.0 : 0.0);
   bBuyS[i]=(crossUp ? 1.0 : 0.0);
   bBuyB[i]=(buySignal ? 1.0 : 0.0);
   bBuyD[i]=(buyDiv ? 1.0 : 0.0);
   bGold[i]=(gold ? 1.0 : 0.0);
   bSomL[i]=(somL ? 1.0 : 0.0);
   bSelS[i]=(crossDn ? 1.0 : 0.0);
   bSelB[i]=(sellSignal ? 1.0 : 0.0);
   bSelD[i]=(sellDiv ? 1.0 : 0.0);
   bSomS[i]=(somS ? 1.0 : 0.0);
   bWarnL[i]=((s&S_WARL)!=0 ? 1.0 : 0.0);
   bWarnS[i]=((s&S_WARS)!=0 ? 1.0 : 0.0);
   bSmcL[i]=(jaL ? 1.0 : 0.0);
   bSmcS[i]=(jaS ? 1.0 : 0.0);

//--- Buffer: Werte
   bWt1[i]=Ev(wt1);
   bWt2[i]=Ev(wt2);
   bVwap[i]=Ev(wt1-wt2);
   bMfi[i]=Ev(mfi);
   bRsi[i]=Ev(rsi);
   bStK[i]=Ev(stK);
   bStD[i]=Ev(stD);
   bTc[i]=Ev(tc);

//--- Buffer: Linien und Punkte (nutzen beide Darstellungen)
   double rs=rsi;
   if(g_mcb)
      rs=eMcb.Calc(k,rMcb.Calc(k,Src(SRC_OHLC4,k),SrcP(SRC_OHLC4,k)));
   dRsi[i]=(InpRsiShow ? Ev(rs) : EMPTY_VALUE);
   if(g_mcb)
      dRsiC[i]=(rs>=65.0 ? 1.0 : rs<=30.0 ? 0.0 : 2.0);
   else
      dRsiC[i]=(rs<=InpRsiOs ? 0.0 : rs>=InpRsiOb ? 1.0 : 2.0);
   DivLine(dLb,aWt2,k,w.kTop,w.fTop && ((InpWtShowDiv && w.bear) || (InpWtShowHid && wBearH)),nochmal);
   DivLine(dLu,aWt2,k,w.kBot,w.fBot && ((InpWtShowDiv && w.bull) || (InpWtShowHid && wBullH)),nochmal);
   DivLine(dLb2,aWt2,k,wb.kTop,wb.fTop && InpDiv2Show && ((InpWtShowDiv && wb.bear) || (InpWtShowHid && wb.bearH)),nochmal);
   DivLine(dLu2,aWt2,k,wb.kBot,wb.fBot && InpDiv2Show && ((InpWtShowDiv && wb.bull) || (InpWtShowHid && wb.bullH)),nochmal);
   DivLine(dRb,aRsi,k,r.kTop,r.fTop && ((InpRsiShowDiv && r.bear) || (InpRsiShowHid && rBearH)),nochmal);
   DivLine(dRu,aRsi,k,r.kBot,r.fBot && ((InpRsiShowDiv && r.bull) || (InpRsiShowHid && rBullH)),nochmal);
   DivLine(dSb,aStK,k,st.kTop,st.fTop && ((InpStShowDiv && st.bear) || (InpStShowHid && st.bearH)),nochmal);
   DivLine(dSu,aStK,k,st.kBot,st.fBot && ((InpStShowDiv && st.bull) || (InpStShowHid && st.bullH)),nochmal);
   dTc[i]=Ev(tc);
   dSv[i]=(InpSoVwapShow ? Ev(eSv.Calc(k,hv)) : EMPTY_VALUE);
   dFb[i]=(InpSoFlagShow && soBear ? 108.0 : EMPTY_VALUE);
   dFu[i]=(InpSoFlagShow && soBull ? -108.0 : EMPTY_VALUE);
   dDb[i]=(InpSoDiaShow && diBear ? 108.0 : EMPTY_VALUE);
   dDu[i]=(InpSoDiaShow && diBull ? -108.0 : EMPTY_VALUE);
   dX[i]=(wtCross ? wt2 : EMPTY_VALUE);
   dXc[i]=(wt2-wt1>0.0 ? 1.0 : 0.0);
   const bool pL=(jaL || !InpSmcPunkte),pS=(jaS || !InpSmcPunkte);
   dCb[i]=(InpWtBuyShow && buySignal && pL ? -107.0 : EMPTY_VALUE);
   dCs[i]=(InpWtSellShow && sellSignal && pS ? 105.0 : EMPTY_VALUE);
   dVb[i]=EMPTY_VALUE;
   dVs[i]=EMPTY_VALUE;
   dGo[i]=EMPTY_VALUE;
   if(k>1)
     {
      dVb[i-2]=(InpWtDivShow && buyDiv && pL ? -106.0 : EMPTY_VALUE);
      dVs[i-2]=(InpWtDivShow && sellDiv && pS ? 106.0 : EMPTY_VALUE);
      dGo[i-2]=(InpWtGoldShow && gold && pL ? -106.0 : EMPTY_VALUE);
     }

//--- Buffer: Flächen (nur Darstellung "Einfach")
//    MT5 verfälscht die Farben, wo sich Flächen überlappen. Deshalb besteht die Welle hier aus drei Teilen nebeneinander:
//    dem gemeinsamen Kern und den Rändern, die nur zu WT1 oder nur zu WT2 gehören.
   if(InpRender==REND_MT5)
     {
      const bool aw=(InpWtShow && Ok(wt1) && Ok(wt2)),av=(InpVwapShow && Ok(wt2)),am=(InpMfiShow && Ok(mfi));
      const bool as=(InpStShow && !g_mcb && Ok(stK) && Ok(stD));
      const bool gegen=(wt1*wt2<=0.0),wt1aussen=(MathAbs(wt1)>MathAbs(wt2));
      const double kern=(gegen ? 0.0 : wt1aussen ? wt2 : wt1);
      dA1[i]=(aw ? (gegen || wt1aussen ? wt1 : kern) : EMPTY_VALUE);
      dA1z[i]=(aw ? kern : EMPTY_VALUE);
      dA2[i]=(aw ? kern : EMPTY_VALUE);
      dA2z[i]=(aw ? 0.0 : EMPTY_VALUE);
      dA3[i]=(aw ? (gegen || !wt1aussen ? wt2 : kern) : EMPTY_VALUE);
      dA3z[i]=(aw ? kern : EMPTY_VALUE);
      dAm[i]=(am ? (g_mcb ? mfi*2.4 : mfi) : EMPTY_VALUE);
      dAmC[i]=(mfi>0.0 ? 0.0 : 1.0);
      dVl[i]=(av ? wt1-wt2 : EMPTY_VALUE);
      const double bt=(g_mcb ? -93.0 : -95.0);
      dMb1[i]=(am ? (mfi>0.0 ? bt : -99.0) : EMPTY_VALUE);
      dMb2[i]=(am ? (mfi>0.0 ? -99.0 : bt) : EMPTY_VALUE);
      dStK[i]=(as ? stK : EMPTY_VALUE);
      dStD[i]=(as ? stD : EMPTY_VALUE);
     }
  }

//+------------------------------------------------------------------+
//| Einstieg und Stop-Loss                                           |
//+------------------------------------------------------------------+
// Einstieg zur Eröffnung der Kerze nach dem Signal. dir = 1 Long, -1 Short, 0 = kein Einstieg.
void EntryAt(const int k,int &dir,double &risk,uint &mask)
  {
   dir=0;
   risk=0.0;
   mask=0;
   const int g=(InpSlMode==SLM_ELEN ? k-2 : k-1);          // Signalkerze
   if(g<0)
      return;
   const uint s=aSig[g];
   const bool b=((s&S_LONG)!=0),v=((s&S_SHORT)!=0);
   if(b==v)
      return;
   const int d=(b ? 1 : -1);
//--- bei reinem Div/Gold-Signal ist die Signalkerze die Kerze am Punkt
   const bool nurL=((s&(S_BUYD|S_GOLD))!=0 && (s&(S_BUYS|S_BUYB|S_SOML))==0);
   const bool nurS=((s&S_SELD)!=0 && (s&(S_SELS|S_SELB|S_SOMS))==0);
   const int  fr=(InpDivFr==FR_SIG ? 1 : 2);
   const int  zur=(b ? (nurL ? ((s&S_GOLD)!=0 ? 2 : (s&S_SUL)!=0 ? 0 : fr) : 0) : (nurS ? ((s&S_SUS)!=0 ? 0 : fr) : 0));
   const int  sk=g-zur;
   double roh=NaN;
   switch(InpSlMode)
     {
      case SLM_SWING:
         if(b)
            roh=gO[k]-(LowestAt(gL,k-1,g_slLen)-InpSlAtrBuf*aAtr[k-1]);
         else
            roh=(HighestAt(gH,k-1,g_slLen)+InpSlAtrBuf*aAtr[k-1])-gO[k];
         break;
      case SLM_SIG:
         if(sk>=0)
            roh=(b ? gO[k]-gL[sk] : gH[sk]-gO[k])*InpSlMult;
         break;
      case SLM_SLEN:
         if(sk>=0)
            roh=(gH[sk]-gL[sk])*InpSlMult;
         break;
      case SLM_ELEN:
         roh=(gH[k-1]-gL[k-1])*InpSlMult;
         break;
      case SLM_ATR:
        {
         const int j=(hAtr.n>0 ? hAtr.Containing(gT[k]) : -1);
         if(j>0)
            roh=hAtr.a[j-1]*InpSlMult;
        }
      break;
     }
   if(InpSlMinPct>0.0)
      roh=MathMax(Ok(roh) ? roh : 0.0,gO[k]*InpSlMinPct/100.0);
   if(!(R9(roh)>0.0))
      return;
   dir=d;
   risk=roh;
   mask=s&0x3FF;
  }

//+------------------------------------------------------------------+
//| Trade-Statistik                                                  |
//+------------------------------------------------------------------+
// Pro RR-Stufe immer nur ein Trade gleichzeitig; Signale während eines offenen Trades werden ignoriert.
// Werden SL und TP in derselben Kerze berührt, zählt der Trade als Verlust. Gewinn = +RR, Verlust = -1 R.
double g_rr[],g_rSl[],g_rTp[],g_rSum[];
int    g_rDir[],g_rTr[],g_rWin[];
bool   g_rIn[];

void StatRR(const int k,const int dir,const double risk)
  {
   const int    m=ArraySize(g_rr);
   const double hi=R9(gH[k]),lo=R9(gL[k]);
   for(int i=0; i<m; i++)
     {
      if(dir!=0 && !g_rIn[i])
        {
         g_rIn[i]=true;
         g_rDir[i]=dir;
         g_rSl[i]=R9(gO[k]-dir*risk);
         g_rTp[i]=R9(gO[k]+dir*g_rr[i]*risk);
        }
      if(g_rIn[i])
        {
         const bool hS=(g_rDir[i]==1 ? lo<=g_rSl[i] : hi>=g_rSl[i]);
         const bool hT=(g_rDir[i]==1 ? hi>=g_rTp[i] : lo<=g_rTp[i]);
         if(hS || hT)
           {
            g_rTr[i]++;
            if(hT && !hS)
              {
               g_rWin[i]++;
               g_rSum[i]+=g_rr[i];
              }
            else
               g_rSum[i]-=1.0;
            g_rIn[i]=false;
           }
        }
     }
  }

//--- Backtest-Tabelle: jedes Signal ist ein eigener Trade
struct SSigT
  {
   int               dir;
   double            entry,risk;
   uint              mask;
   uchar             offen;           // Bit 0 bis 2 = TP1 bis TP3 noch offen
  };
SSigT g_st[];
int   g_stN=0;
int   g_sAnz[10],g_sZu[30],g_sWin[30];

void StatSig(const int k,const int dir,const double risk,const uint mask)
  {
   if(!InpTabShow)
      return;
   if(dir!=0)
     {
      if(ArraySize(g_st)<=g_stN)
         ArrayResize(g_st,g_stN+256);
      g_st[g_stN].dir=dir;
      g_st[g_stN].entry=gO[k];
      g_st[g_stN].risk=risk;
      g_st[g_stN].mask=mask;
      g_st[g_stN].offen=7;
      g_stN++;
      for(int t=0; t<10; t++)
         if((mask&(1<<t))!=0)
            g_sAnz[t]++;
     }
   const double tp[3]={InpTp1,InpTp2,InpTp3};
   const double hi=R9(gH[k]),lo=R9(gL[k]);
   for(int j=g_stN-1; j>=0; j--)
     {
      const int    d=g_st[j].dir;
      const double e=g_st[j].entry,q=g_st[j].risk;
      const bool   aus=(d==1 ? lo<=R9(e-q) : hi>=R9(e+q));
      for(int z=0; z<3; z++)
        {
         if((g_st[j].offen&(1<<z))==0)
            continue;
         if(aus || (d==1 ? hi>=R9(e+tp[z]*q) : lo<=R9(e-tp[z]*q)))
           {
            for(int t=0; t<10; t++)
               if((g_st[j].mask&(1<<t))!=0)
                 {
                  g_sZu[t*3+z]++;
                  if(!aus)
                     g_sWin[t*3+z]++;
                 }
            g_st[j].offen=(uchar)(g_st[j].offen&~(1<<z));
           }
        }
      if(g_st[j].offen==0)
        {
         g_stN--;
         g_st[j]=g_st[g_stN];
        }
     }
  }

//+------------------------------------------------------------------+
//| Positions-Boxen (Rechnung)                                       |
//+------------------------------------------------------------------+
struct SPos
  {
   int               dir,left,right;
   double            entry,sl,tp;
   int               res;             // 0 = offen, 1 = Gewinn, -1 = Verlust
   int               shown;           // was gerade als Objekt im Chart liegt
   bool              fertig;          // Objekte sind endgültig
  };
SPos   g_pos[];
int    g_posN=0;
int    g_open[];                      // Nummern der offenen Boxen
int    g_openN=0;
int    g_entryK=-1;                   // bis zu dieser Kerze sind Einstiege erledigt
int    g_pN=0,g_pWin=0;
double g_pSum=0.0,g_pFee=0.0;

void BoxEntry(const int k)
  {
   if(k<=g_entryK)
      return;
   g_entryK=k;
   if(!InpPosShow || (!InpPosMulti && g_openN>0))
      return;
   int    d;
   double q;
   uint   m;
   EntryAt(k,d,q,m);
   if(d==0)
      return;
   if(ArraySize(g_pos)<=g_posN)
      ArrayResize(g_pos,g_posN+1,RESERVE);
   g_pos[g_posN].dir=d;
   g_pos[g_posN].left=k;
   g_pos[g_posN].right=k+1;
   g_pos[g_posN].entry=gO[k];
   g_pos[g_posN].sl=gO[k]-d*q;
   g_pos[g_posN].tp=gO[k]+d*InpPosRR*q;
   g_pos[g_posN].res=0;
   g_pos[g_posN].shown=0;
   g_pos[g_posN].fertig=false;
   if(ArraySize(g_open)<=g_openN)
      ArrayResize(g_open,g_openN+1,256);
   g_open[g_openN++]=g_posN;
   g_posN++;
  }

//--- 1 = TP, -1 = SL (oder beides), 0 = noch offen
int BoxHit(const SPos &p,const int k)
  {
   const double hi=R9(gH[k]),lo=R9(gL[k]),sl=R9(p.sl),tp=R9(p.tp);
   const bool   s=(p.dir==1 ? lo<=sl : hi>=sl);
   const bool   t=(p.dir==1 ? hi>=tp : lo<=tp);
   return(s ? -1 : t ? 1 : 0);
  }

void BoxClose(const int k)
  {
   for(int j=g_openN-1; j>=0; j--)
     {
      const int n=g_open[j];
      const int h=BoxHit(g_pos[n],k);
      if(h==0)
         continue;
      g_pos[n].res=h;
      g_pos[n].right=MathMax(k,g_pos[n].left+1);
      g_pN++;
      g_pWin+=(h==1 ? 1 : 0);
      g_pSum+=(h==1 ? InpPosRR : -1.0);
      g_pFee+=InpFeePct/100.0*(g_pos[n].entry+(h==1 ? g_pos[n].tp : g_pos[n].sl))/MathAbs(g_pos[n].entry-g_pos[n].sl);
      g_openN--;
      for(int z=j; z<g_openN; z++)
         g_open[z]=g_open[z+1];
     }
  }

//+------------------------------------------------------------------+
//| Labels (Liste, gezeichnet wird später)                           |
//+------------------------------------------------------------------+
struct SLab
  {
   datetime          t;
   double            y;
   bool              buy;             // true = unter der Kerze
   bool              kasten;          // false = nur kleines Zeichen
   string            txt,grund;
   color             bg,fg;
   int               lift,hoehe;      // Abstand zur Kerze, falls dort schon ein Label steht
   int               im;              // Bild
   int               id;
   bool              da;
  };
struct SConn
  {
   datetime          t1,t2;
   double            y1,y2;
   color             c;
   int               id;
   bool              da;
  };
SLab  g_lab[];
int   g_labN=0,g_labId=0;
SConn g_con[];
int   g_conN=0;

string g_grL="",g_grS="";             // wodurch SMC Lite an der gerade bearbeiteten Kerze zustimmt

void AddLab(const int k,const bool buy,const string txt,const color bg,const color fg,const bool kasten)
  {
   if(g_labN>=2*MAXLABELS)            // Liste kürzen, die alten Labels sind längst ausgeblendet
     {
      for(int j=0; j<MAXLABELS; j++)
         if(g_lab[j].da)
            ObjectDelete(0,g_pre+"L"+IntegerToString(g_lab[j].id));
      for(int j=0; j<MAXLABELS; j++)
         g_lab[j]=g_lab[j+MAXLABELS];
      g_labN=MAXLABELS;
     }
   if(ArraySize(g_lab)<2*MAXLABELS)
      ArrayResize(g_lab,2*MAXLABELS);
   g_lab[g_labN].t=gT[k];
   g_lab[g_labN].y=(InpLblPrice ? (buy ? gL[k] : gH[k]) : (buy ? -110.0 : 110.0));
   g_lab[g_labN].buy=buy;
   g_lab[g_labN].kasten=kasten;
   g_lab[g_labN].txt=txt;
   g_lab[g_labN].grund=(buy ? g_grL : g_grS);
   g_lab[g_labN].bg=bg;
   g_lab[g_labN].fg=fg;
   g_lab[g_labN].lift=0;
   g_lab[g_labN].hoehe=0;
   g_lab[g_labN].im=-1;
   g_lab[g_labN].id=g_labId++;
   g_lab[g_labN].da=false;
   g_labN++;
  }

void AddConn(const int k1,const int k2,const bool buy,const color c)
  {
   if(g_conN>=2*MAXLABELS)
     {
      for(int j=0; j<MAXLABELS; j++)
         if(g_con[j].da)
            ObjectDelete(0,g_pre+"C"+IntegerToString(g_con[j].id));
      for(int j=0; j<MAXLABELS; j++)
         g_con[j]=g_con[j+MAXLABELS];
      g_conN=MAXLABELS;
     }
   if(ArraySize(g_con)<2*MAXLABELS)
      ArrayResize(g_con,2*MAXLABELS);
   g_con[g_conN].t1=gT[k1];
   g_con[g_conN].t2=gT[k2];
   g_con[g_conN].y1=(InpLblPrice ? (buy ? gL[k1] : gH[k1]) : (buy ? -110.0 : 110.0));
   g_con[g_conN].y2=(InpLblPrice ? (buy ? gL[k2] : gH[k2]) : (buy ? -110.0 : 110.0));
   g_con[g_conN].c=c;
   g_con[g_conN].id=g_labId++;
   g_con[g_conN].da=false;
   g_conN++;
  }

//--- Div/Gold: am Punkt, an der Kerze der Bestätigung oder beides mit Linie
void AddDivLab(const int k,const int off,const bool buy,const string txt,const color bg,const color fg)
  {
   const int p=MathMax(0,k-off);
   AddLab(InpDivAnz==DIV_FIX ? k : p,buy,txt,bg,fg,true);
   if(InpDivAnz==DIV_BEI && off>0)
     {
      AddLab(k,buy,ShortToString((ushort)(buy ? 0x25B2 : 0x25BC)),bg,bg,false);
      AddConn(p,k,buy,bg);
     }
  }

string AddTxt(const string a,const string b) { return(a=="" ? b : a+"\n"+b); }
string Pct(const double x) { return(DoubleToString(x,0)+"%"); }

void MakeLabels(const int k)
  {
   if(!InpLblShow || !g_draw)
      return;
   const uint s=aSig[k],r=aRaw[k],v1=(k>0 ? aSig[k-1] : 0),v2=(k>1 ? aSig[k-2] : 0);
   if((s&~S_ALLE)==0 && (v2&(S_SUL|S_SUS))==0)
      return;
   g_grL=SmcGrund(k,true);
   g_grS=SmcGrund(k,false);
   const int fr=(InpDivFr==FR_SIG ? 1 : 2);
//--- Signale an dieser Kerze (Farbe = Punkt mit der höchsten Stufe)
   string t="";
   if((s&S_BUYB)!=0)
      t=AddTxt(t,"BUY");
   else
      if((s&S_BUYS)!=0)
         t=AddTxt(t,"Buy");
   if((s&S_SOML)!=0)
      t=AddTxt(t,"Sommi");
   if(t!="")
      AddLab(k,true,t,(s&S_BUYB)!=0 ? COL_GREEN : (s&S_SOML)!=0 ? COL_BLUEL : InpColDotUp,clrBlack,true);
   t="";
   if((s&S_SELB)!=0)
      t=AddTxt(t,"SELL");
   else
      if((s&S_SELS)!=0)
         t=AddTxt(t,"Sell");
   if((s&S_SOMS)!=0)
      t=AddTxt(t,"Sommi");
   if(t!="")
      AddLab(k,false,t,(s&S_SELB)!=0 ? COL_RED : (s&S_SOMS)!=0 ? COL_PINK : InpColDotDn,clrWhite,true);
//--- Divergenz/Gold
   if((s&S_GOLD)!=0)
      AddDivLab(k,(v2&S_SUL)!=0 ? 0 : 2,true,"GOLD",COL_ORANGE,clrBlack);
   else
      if((s&S_BUYD)!=0)
         AddDivLab(k,(s&S_SUL)!=0 ? 0 : fr,true,"BUY Div"+((s&S_SUL)!=0 ? " "+Pct(Prob(k,1)) : ""),COL_GREEN,clrBlack);
   if((s&S_SELD)!=0)
      AddDivLab(k,(s&S_SUS)!=0 ? 0 : fr,false,"SELL Div"+((s&S_SUS)!=0 ? " "+Pct(Prob(k,-1)) : ""),COL_RED,clrWhite);
//--- Super-Signal wurde inzwischen bestätigt: Haken an der Kerze der Bestätigung
   if((v2&S_SUL)!=0 && (r&S_BUYD)!=0 && (s&S_GOLD)==0 && InpDivAnz!=DIV_PKT)
      AddLab(k,true,ShortToString(0x2714),COL_GREEN,COL_GREEN,false);
   if((v2&S_SUS)!=0 && (r&S_SELD)!=0 && InpDivAnz!=DIV_PKT)
      AddLab(k,false,ShortToString(0x2714),COL_RED,COL_RED,false);
//--- Vorwarnungen
   if(InpDivSu==SU_WARN && (s&S_SUPL)!=0)
      AddLab(k,true,Pct(Prob(k,1)),COL_YELLOW,COL_YELLOW,false);
   if(InpDivSu==SU_WARN && (s&S_SUPS)!=0)
      AddLab(k,false,Pct(Prob(k,-1)),COL_YELLOW,COL_YELLOW,false);
   if(InpDivFr==FR_WARN && (s&S_EARL)!=0 && (v1&S_SUL)==0)
      AddLab(k,true,"?",COL_YELLOW,COL_YELLOW,false);
   if(InpDivFr==FR_WARN && (s&S_EARS)!=0 && (v1&S_SUS)==0)
      AddLab(k,false,"?",COL_YELLOW,COL_YELLOW,false);
  }

//+------------------------------------------------------------------+
//| Alarme                                                           |
//+------------------------------------------------------------------+
datetime g_alAb=0;                    // erst ab dieser Kerze melden
datetime g_alBar=0;                   // zuletzt gemeldete Kerze
uint     g_alMask=0;                  // was an dieser Kerze schon gemeldet wurde

string TfName(const ENUM_TIMEFRAMES tf)
  {
   string s=EnumToString(tf==PERIOD_CURRENT ? _Period : tf);
   StringReplace(s,"PERIOD_","");
   return(s);
  }

string SigNames(const uint s,const bool lang)
  {
   string t="";
   if(lang)
     {
      if((s&S_BUYS)!=0)
         t+=(t=="" ? "" : ", ")+"Buy klein";
      if((s&S_BUYB)!=0)
         t+=(t=="" ? "" : ", ")+"BUY";
      if((s&S_BUYD)!=0)
         t+=(t=="" ? "" : ", ")+"BUY Div";
      if((s&S_GOLD)!=0)
         t+=(t=="" ? "" : ", ")+"GOLD";
      if((s&S_SOML)!=0)
         t+=(t=="" ? "" : ", ")+"Sommi";
     }
   else
     {
      if((s&S_SELS)!=0)
         t+=(t=="" ? "" : ", ")+"Sell klein";
      if((s&S_SELB)!=0)
         t+=(t=="" ? "" : ", ")+"SELL";
      if((s&S_SELD)!=0)
         t+=(t=="" ? "" : ", ")+"SELL Div";
      if((s&S_SOMS)!=0)
         t+=(t=="" ? "" : ", ")+"Sommi";
     }
   return(t);
  }

void Alarm(const int k)
  {
   if(!InpAlPopup && !InpAlPush && !InpAlMail && !InpAlSound)
      return;
   if(gT[k]<g_alAb || gT[k]<g_alBar)
      return;
   if(gT[k]!=g_alBar)
     {
      g_alBar=gT[k];
      g_alMask=0;
     }
   const uint s=aSig[k],r=aRaw[k];
   const bool lg=((s&S_LONG)!=0),sh=((s&S_SHORT)!=0);
   uint   m=0;
   string t[12];
   if(InpAl1 && lg && !sh)
     {
      m|=1;
      t[0]="Long-Signal ("+SigNames(s,true)+(InpSmcRegel==SMC_AUS ? "" : " | SMC: "+SmcGrund(k,true))+")";
     }
   if(InpAl2 && sh && !lg)
     {
      m|=2;
      t[1]="Short-Signal ("+SigNames(s,false)+(InpSmcRegel==SMC_AUS ? "" : " | SMC: "+SmcGrund(k,false))+")";
     }
   if(InpAl3 && (s&(S_WARL|S_WARS))!=0)
     {
      m|=4;
      t[2]="Div-Vorwarnung "+((s&S_WARL)!=0 ? "Long" : "Short");
     }
   if(InpAl4 && (r&S_BUYB)!=0)
     {
      m|=8;
      t[3]="Buy (Big green circle)";
     }
   if(InpAl5 && (r&S_BUYD)!=0)
     {
      m|=16;
      t[4]="Buy (Big green circle + Div)";
     }
   if(InpAl6 && (r&S_GOLD)!=0)
     {
      m|=32;
      t[5]="GOLD Buy (Big GOLDEN circle)";
     }
   if(InpAl7 && (r&S_SOML)!=0)
     {
      m|=64;
      t[6]="Sommi bullish flag/diamond";
     }
   if(InpAl8 && (r&S_BUYS)!=0)
     {
      m|=128;
      t[7]="Buy (Small green dot)";
     }
   if(InpAl9 && (r&S_SOMS)!=0)
     {
      m|=256;
      t[8]="Sommi bearish flag/diamond";
     }
   if(InpAl10 && (r&S_SELB)!=0)
     {
      m|=512;
      t[9]="Sell (Big red circle)";
     }
   if(InpAl11 && (r&S_SELD)!=0)
     {
      m|=1024;
      t[10]="Sell (Big red circle + Div)";
     }
   if(InpAl12 && (r&S_SELS)!=0)
     {
      m|=2048;
      t[11]="Sell (Small red dot)";
     }
   m&=~g_alMask;
   if(m==0)
      return;
   g_alMask|=m;
   string x="";
   for(int j=0; j<12; j++)
      if((m&(1<<j))!=0)
         x+=(x=="" ? "" : " | ")+t[j];
   const string kopf="VMC + SMC "+_Symbol+" "+TfName(_Period);
   const string msg=kopf+": "+x+", Kurs "+DoubleToString(gC[k],_Digits);
   if(InpAlPopup)
      Alert(msg);
   if(InpAlPush)
      SendNotification(StringSubstr(msg,0,250));
   if(InpAlMail)
      SendMail(kopf,msg+"\nKerze: "+TimeToString(gT[k]));
   if(InpAlSound)
      PlaySound(InpAlFile);
  }

//+------------------------------------------------------------------+
//| Ablauf der Rechnung                                              |
//+------------------------------------------------------------------+
int  g_done=-1;                       // letzte fertig verarbeitete (geschlossene) Kerze
bool g_draw=true;                     // zeichnen erlaubt
bool g_erst=true;                     // allererste Rechnung

void ResetAll(void)
  {
   InitCalc();
   SmcReset();
   g_done=-1;
   g_entryK=-1;
   g_liveK=-1;
   ClearObjects();
   g_labN=0;
   g_conN=0;
   g_posN=0;
   g_openN=0;
   g_pN=0;
   g_pWin=0;
   g_pSum=0.0;
   g_pFee=0.0;
   g_stN=0;
   ArrayInitialize(g_sAnz,0);
   ArrayInitialize(g_sZu,0);
   ArrayInitialize(g_sWin,0);
   ArrayInitialize(g_rSum,0.0);
   ArrayInitialize(g_rTr,0);
   ArrayInitialize(g_rWin,0);
   ArrayInitialize(g_rDir,0);
   ArrayInitialize(g_rIn,false);
  }

//--- rechnet ab Kerze "from"; die letzte Kerze ist die laufende
void Rechne(const int from)
  {
   const int last=g_n-1;
   for(int k=from; k<=last; k++)
      CalcBar(k);
   g_liveK=last;
   bool neu=false;
   for(int k=g_done+1; k<last; k++)
     {
      BoxEntry(k);
      int    d;
      double q;
      uint   m;
      EntryAt(k,d,q,m);
      StatRR(k,d,q);
      StatSig(k,d,q,m);
      BoxClose(k);
      MakeLabels(k);
      if(k==last-1)
         Alarm(k);
      g_done=k;
      neu=true;
     }
   BoxEntry(last);
   if(InpAlWann==AL_SOFORT)
      Alarm(last);
   if(neu)
     {
      g_tabDirty=true;
      g_objDirty=true;
     }
   g_oscDirty=true;
   g_boxDirty=true;
  }

void FillEmpty(void)
  {
   ArrayInitialize(bLong,0.0);
   ArrayInitialize(bShort,0.0);
   ArrayInitialize(bBuyS,0.0);
   ArrayInitialize(bBuyB,0.0);
   ArrayInitialize(bBuyD,0.0);
   ArrayInitialize(bGold,0.0);
   ArrayInitialize(bSomL,0.0);
   ArrayInitialize(bSelS,0.0);
   ArrayInitialize(bSelB,0.0);
   ArrayInitialize(bSelD,0.0);
   ArrayInitialize(bSomS,0.0);
   ArrayInitialize(bWarnL,0.0);
   ArrayInitialize(bWarnS,0.0);
   ArrayInitialize(bWt1,EMPTY_VALUE);
   ArrayInitialize(bWt2,EMPTY_VALUE);
   ArrayInitialize(bVwap,EMPTY_VALUE);
   ArrayInitialize(bMfi,EMPTY_VALUE);
   ArrayInitialize(bRsi,EMPTY_VALUE);
   ArrayInitialize(bStK,EMPTY_VALUE);
   ArrayInitialize(bStD,EMPTY_VALUE);
   ArrayInitialize(bTc,EMPTY_VALUE);
   ArrayInitialize(dA1,EMPTY_VALUE);
   ArrayInitialize(dA1z,EMPTY_VALUE);
   ArrayInitialize(dA2,EMPTY_VALUE);
   ArrayInitialize(dA2z,EMPTY_VALUE);
   ArrayInitialize(dA3,EMPTY_VALUE);
   ArrayInitialize(dA3z,EMPTY_VALUE);
   ArrayInitialize(dAm,EMPTY_VALUE);
   ArrayInitialize(dAmC,0.0);
   ArrayInitialize(dVl,EMPTY_VALUE);
   ArrayInitialize(dMb1,EMPTY_VALUE);
   ArrayInitialize(dMb2,EMPTY_VALUE);
   ArrayInitialize(dLb,EMPTY_VALUE);
   ArrayInitialize(dLu,EMPTY_VALUE);
   ArrayInitialize(dLb2,EMPTY_VALUE);
   ArrayInitialize(dLu2,EMPTY_VALUE);
   ArrayInitialize(dRsi,EMPTY_VALUE);
   ArrayInitialize(dRsiC,0.0);
   ArrayInitialize(dRb,EMPTY_VALUE);
   ArrayInitialize(dRu,EMPTY_VALUE);
   ArrayInitialize(dStK,EMPTY_VALUE);
   ArrayInitialize(dStD,EMPTY_VALUE);
   ArrayInitialize(dSb,EMPTY_VALUE);
   ArrayInitialize(dSu,EMPTY_VALUE);
   ArrayInitialize(dTc,EMPTY_VALUE);
   ArrayInitialize(dSv,EMPTY_VALUE);
   ArrayInitialize(dFb,EMPTY_VALUE);
   ArrayInitialize(dFu,EMPTY_VALUE);
   ArrayInitialize(dDb,EMPTY_VALUE);
   ArrayInitialize(dDu,EMPTY_VALUE);
   ArrayInitialize(dX,EMPTY_VALUE);
   ArrayInitialize(dXc,0.0);
   ArrayInitialize(dCb,EMPTY_VALUE);
   ArrayInitialize(dCs,EMPTY_VALUE);
   ArrayInitialize(dVb,EMPTY_VALUE);
   ArrayInitialize(dVs,EMPTY_VALUE);
   ArrayInitialize(dGo,EMPTY_VALUE);
   ArrayInitialize(bSmcL,0.0);
   ArrayInitialize(bSmcS,0.0);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],const double &open[],const double &high[],
                const double &low[],const double &close[],const long &tick_volume[],const long &volume[],const int &spread[])
  {
   if(rates_total<10)
      return(0);
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(open,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);

   bool voll=(prev_calculated<=0 || prev_calculated>rates_total || g_n<1 || prev_calculated!=g_n+g_off || gT[0]!=time[g_off]);
   if(!voll && g_htfWait && LoadHtf())
      voll=true;                      // Daten der höheren Zeitrahmen sind inzwischen da
   if(voll)
     {
      SetupHtf();
      g_off=(InpMaxBars>0 ? MathMax(0,rates_total-MathMax(InpMaxBars,300)) : 0);
      ResetAll();
      FillEmpty();
     }
   const int alt=g_n;
   const int from=(voll ? 0 : prev_calculated-1-g_off);
   g_n=rates_total-g_off;
   if(voll || g_n!=alt)
      SizeCalc(g_n);
   for(int k=from; k<g_n; k++)
     {
      gT[k]=time[k+g_off];
      gO[k]=open[k+g_off];
      gH[k]=high[k+g_off];
      gL[k]=low[k+g_off];
      gC[k]=close[k+g_off];
     }
   if(g_erst)
     {
      g_erst=false;
      g_alAb=gT[g_n-1];
     }
   if(voll || g_n!=alt)
      g_htfWait=!LoadHtf();
   Rechne(from);
   Paint(voll);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Zeichenfläche mit Transparenz                                    |
//+------------------------------------------------------------------+
// Farben liegen als ARGB mit eingerechneter Deckkraft vor (premultiplied).
uint Pm(const color c,const double transp)
  {
   const uint a=(uint)MathRound((100.0-MathMin(100.0,MathMax(0.0,transp)))*2.55);
   const uint r=((uint)c&0xFF),g=(((uint)c>>8)&0xFF),b=(((uint)c>>16)&0xFF);
   return((a<<24)|((r*a/255)<<16)|((g*a/255)<<8)|(b*a/255));
  }
uint Scl(const uint p,const double f)
  {
   if(f>=1.0)
      return(p);
   if(f<=0.0)
      return(0);
   const uint m=(uint)(f*256.0);
   return(((((p&0x00FF00FF)*m)>>8)&0x00FF00FF)|((((p>>8)&0x00FF00FF)*m)&0xFF00FF00));
  }
uint Over(const uint d,const uint s)
  {
   const uint ia=255-(s>>24);
   if(ia==0)
      return(s);
   uint rb=(d&0x00FF00FF)*ia+0x00800080;
   rb=((rb+((rb>>8)&0x00FF00FF))>>8)&0x00FF00FF;
   uint ag=((d>>8)&0x00FF00FF)*ia+0x00800080;
   ag=(ag+((ag>>8)&0x00FF00FF))&0xFF00FF00;
   return(s+rb+ag);
  }
//--- Farbe c mit Transparenz über den Hintergrund gelegt (für Objekte ohne Transparenz)
color Mix(const color c,const double transp,const color bg)
  {
   const double f=1.0-MathMin(100.0,MathMax(0.0,transp))/100.0;
   const int r=(int)MathRound(((uint)c&0xFF)*f+((uint)bg&0xFF)*(1.0-f));
   const int g=(int)MathRound((((uint)c>>8)&0xFF)*f+(((uint)bg>>8)&0xFF)*(1.0-f));
   const int b=(int)MathRound((((uint)c>>16)&0xFF)*f+(((uint)bg>>16)&0xFF)*(1.0-f));
   return((color)((b<<16)|(g<<8)|r));
  }

uchar g_cov[];                        // Deckung je Pixel für geglättete Linien
int   g_c1[],g_c2[];                  // berührter Bereich je Spalte
int   g_cx1=INT_MAX,g_cx2=-1;

class CLayer
  {
   int               m_sw,m_sh;
public:
   uint              px[];
   int               w,h;
   string            obj,res;
                     CLayer(void) { w=0; h=0; m_sw=-1; m_sh=-1; }
   void              Name(const string n) { obj=n; res="::"+n; }
   void              Alloc(const int W,const int H,const uint c=0)
     {
      w=W;
      h=H;
      if(ArraySize(px)<W*H)
         ArrayResize(px,W*H);
      ArrayFill(px,0,W*H,c);
      if(ArraySize(g_cov)<W*H)
        {
         ArrayResize(g_cov,W*H);
         ArrayInitialize(g_cov,0);
        }
      if(ArraySize(g_c1)<W)
        {
         ArrayResize(g_c1,W);
         ArrayResize(g_c2,W);
         ArrayInitialize(g_c1,INT_MAX);
         ArrayInitialize(g_c2,-1);
        }
     }
   bool              Show(const int win,const bool back)
     {
      if(w<1 || h<1 || !ResourceCreate(res,px,w,h,0,0,w,COLOR_FORMAT_ARGB_RAW))
         return(false);
      int f=ObjectFind(0,obj);
      if(f>=0 && f!=win)
        {
         ObjectDelete(0,obj);
         f=-1;
        }
      if(f<0)
        {
         if(!ObjectCreate(0,obj,OBJ_BITMAP_LABEL,win,0,0))
            return(false);
         ObjectSetInteger(0,obj,OBJPROP_BACK,back);
         ObjectSetInteger(0,obj,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,obj,OBJPROP_HIDDEN,true);
         ObjectSetString(0,obj,OBJPROP_TOOLTIP,"\n");
         m_sw=-1;
        }
      if(w!=m_sw || h!=m_sh)
        {
         ObjectSetString(0,obj,OBJPROP_BMPFILE,res);
         m_sw=w;
         m_sh=h;
        }
      return(true);
     }
   //--- MT5 zeichnet Objekte in der Reihenfolge des Anlegens: neu anlegen = ganz nach oben
   void              Front(const int win)
     {
      if(obj!="" && ObjectFind(0,obj)>=0)
        {
         ObjectDelete(0,obj);
         Show(win,false);
        }
     }
   void              Kill(void)
     {
      if(obj!="")
         ObjectDelete(0,obj);
      if(res!="")
         ResourceFree(res);
      m_sw=-1;
     }
   void              Dot(const int x,const int y,const uint p)
     {
      if(x>=0 && x<w && y>=0 && y<h)
        {
         const int i=y*w+x;
         px[i]=Over(px[i],p);
        }
     }
   //--- senkrechter Strich von t bis b mit weichen Enden
   void              VSpan(const int x,double t,double b,const uint p)
     {
      if(x<0 || x>=w)
         return;
      t+=0.5;
      b+=0.5;
      if(t<0.0)
         t=0.0;
      if(b>h)
         b=h;
      if(b<=t)
         return;
      const int it=(int)t,ib=(int)b;
      if(it==ib)
        {
         Dot(x,it,Scl(p,b-t));
         return;
        }
      Dot(x,it,Scl(p,1.0-(t-it)));
      int i=(it+1)*w+x;
      for(int y=it+1; y<ib; y++,i+=w)
         px[i]=Over(px[i],p);
      if(b-ib>0.0)
         Dot(x,ib,Scl(p,b-ib));
     }
   void              Rect(int x1,int y1,int x2,int y2,const uint p)
     {
      x1=MathMax(0,x1);
      y1=MathMax(0,y1);
      x2=MathMin(w-1,x2);
      y2=MathMin(h-1,y2);
      for(int y=y1; y<=y2; y++)
        {
         int i=y*w+x1;
         for(int x=x1; x<=x2; x++,i++)
            px[i]=Over(px[i],p);
        }
     }
   void              Frame(const int x1,const int y1,const int x2,const int y2,const uint p)
     {
      Rect(x1,y1,x2,y1,p);
      if(y2>y1)
         Rect(x1,y2,x2,y2,p);
      Rect(x1,y1+1,x1,y2-1,p);
      if(x2>x1)
         Rect(x2,y1+1,x2,y2-1,p);
     }
   //--- waagerechte Linie über die ganze Breite, dick in Pixeln
   void              HLine(const double yc,const int dick,const uint p,const bool punkte)
     {
      const int y1=(int)MathRound(yc-(dick-1)/2.0);
      for(int y=y1; y<y1+dick; y++)
        {
         if(y<0 || y>=h)
            continue;
         int i=y*w;
         for(int x=0; x<w; x++,i++)
            if(!punkte || (x&3)==0)
               px[i]=Over(px[i],p);
        }
     }
   void              Disc(const double cx,const double cy,const double r,const uint p)
     {
      for(int y=(int)MathFloor(cy-r-1.0); y<=(int)MathCeil(cy+r+1.0); y++)
         for(int x=(int)MathFloor(cx-r-1.0); x<=(int)MathCeil(cx+r+1.0); x++)
           {
            const double c=r+0.5-MathSqrt((x-cx)*(x-cx)+(y-cy)*(y-cy));
            if(c>0.0)
               Dot(x,y,Scl(p,c));
           }
     }
   //--- geglättete Linien: erst Deckung sammeln, dann einmal einfärben (keine dunklen Knoten bei Transparenz)
   void              CovDot(const int x,const int y,const double c)
     {
      if(x<0 || x>=w || y<0 || y>=h || c<=0.0)
         return;
      const uchar v=(uchar)(c>=1.0 ? 255 : (int)(c*255.0));
      const int   i=y*w+x;
      if(g_cov[i]<v)
         g_cov[i]=v;
      if(y<g_c1[x])
         g_c1[x]=y;
      if(y>g_c2[x])
         g_c2[x]=y;
      if(x<g_cx1)
         g_cx1=x;
      if(x>g_cx2)
         g_cx2=x;
     }
   void              CovSeg(double xa,double ya,double xb,double yb,const double hw,const double an=0.0,const double aus=0.0)
     {
      const double dx=xb-xa,dy=yb-ya;
      const bool   flach=(MathAbs(dx)>=MathAbs(dy));
      if(flach ? dx<0.0 : dy<0.0)
        {
         double z=xa;
         xa=xb;
         xb=z;
         z=ya;
         ya=yb;
         yb=z;
        }
      const double la=(flach ? xb-xa : yb-ya);
      if(la<=0.0)
        {
         CovDisc(xa,ya,hw);
         return;
        }
      const double s=(flach ? (yb-ya)/la : (xb-xa)/la);
      const double f=MathSqrt(1.0+s*s),hb=hw*f;
      const double a0=(flach ? xa : ya),q0=(flach ? ya : xa);
      const int    p1=(int)MathMax(0.0,MathCeil(a0-0.5)),p2=(int)MathMin((flach ? w : h)-1.0,MathFloor(a0+la+0.5));
      for(int p=p1; p<=p2; p++)
        {
         const double d=MathMin(la,MathMax(0.0,p-a0));
         if(an>0.0 && MathMod(d*f,an+aus)>=an)
            continue;
         const double q=q0+s*d;
         double t=q-hb+0.5,b=q+hb+0.5;
         const int it=(int)MathFloor(t),ib=(int)MathFloor(b);
         if(it==ib)
           {
            if(flach)
               CovDot(p,it,b-t);
            else
               CovDot(it,p,b-t);
            continue;
           }
         for(int z=it; z<=ib; z++)
           {
            const double c=(z==it ? 1.0-(t-it) : z==ib ? b-ib : 1.0);
            if(flach)
               CovDot(p,z,c);
            else
               CovDot(z,p,c);
           }
        }
     }
   void              CovDisc(const double cx,const double cy,const double r)
     {
      for(int y=(int)MathFloor(cy-r-0.5); y<=(int)MathCeil(cy+r+0.5); y++)
         for(int x=(int)MathFloor(cx-r-0.5); x<=(int)MathCeil(cx+r+0.5); x++)
            CovDot(x,y,r+0.5-MathSqrt((x-cx)*(x-cx)+(y-cy)*(y-cy)));
     }
   void              CovPaint(const uint p)
     {
      for(int x=g_cx1; x<=g_cx2; x++)
        {
         for(int y=g_c1[x]; y<=g_c2[x]; y++)
           {
            const int i=y*w+x;
            if(g_cov[i]>0)
              {
               px[i]=Over(px[i],Scl(p,g_cov[i]/255.0));
               g_cov[i]=0;
              }
           }
         g_c1[x]=INT_MAX;
         g_c2[x]=-1;
        }
      g_cx1=INT_MAX;
      g_cx2=-1;
     }
  };

//+------------------------------------------------------------------+
//| Bilder für Labels (einmal malen, beliebig oft verwenden)         |
//+------------------------------------------------------------------+
struct SImg
  {
   string            key,res;
   int               w,h;
  };
SImg   g_img[];
string g_pre="";                      // Anfang der Objektnamen dieser Instanz

int Pt(const ENUM_CB_SIZE s)          // Schriftgröße in Zehntel-Punkt
  {
   switch(s)
     {
      case SZ_TINY:   return(65);
      case SZ_NORMAL: return(95);
      case SZ_LARGE:  return(130);
      default:        break;
     }
   return(80);
  }

//--- Text als Deckungs-Maske; Sonderzeichen brauchen eine andere Schrift
void TextMask(const string txt,const int pt,uchar &m[],int &w,int &h)
  {
   bool sym=false;
   for(int j=StringLen(txt)-1; j>=0; j--)
      if(StringGetCharacter(txt,j)>0x2000)
         sym=true;
   TextSetFont(sym ? "Segoe UI Symbol" : "Trebuchet MS",-pt,0,0);
   string ln[];
   const int z=StringSplit(txt,'\n',ln);
   int lw[],lh=0;
   ArrayResize(lw,z);
   w=1;
   for(int j=0; j<z; j++)
     {
      uint a=0,b=0;
      TextGetSize(ln[j]=="" ? " " : ln[j],a,b);
      lw[j]=(int)a;
      w=MathMax(w,(int)a+2);
      lh=MathMax(lh,(int)b);
     }
   h=MathMax(1,lh*z);
   uint t[];
   ArrayResize(t,w*h);
   ArrayFill(t,0,w*h,0xFF000000);
   for(int j=0; j<z; j++)
      if(ln[j]!="")
         TextOut(ln[j],(w-lw[j])/2,j*lh,TA_LEFT|TA_TOP,t,w,h,0xFFFFFFFF,COLOR_FORMAT_XRGB_NOALPHA);
   ArrayResize(m,w*h);
   for(int j=w*h-1; j>=0; j--)
      m[j]=(uchar)((t[j]>>8)&0xFF);
  }

// art: 0 = Kasten unter der Kerze (Spitze oben), 1 = Kasten über der Kerze (Spitze unten), 2 = Kasten mittig ohne Spitze,
//      3 = nur Text unter der Kerze, 4 = nur Text über der Kerze
int Img(const string txt,const color bg,const color fg,const int art,const int pt,const int lift)
  {
   const string key=txt+"|"+IntegerToString((int)bg)+"|"+IntegerToString((int)fg)+"|"+IntegerToString(art)+"|"+IntegerToString(pt)+"|"+IntegerToString(lift);
   for(int j=ArraySize(g_img)-1; j>=0; j--)
      if(g_img[j].key==key)
         return(j);
   uchar m[];
   int   tw,th;
   TextMask(txt,pt,m,tw,th);
   const bool ka=(art<=2);
   const int  rx=(ka ? (int)MathRound(5*g_dpi) : 1),ry=(ka ? (int)MathRound(2*g_dpi) : 0);
   int bw=tw+2*rx;
   const int bh=th+2*ry;
   if((bw&1)==0)
      bw++;                           // ungerade Breite, damit das Label genau über dem Docht steht
   const int sp=(art<=1 ? (int)MathRound(5*g_dpi) : 0);    // Höhe der Spitze
   const int lu=(art==2 ? 0 : (int)MathRound(3*g_dpi));    // Luft zur Kerze
   const int W=bw,H=bh+sp+lu+lift;
   const bool oben=(art==0 || art==3);                      // Kerze liegt oberhalb des Bildes
   const int by=(oben ? lift+lu+sp : 0);                    // Oberkante des Kastens
   uint p[];
   ArrayResize(p,W*H);
   ArrayFill(p,0,W*H,0);
   if(ka)
     {
      const uint   cb=Pm(bg,0);
      const double r=3.0*g_dpi,cx=(W-1)/2.0,cy=by+(bh-1)/2.0;
      for(int y=0; y<H; y++)
         for(int x=0; x<W; x++)
           {
            const double qx=MathAbs(x-cx)-(bw/2.0-r),qy=MathAbs(y-cy)-(bh/2.0-r);
            const double ax=MathMax(qx,0.0),ay=MathMax(qy,0.0);
            double c=0.5-(MathSqrt(ax*ax+ay*ay)+MathMin(MathMax(qx,qy),0.0)-r);
            if(sp>0)
              {
               const double u=(oben ? y+0.5-(by-sp) : (bh+sp)-(y+0.5));      // Abstand von der Spitze
               if(u>0.0 && u<=sp+1.0)
                  c=MathMax(c,u-MathAbs(x-cx)+0.3);
              }
            if(c>0.0)
               p[y*W+x]=Scl(cb,MathMin(1.0,c));
           }
     }
   const uint cf=Pm(fg,0);
   const int  ox=(bw-tw)/2,oy=by+ry;
   for(int y=0; y<th; y++)
      for(int x=0; x<tw; x++)
        {
         const uchar v=m[y*tw+x];
         if(v>0)
           {
            const int i=(y+oy)*W+x+ox;
            p[i]=Over(p[i],Scl(cf,v/255.0));
           }
        }
   const int n=ArraySize(g_img);
   ArrayResize(g_img,n+1,64);
   g_img[n].key=key;
   g_img[n].res="::"+g_pre+"I"+IntegerToString(n);
   g_img[n].w=W;
   g_img[n].h=H;
   ResourceCreate(g_img[n].res,p,W,H,0,0,W,COLOR_FORMAT_ARGB_RAW);
   return(n);
  }

int g_neuObj=0;                       // neu angelegte Objekte, danach müssen die Tabellen wieder nach oben

bool PutBmp(const string name,const int win,const datetime t,const double y,const int img,const ENUM_ANCHOR_POINT anker,const string tip)
  {
   if(ObjectFind(0,name)<0)
     {
      if(!ObjectCreate(0,name,OBJ_BITMAP,win,t,y))
         return(false);
      g_neuObj++;
      ObjectSetInteger(0,name,OBJPROP_BACK,false);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   else
      ObjectMove(0,name,0,t,y);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anker);
   ObjectSetString(0,name,OBJPROP_BMPFILE,g_img[img].res);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
   return(true);
  }

bool PutLine(const string name,const int win,const datetime t1,const double y1,const datetime t2,const double y2,const color c,const int dick,const ENUM_LINE_STYLE st,const bool back)
  {
   if(ObjectFind(0,name)<0)
     {
      if(!ObjectCreate(0,name,OBJ_TREND,win,t1,y1,t2,y2))
         return(false);
      g_neuObj++;
      ObjectSetInteger(0,name,OBJPROP_RAY_LEFT,false);
      ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_BACK,back);
      ObjectSetInteger(0,name,OBJPROP_COLOR,c);
      ObjectSetInteger(0,name,OBJPROP_WIDTH,dick);
      ObjectSetInteger(0,name,OBJPROP_STYLE,st);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");
     }
   else
     {
      ObjectMove(0,name,0,t1,y1);
      ObjectMove(0,name,1,t2,y2);
     }
   return(true);
  }

bool PutRect(const string name,const datetime t1,const double y1,const datetime t2,const double y2,const color c)
  {
   if(ObjectFind(0,name)<0)
     {
      if(!ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,y1,t2,y2))
         return(false);
      ObjectSetInteger(0,name,OBJPROP_FILL,true);
      ObjectSetInteger(0,name,OBJPROP_BACK,true);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_COLOR,c);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");
     }
   else
     {
      ObjectMove(0,name,0,t1,y1);
      ObjectMove(0,name,1,t2,y2);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Ansicht des Charts (welche Kerze liegt auf welchem Pixel)        |
//+------------------------------------------------------------------+
struct SView
  {
   int               w,h,first,vis,scale,total;
   int               iL;              // linke sichtbare Kerze
   double            x0,bw;           // Pixel der linken Kerze, Pixel je Kerze
   double            pmin,pmax;
  };

datetime BarTime(const int k)         // auch für Kerzen rechts vom letzten Kurs
  {
   if(k<0)
      return(gT[0]-(datetime)((long)-k*g_sec));
   return(k<g_n ? gT[k] : gT[g_n-1]+(datetime)((long)(k-g_n+1)*g_sec));
  }

bool GetView(const int win,SView &v)
  {
   v.w=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   v.h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,win);
   v.first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR,0);
   v.vis=(int)ChartGetInteger(0,CHART_WIDTH_IN_BARS,0);
   v.scale=(int)ChartGetInteger(0,CHART_SCALE,0);
   v.pmax=ChartGetDouble(0,CHART_PRICE_MAX,win);
   v.pmin=ChartGetDouble(0,CHART_PRICE_MIN,win);
   v.total=g_n+g_off;
   if(v.w<10 || v.h<10 || v.vis<1 || !(v.pmax>v.pmin))
      return(false);
   v.iL=v.total-1-v.first;
   v.bw=(double)(1<<v.scale);
   v.x0=0.0;
//--- genaue Lage vom Terminal holen
   int x1=0,x2=0,y=0;
   const double pm=(ChartGetDouble(0,CHART_PRICE_MAX,0)+ChartGetDouble(0,CHART_PRICE_MIN,0))/2.0;
   const int k=v.iL-g_off;
   if(k>=0 && k<g_n && ChartTimePriceToXY(0,0,gT[k],pm,x1,y))
     {
      v.x0=x1;
      const int m=MathMin(v.first,v.vis-1);
      if(m>4 && ChartTimePriceToXY(0,0,gT[k+m],pm,x2,y) && x2>x1)
         v.bw=(double)(x2-x1)/m;
     }
   return(true);
  }

bool SameView(const SView &a,const SView &b)
  {
   return(a.w==b.w && a.h==b.h && a.first==b.first && a.vis==b.vis && a.scale==b.scale && a.total==b.total && a.pmin==b.pmin && a.pmax==b.pmax && a.x0==b.x0);
  }

//+------------------------------------------------------------------+
//| Welle zeichnen (Darstellung wie TradingView)                     |
//+------------------------------------------------------------------+
CLayer  g_lOsc,g_lBox,g_lDash,g_lTab;
int     g_win=-1;                     // Fenster des Indikators
bool    g_oscDirty=true,g_boxDirty=true,g_tabDirty=true,g_objDirty=true;
SView   g_vOsc,g_vBox;
ulong   g_tOsc=0,g_tBox=0;
ulong   g_tBlick=0;                   // vorher den Chart nicht erneut abfragen
double  g_yMax=0.0,g_yMin=0.0;
int     g_balken=-1;                  // Zoomstufe, für die die Balkenbreite gesetzt ist
uint    g_cf[];                       // Farbe je sichtbarer Kerze

double Xi(const SView &v,const int i) { return(v.x0+(i-v.iL)*v.bw); }
double Yv(const SView &v,const double p) { return((v.pmax-p)/(v.pmax-v.pmin)*(v.h-1)); }

//--- Fläche zwischen Wert und Nulllinie; Farbe je Kerze aus g_cf
void Area(CLayer &l,const SView &v,const double &a[],const int iA,const int iB,const double f)
  {
   const double y0=Yv(v,0.0);
   for(int i=iA; i<=iB; i++)
     {
      if(a[i]==EMPTY_VALUE || a[i-1]==EMPTY_VALUE)
         continue;
      const double xa=Xi(v,i-1),xb=Xi(v,i),ya=Yv(v,a[i-1]*f),yb=Yv(v,a[i]*f);
      const int    x1=(int)MathCeil(xa),x2=(int)MathCeil(xb)-(i<iB ? 1 : 0);
      const uint   c=g_cf[i-iA];
      const double s=(yb-ya)/(xb-xa);
      for(int x=MathMax(0,x1); x<=x2 && x<l.w; x++)
        {
         const double y=ya+s*(x-xa);
         if(y<y0)
            l.VSpan(x,y,y0,c);
         else
            l.VSpan(x,y0,y,c);
        }
     }
  }

void Fuelle(const int n,const uint c)
  {
   if(ArraySize(g_cf)<n)
      ArrayResize(g_cf,n);
   ArrayFill(g_cf,0,n,c);
  }

void Kurve(CLayer &l,const SView &v,const double &a[],const int iA,const int iB,const double breite,const uint c,const double f=1.0)
  {
   const double hw=breite*g_dpi/2.0;
   for(int i=iA; i<=iB; i++)
     {
      if(a[i]==EMPTY_VALUE || a[i-1]==EMPTY_VALUE)
         continue;
      const double xb=Xi(v,i),yb=Yv(v,a[i]*f);
      l.CovSeg(Xi(v,i-1),Yv(v,a[i-1]*f),xb,yb,hw);
      if(hw>=0.8)
         l.CovDisc(xb,yb,hw-0.25);
     }
   l.CovPaint(c);
  }

void DrawOsc(const SView &v)
  {
   const int iA=MathMax(g_off+1,v.iL-1),iB=MathMin(v.total-1,v.iL+v.vis+1);
   const color bgc=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   const bool  hell=(!InpDark && ((((uint)bgc&0xFF)*3+(((uint)bgc>>8)&0xFF)*6+(((uint)bgc>>16)&0xFF))/10>150));
   const color ws=(hell ? clrBlack : clrWhite);            // auf hellem Chart wären weiße Linien unsichtbar
   g_lOsc.Alloc(v.w,v.h,InpDark ? 0xFF000000 : g_mcb ? Pm(clrBlack,80) : 0);
   const double y0=Yv(v,0.0);
   g_lOsc.HLine(y0,1,Pm(ws,50),false);
   if(iB>=iA)
     {
      const int n=iB-iA+1;
      const color mUp=(g_mcb ? COL_GREEN : InpColMfUp),mDn=(g_mcb ? C'255,16,0' : InpColMfDn);
      //--- MFI-Balken unten
      if(InpMfiShow)
        {
         const uint u=Pm(mUp,g_mcb ? 30 : 75),d=Pm(mDn,g_mcb ? 30 : 75);
         const double yt=Yv(v,g_mcb ? -93.0 : -95.0),yb=Yv(v,-99.0);
         for(int i=iA; i<=iB; i++)
            if(bMfi[i]!=EMPTY_VALUE)
              {
               const int x2=(int)MathCeil(Xi(v,i))-(i<iB ? 1 : 0);
               for(int x=(int)MathCeil(Xi(v,i-1)); x<=x2; x++)
                  g_lOsc.VSpan(x,yt,yb,bMfi[i]>0.0 ? u : d);
              }
        }
      //--- Wellen
      if(InpWtShow)
        {
         Fuelle(n,g_mcb ? Pm(C'144,202,249',0) : Pm(InpColWt1,30));
         if(InpMacdShow)
            for(int i=iA; i<=iB; i++)
              {
               const uchar m=aMac[i-g_off];
               if(m>0)
                  g_cf[i-iA]=Pm((m&8)==0 ? ((m-1)&1)!=0 ? C'126,229,126' : C'76,175,88' : ((m-1)&2)!=0 ? C'255,53,53' : C'175,76,76',g_mcb ? 0 : 30);
              }
         Area(g_lOsc,v,bWt1,iA,iB,1.0);
         Fuelle(n,g_mcb ? Pm(C'13,71,161',20) : Pm(InpColWt2,25));
         if(InpMacdShow)
            for(int i=iA; i<=iB; i++)
              {
               const uchar m=aMac[i-g_off];
               if(m>0)
                  g_cf[i-iA]=Pm((m&8)==0 ? ((m-1)&2)!=0 ? C'19,34,19' : C'48,86,48' : ((m-1)&2)!=0 ? C'119,0,0' : C'49,1,1',g_mcb ? 20 : 25);
              }
         Area(g_lOsc,v,bWt2,iA,iB,1.0);
        }
      //--- Fast WT
      if(InpVwapShow)
        {
         if(g_mcb)
            Kurve(g_lOsc,v,bVwap,iA,iB,2.0,Pm(COL_YELLOW,0));
         else
           {
            Fuelle(n,Pm(InpColVwap==clrWhite ? ws : InpColVwap,45));
            Area(g_lOsc,v,bVwap,iA,iB,1.0);
           }
        }
      //--- Money Flow
      if(InpMfiShow)
        {
         const uint u=Pm(mUp,g_mcb ? 35 : 50),d=Pm(mDn,g_mcb ? 35 : 50);
         Fuelle(n,u);
         for(int i=iA; i<=iB; i++)
            if(bMfi[i]!=EMPTY_VALUE && bMfi[i]<=0.0)
               g_cf[i-iA]=d;
         Area(g_lOsc,v,bMfi,iA,iB,g_mcb ? 2.4 : 1.0);
        }
      //--- Divergenz-Linien der Welle
      Kurve(g_lOsc,v,dLb,iA,iB,2.0,Pm(InpColDivBear,0));
      Kurve(g_lOsc,v,dLu,iA,iB,2.0,Pm(InpColDivBull,0));
      Kurve(g_lOsc,v,dLb2,iA,iB,2.0,Pm(InpColDivBear,0));
      Kurve(g_lOsc,v,dLu2,iA,iB,2.0,Pm(InpColDivBull,0));
      //--- RSI in drei Farben
      if(InpRsiShow)
        {
         const uint c0=Pm(g_mcb ? COL_GREEN : InpColRsiOs,25),c1=Pm(g_mcb ? COL_RED : InpColRsiOb,25),c2=Pm(g_mcb ? COL_PURPLE : InpColRsiNa,25);
         const double hw=g_dpi;
         for(int i=iA; i<=iB; i++)
           {
            if(dRsi[i]!=EMPTY_VALUE && dRsi[i-1]!=EMPTY_VALUE)
              {
               g_lOsc.CovSeg(Xi(v,i-1),Yv(v,dRsi[i-1]),Xi(v,i),Yv(v,dRsi[i]),hw);
               g_lOsc.CovDisc(Xi(v,i),Yv(v,dRsi[i]),hw-0.25);
              }
            if(i==iB || dRsiC[i+1]!=dRsiC[i])
               g_lOsc.CovPaint(dRsiC[i]==0.0 ? c0 : dRsiC[i]==1.0 ? c1 : c2);
           }
        }
      Kurve(g_lOsc,v,dRb,iA,iB,1.0,Pm(C'230,0,0',0));
      Kurve(g_lOsc,v,dRu,iA,iB,1.0,Pm(C'56,255,66',0));
      //--- Stochastic RSI
      if(InpStShow && !g_mcb)
        {
         const uint u=Pm(C'33,186,243',95),d=Pm(C'103,58,183',90);
         for(int i=iA; i<=iB; i++)
           {
            if(bStK[i]==EMPTY_VALUE || bStD[i]==EMPTY_VALUE || bStK[i-1]==EMPTY_VALUE || bStD[i-1]==EMPTY_VALUE)
               continue;
            const double xa=Xi(v,i-1),xb=Xi(v,i);
            const double k1=Yv(v,bStK[i-1]),k2=Yv(v,bStK[i]),d1=Yv(v,bStD[i-1]),d2=Yv(v,bStD[i]);
            const int    x2=(int)MathCeil(xb)-(i<iB ? 1 : 0);
            for(int x=(int)MathCeil(xa); x<=x2; x++)
              {
               const double f=(x-xa)/(xb-xa),a=k1+(k2-k1)*f,b=d1+(d2-d1)*f;
               g_lOsc.VSpan(x,MathMin(a,b),MathMax(a,b),bStK[i]>=bStD[i] ? u : d);
              }
           }
         Kurve(g_lOsc,v,bStK,iA,iB,2.0,Pm(InpColStK,70));
         Kurve(g_lOsc,v,bStD,iA,iB,1.0,Pm(InpColStD,90));
        }
      Kurve(g_lOsc,v,dSb,iA,iB,1.0,Pm(C'230,0,0',0));
      Kurve(g_lOsc,v,dSu,iA,iB,1.0,Pm(C'56,255,66',0));
      //--- Schaff Trend Cycle
      if(InpTcShow)
        {
         Kurve(g_lOsc,v,dTc,iA,iB,2.0,Pm(C'103,58,183',25));
         Kurve(g_lOsc,v,dTc,iA,iB,1.0,Pm(ws,50));
        }
     }
//--- Overbought/Oversold-Linien
   if(g_mcb)
     {
      const uint c=Pm(ws,35);
      const int  d3=(int)MathRound(3*g_dpi);
      g_lOsc.HLine(Yv(v,InpOb1),1,c,true);
      g_lOsc.HLine(Yv(v,InpOb2),d3,c,false);
      g_lOsc.HLine(Yv(v,InpOb3),1,c,true);
      g_lOsc.HLine(Yv(v,InpOs1),1,c,true);
      g_lOsc.HLine(Yv(v,InpOs2),d3,c,false);
     }
   else
     {
      g_lOsc.HLine(Yv(v,InpOb2),1,Pm(ws,85),false);
      g_lOsc.HLine(Yv(v,InpOb3),1,Pm(ws,95),true);
      g_lOsc.HLine(Yv(v,InpOs2),1,Pm(ws,85),false);
     }
   if(iB>=iA)
     {
      if(InpSoVwapShow)
         Kurve(g_lOsc,v,dSv,iA,iB,2.0,Pm(COL_YELLOW,55));
      //--- Sommi-Zeichen
      if(InpSoFlagShow || InpSoDiaShow)
        {
         uchar mf[],md[];
         int   fw,fh,dw,dh;
         TextMask(ShortToString(0x2691),90,mf,fw,fh);
         TextMask(ShortToString(0x25C6),90,md,dw,dh);
         for(int i=iA; i<=iB; i++)
           {
            if(dFb[i]!=EMPTY_VALUE)
               Zeichen(g_lOsc,mf,fw,fh,Xi(v,i),Yv(v,dFb[i]),Pm(COL_PINK,0));
            if(dFu[i]!=EMPTY_VALUE)
               Zeichen(g_lOsc,mf,fw,fh,Xi(v,i),Yv(v,dFu[i]),Pm(COL_BLUEL,0));
            if(dDb[i]!=EMPTY_VALUE)
               Zeichen(g_lOsc,md,dw,dh,Xi(v,i),Yv(v,dDb[i]),Pm(COL_PINK,0));
            if(dDu[i]!=EMPTY_VALUE)
               Zeichen(g_lOsc,md,dw,dh,Xi(v,i),Yv(v,dDu[i]),Pm(COL_BLUEL,0));
           }
        }
      //--- Punkte
      const uint xu=Pm(InpColDotUp,15),xd=Pm(InpColDotDn,15);
      const uint cb=Pm(COL_GREEN,50),cs=Pm(COL_RED,50),vb=Pm(COL_GREEN,15),vs=Pm(COL_RED,15),go=Pm(COL_ORANGE,15);
      for(int i=iA; i<=iB; i++)
        {
         const double x=Xi(v,i);
         if(dX[i]!=EMPTY_VALUE)
            g_lOsc.Disc(x,Yv(v,dX[i]),3.0*g_dpi,dXc[i]>0.0 ? xd : xu);
         if(dCb[i]!=EMPTY_VALUE)
            g_lOsc.Disc(x,Yv(v,dCb[i]),2.0*g_dpi,cb);
         if(dCs[i]!=EMPTY_VALUE)
            g_lOsc.Disc(x,Yv(v,dCs[i]),2.0*g_dpi,cs);
         if(dVb[i]!=EMPTY_VALUE)
            g_lOsc.Disc(x,Yv(v,dVb[i]),3.6*g_dpi,vb);
         if(dVs[i]!=EMPTY_VALUE)
            g_lOsc.Disc(x,Yv(v,dVs[i]),3.6*g_dpi,vs);
         if(dGo[i]!=EMPTY_VALUE)
            g_lOsc.Disc(x,Yv(v,dGo[i]),5.0*g_dpi,go);
        }
     }
   g_lOsc.Show(g_win,true);
  }

void Zeichen(CLayer &l,const uchar &m[],const int mw,const int mh,const double x,const double y,const uint c)
  {
   const int ox=(int)MathRound(x-mw/2.0),oy=(int)MathRound(y-mh/2.0);
   for(int b=0; b<mh; b++)
      for(int a=0; a<mw; a++)
         if(m[b*mw+a]>0)
            l.Dot(ox+a,oy+b,Scl(c,m[b*mw+a]/255.0));
  }

//+------------------------------------------------------------------+
//| SMC Lite zeichnen (in dieselbe Fläche wie die Positions-Boxen)   |
//+------------------------------------------------------------------+
double Helligkeit(const color c) { return(0.299*((uint)c&0xFF)+0.587*(((uint)c>>8)&0xFF)+0.114*(((uint)c>>16)&0xFF)); }

//--- Farben, die auf dem Hintergrund kaum zu sehen wären, durch Weiß oder Schwarz ersetzen
color Lesbar(const color c,const color bg)
  {
   if(!InpAutoContrast || MathAbs(Helligkeit(c)-Helligkeit(bg))>=50.0)
      return(c);
   return(Helligkeit(bg)<128.0 ? clrWhite : clrBlack);
  }

struct SWort
  {
   string            t;
   uchar             m[];
   int               w,h;
  };
SWort g_wort[];                       // jedes Wort wird nur einmal gemalt

int Wort(const string t)
  {
   const int n=ArraySize(g_wort);
   for(int j=0; j<n; j++)
      if(g_wort[j].t==t)
         return(j);
   ArrayResize(g_wort,n+1);
   g_wort[n].t=t;
   TextMask(t,10*MathMax(5,InpFontSize),g_wort[n].m,g_wort[n].w,g_wort[n].h);
   return(n);
  }

void Schreibe(const int n,const double x,const double y,const uint c)
  {
   Zeichen(g_lBox,g_wort[n].m,g_wort[n].w,g_wort[n].h,x,y,c);
  }

void DrawZonen(const SZone &z[],const bool sup,const SView &v,const color bg)
  {
   const uint cf=Pm(Lesbar(sup ? InpSupplyColor : InpDemandColor,bg),sup ? InpSupplyTransp : InpDemandTransp);
   const uint cr=Pm(Lesbar(sup ? InpSupplyOutline : InpDemandOutline,bg),sup ? InpSupplyOutTr : InpDemandOutTr);
   const uint ct=Pm(Lesbar(InpPoiColor,bg),0),cp=Pm(Lesbar(InpPoiColor,bg),InpPoiTransp);
   const int  wz=Wort(sup ? "SUPPLY" : "DEMAND"),wp=Wort("POI");
   for(int j=g_zonen-1; j>=0; j--)
     {
      if(!z[j].an)
         continue;
      const double x=Xi(v,z[j].links+g_off),yo=Yv(v,z[j].top),yu=Yv(v,z[j].bottom),yp=Yv(v,z[j].poi);
      if(x>=v.w || yu<0.0 || yo>=v.h)
         continue;
      const int x1=(int)MathRound(x),y1=(int)MathRound(yo),y2=(int)MathRound(yu),ym=(int)MathRound(yp);
      g_lBox.Rect(x1,y1,v.w,y2,cf);
      g_lBox.Frame(x1,y1,v.w,y2,cr);
      g_lBox.Rect(x1,ym,v.w,ym,cp);
      //--- POI am linken Rand, SUPPLY/DEMAND in der Mitte des sichtbaren Teils
      const double li=MathMax(0.0,x)+2.0*g_dpi,pw=g_wort[wp].w,zw=g_wort[wz].w;
      Schreibe(wp,li+pw/2.0,yp,ct);
      Schreibe(wz,MathMax((li+v.w)/2.0,li+pw+8.0*g_dpi+zw/2.0),yp,ct);
     }
  }

void DrawSmc(const SSmc &s,const SView &v,const color bg)
  {
   if(InpSmcShow)
     {
      DrawZonen(s.sup,true,v,bg);
      DrawZonen(s.dem,false,v,bg);
      const uint cs=Pm(Lesbar(InpSupplyOutline,bg),InpSupplyOutTr),cd=Pm(Lesbar(InpDemandOutline,bg),InpDemandOutTr),ct=Pm(Lesbar(InpBosColor,bg),0);
      const int  wb=Wort("BOS");
      for(int j=ArraySize(s.bos)-1; j>=0; j--)
        {
         const double xa=Xi(v,s.bos[j].a+g_off),xe=Xi(v,s.bos[j].e+g_off),y=Yv(v,s.bos[j].y);
         if(xe<0.0)
            break;                    // alle weiteren liegen noch weiter links
         if(xa>=v.w || y<0.0 || y>=v.h)
            continue;
         const int yi=(int)MathRound(y);
         g_lBox.Rect((int)MathRound(xa),yi,(int)MathRound(xe),yi,s.bos[j].typ==1 ? cs : cd);
         Schreibe(wb,Xi(v,(s.bos[j].a+s.bos[j].e)/2+g_off),y,ct);
        }
     }
   if(InpShowZigZag)
     {
      for(int j=ArraySize(s.zig)-1; j>=0; j--)
        {
         if(s.zig[j].kH<0 || s.zig[j].kL<0)
            continue;                 // die allererste Linie hat noch keinen Gegenpunkt
         const double xh=Xi(v,s.zig[j].kH+g_off),xl=Xi(v,s.zig[j].kL+g_off);
         if(MathMax(xh,xl)<0.0)
            break;
         if(MathMin(xh,xl)<v.w)
            g_lBox.CovSeg(xh,Yv(v,s.zig[j].yH),xl,Yv(v,s.zig[j].yL),g_dpi);
        }
      g_lBox.CovPaint(Pm(Lesbar(InpZigZagColor,bg),0));
     }
   if(InpShowSwings)
     {
      const uint c=Pm(Lesbar(InpSwingColor,bg),0);
      for(int j=ArraySize(s.sw)-1; j>=0; j--)
        {
         const double x=Xi(v,s.sw[j].k+g_off);
         if(x<-20.0*g_dpi)
            break;
         if(x>v.w+20.0*g_dpi)
            continue;
         const bool o=(s.sw[j].typ==1);
         Schreibe(Wort(o ? (s.sw[j].hoeher ? "HH" : "LH") : (s.sw[j].hoeher ? "HL" : "LL")),x,Yv(v,s.sw[j].y)+(o ? -9.0 : 9.0)*g_dpi,c);
        }
     }
  }

//--- Höhe des Indikator-Fensters: fest, nur bei extremen Ausschlägen größer
void FitScale(const SView &v)
  {
   double hi=(InpLblPrice ? 116.0 : 150.0),lo=-hi;
   const int iA=MathMax(g_off,v.iL),iB=MathMin(v.total-1,v.iL+v.vis);
   for(int i=iA; i<=iB; i++)
      if(bWt1[i]!=EMPTY_VALUE)
        {
         hi=MathMax(hi,bWt1[i]+6.0);
         lo=MathMin(lo,bWt1[i]-6.0);
        }
   if(MathAbs(hi-g_yMax)>0.5 || MathAbs(lo-g_yMin)>0.5)
     {
      g_yMax=hi;
      g_yMin=lo;
      IndicatorSetDouble(INDICATOR_MAXIMUM,hi);
      IndicatorSetDouble(INDICATOR_MINIMUM,lo);
     }
  }

//+------------------------------------------------------------------+
//| Labels, Boxen und Tabellen in den Chart bringen                  |
//+------------------------------------------------------------------+
//--- legt fehlende Labels und Linien an, die neuesten zuerst. true = es fehlen noch welche, die kommen beim nächsten Mal dran
bool SyncLabels(void)
  {
   const int win=(InpLblPrice ? 0 : g_win);
   const int pt=Pt(InpLblSize);
   const int a=MathMax(0,g_labN-MAXLABELS);
   for(int j=0; j<a; j++)
      if(g_lab[j].da)
        {
         ObjectDelete(0,g_pre+"L"+IntegerToString(g_lab[j].id));
         g_lab[j].da=false;
        }
//--- liegt an dieser Kerze schon etwas, rückt das neue Label dahinter
   for(int j=a; j<g_labN; j++)
     {
      if(g_lab[j].im>=0)
         continue;
      int lift=0;
      for(int z=j-1; z>=0 && z>j-24; z--)
         if(g_lab[z].t==g_lab[j].t && g_lab[z].buy==g_lab[j].buy)
           {
            lift=g_lab[z].lift+g_lab[z].hoehe;
            break;
           }
      const bool u=g_lab[j].buy;
      const int  im=Img(g_lab[j].txt,g_lab[j].bg,g_lab[j].fg,g_lab[j].kasten ? (u ? 0 : 1) : (u ? 3 : 4),g_lab[j].kasten ? pt : MathMax(pt,Pt(SZ_NORMAL)),lift);
      g_lab[j].im=im;
      g_lab[j].lift=lift;
      g_lab[j].hoehe=g_img[im].h-lift;
     }
   int ab=g_labN,frei=PORTION;
   while(ab>a && frei>0)
     {
      ab--;
      if(!g_lab[ab].da)
         frei--;
     }
   for(int j=ab; j<g_labN; j++)
     {
      if(g_lab[j].da)
         continue;
      string tip=g_lab[j].txt;
      StringReplace(tip,"\n"," + ");
      if(g_lab[j].grund!="")
         tip+=" | SMC: "+g_lab[j].grund;
      g_lab[j].da=PutBmp(g_pre+"L"+IntegerToString(g_lab[j].id),win,g_lab[j].t,g_lab[j].y,g_lab[j].im,g_lab[j].buy ? ANCHOR_UPPER : ANCHOR_LOWER,tip);
     }
   bool fehlt=false;
   for(int j=a; j<ab && !fehlt; j++)
      fehlt=!g_lab[j].da;
//--- Verbindungslinien der Divergenzen
   const int b=MathMax(0,g_conN-MAXLABELS);
   for(int j=0; j<b; j++)
      if(g_con[j].da)
        {
         ObjectDelete(0,g_pre+"C"+IntegerToString(g_con[j].id));
         g_con[j].da=false;
        }
   ab=g_conN;
   frei=PORTION;
   while(ab>b && frei>0)
     {
      ab--;
      if(!g_con[ab].da)
         frei--;
     }
   for(int j=ab; j<g_conN; j++)
      if(!g_con[j].da)
         g_con[j].da=PutLine(g_pre+"C"+IntegerToString(g_con[j].id),win,g_con[j].t1,g_con[j].y1,g_con[j].t2,g_con[j].y2,g_con[j].c,(int)MathRound(2*g_dpi),STYLE_SOLID,false);
   for(int j=b; j<ab && !fehlt; j++)
      fehlt=!g_con[j].da;
   return(fehlt);
  }

int g_posAb=0;                        // ältere Boxen sind schon entfernt

int g_posGen=0;                       // zählt beim Neuaufbau hoch, damit kein Name doppelt vorkommt

string PosName(const int n) { return(g_pre+"P"+IntegerToString(g_posGen)+"_"+IntegerToString(n)); }

void KillPos(const int n)
  {
   if(g_pos[n].shown==0)
      return;
   const string p=PosName(n);
   if((g_pos[n].shown&6)!=0)
      ObjectDelete(0,p+"r");
   if((g_pos[n].shown&1)!=0)
     {
      ObjectDelete(0,p+"t");
      ObjectDelete(0,p+"s");
      ObjectDelete(0,p+"w");
     }
   g_pos[n].shown=0;
  }

//--- Zustand einer Box inklusive laufender Kerze
void BoxState(const int n,int &res,int &right,bool &an)
  {
   res=g_pos[n].res;
   right=g_pos[n].right;
   if(res==0)
     {
      right=MathMax(g_n-1,g_pos[n].left+1);
      res=BoxHit(g_pos[n],g_n-1);
     }
   an=!((InpPosBars>0 && right-g_pos[n].left>InpPosBars) || (res==-1 && !InpPosLoss));
  }

// shown: Bit 0 = Kästen als Objekte, Bit 1 = Haken, Bit 2 = Kreuz. true = es fehlen noch welche
bool SyncBoxes(void)
  {
   if(!InpPosShow)
      return(false);
   const int a=MathMax(0,g_posN-g_posMax);
   for(int n=MathMin(g_posAb,g_posN); n<a; n++)
      KillPos(n);
   g_posAb=a;
   const color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   int ab=g_posN,frei=PORTION/2;
   while(ab>a && frei>0)
     {
      ab--;
      if(!g_pos[ab].fertig && g_pos[ab].shown==0)
         frei--;
     }
   for(int n=ab; n<g_posN; n++)
     {
      if(g_pos[n].fertig)
         continue;
      int  res,right;
      bool an;
      BoxState(n,res,right,an);
      if(!an)
        {
         KillPos(n);
         g_pos[n].fertig=(g_pos[n].res!=0);
         continue;
        }
      const string p=PosName(n);
      const double e=g_pos[n].entry,z=(res==1 ? g_pos[n].tp : res==-1 ? g_pos[n].sl : gC[g_n-1]);
      if(InpRender==REND_MT5)
        {
         const datetime t1=gT[g_pos[n].left],t2=BarTime(right);
         PutRect(p+"t",t1,e,t2,g_pos[n].tp,Mix(InpPosColTP,InpPosTransp,bg));
         PutRect(p+"s",t1,e,t2,g_pos[n].sl,Mix(InpPosColSL,InpPosTransp,bg));
         PutLine(p+"w",0,t1,e,t2,z,Mix((color)ChartGetInteger(0,CHART_COLOR_FOREGROUND),20,bg),1,STYLE_DOT,false);
         g_pos[n].shown|=1;
        }
      const int will=(res==1 ? 2 : res==-1 ? 4 : 0);
      if(will!=0)
        {
         const string t=(res==1 ? ShortToString(0x2714)+" "+Zahl(InpPosRR,4)+"R" : ShortToString(0x2718)+" -1R");
         const int im=Img(t,res==1 ? C'8,153,129' : C'178,40,51',clrWhite,2,Pt(InpPosTxt),0);
         PutBmp(p+"r",0,BarTime((g_pos[n].left+right)/2),(e+(res==1 ? g_pos[n].tp : g_pos[n].sl))/2.0,im,ANCHOR_CENTER,(g_pos[n].dir==1 ? "Long" : "Short")+(res==1 ? " Gewinn" : " Verlust"));
         g_pos[n].shown=(g_pos[n].shown&1)|will;
        }
      g_pos[n].fertig=(g_pos[n].res!=0);
     }
   for(int n=a; n<ab; n++)
      if(!g_pos[n].fertig)
         return(true);
   return(false);
  }

void DrawBoxes(const SView &v)
  {
   g_lBox.Alloc(v.w,v.h);
   const color fgc=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   const bool  hell=((((uint)fgc&0xFF)*3+(((uint)fgc>>8)&0xFF)*6+(((uint)fgc>>16)&0xFF))/10>150);
   if(g_smcZeig)
     {
      if(InpCalcMode==SMC_LIVE)
         DrawSmc(g_smcV,v,fgc);
      else
         DrawSmc(g_smc,v,fgc);
     }
   if(!InpPosShow || InpRender!=REND_TV)
     {
      g_lBox.Show(0,true);
      return;
     }
   const uint  ct=Pm(InpPosColTP,InpPosTransp),cs=Pm(InpPosColSL,InpPosTransp),rt=Pm(InpPosColTP,40),rs=Pm(InpPosColSL,40),cw=Pm(hell ? clrBlack : clrWhite,20);
   for(int n=MathMax(0,g_posN-g_posMax); n<g_posN; n++)
     {
      int  res,right;
      bool an;
      BoxState(n,res,right,an);
      const int l=g_pos[n].left+g_off,r=right+g_off;
      if(!an || r<v.iL-1 || l>v.iL+v.vis+1)
         continue;
      const int x1=(int)MathRound(Xi(v,l)),x2=(int)MathRound(Xi(v,r));
      const double ye=Yv(v,g_pos[n].entry),yt=Yv(v,g_pos[n].tp),ys=Yv(v,g_pos[n].sl);
      const int ie=(int)MathRound(ye),it=(int)MathRound(yt),is=(int)MathRound(ys);
      g_lBox.Rect(x1,MathMin(ie,it),x2,MathMax(ie,it),ct);
      g_lBox.Rect(x1,MathMin(ie,is),x2,MathMax(ie,is),cs);
      g_lBox.Frame(x1,MathMin(ie,it),x2,MathMax(ie,it),rt);
      g_lBox.Frame(x1,MathMin(ie,is),x2,MathMax(ie,is),rs);
      const double yz=(res==1 ? yt : res==-1 ? ys : Yv(v,gC[g_n-1]));
      g_lBox.CovSeg(x1,ye,x2,yz,0.5*g_dpi,5.0*g_dpi,4.0*g_dpi);
      g_lBox.CovPaint(cw);
     }
   g_lBox.Show(0,true);
  }

//--- Zahl mit höchstens d Nachkommastellen, ohne überflüssige Nullen (wie str.tostring)
string Zahl(const double x,const int d)
  {
   string s=DoubleToString(x,d);
   if(d>0)
     {
      int n=StringLen(s);
      while(n>1 && StringGetCharacter(s,n-1)=='0')
         n--;
      if(StringGetCharacter(s,n-1)=='.')
         n--;
      s=StringSubstr(s,0,n);
     }
   return(s=="-0" ? "0" : s);
  }

//--- Tabelle als ein Bild: Titelzeile über alle Spalten, Zellen mittig
string g_tx[];
color  g_tc[];
int    g_tb[];                        // Hintergrund je Zelle, -1 = normal
int    g_tCols=0,g_tRows=0;

void TabReset(const int cols)
  {
   g_tCols=cols;
   g_tRows=0;
  }
void TabRow(void)
  {
   g_tRows++;
   const int n=g_tRows*g_tCols;
   ArrayResize(g_tx,n,256);
   ArrayResize(g_tc,n,256);
   ArrayResize(g_tb,n,256);
   for(int j=n-g_tCols; j<n; j++)
     {
      g_tx[j]="";
      g_tc[j]=COL_TXT;
      g_tb[j]=-1;
     }
  }
void TabSet(const int c,const string t,const color f)
  {
   const int j=(g_tRows-1)*g_tCols+c;
   g_tx[j]=t;
   g_tc[j]=f;
  }

void TabShow(CLayer &l,const string titel,const ENUM_CB_SIZE size)
  {
   TextSetFont("Trebuchet MS",-Pt(size),0,0);
   const int rx=(int)MathRound(6*g_dpi),ry=(int)MathRound(2*g_dpi);
   int  cw[],W=1,rh=0;
   uint a=0,b=0;
   ArrayResize(cw,g_tCols);
   for(int c=0; c<g_tCols; c++)
     {
      cw[c]=0;
      for(int r=0; r<g_tRows; r++)
        {
         TextGetSize(g_tx[r*g_tCols+c]=="" ? " " : g_tx[r*g_tCols+c],a,b);
         cw[c]=MathMax(cw[c],(int)a+2*rx);
         rh=MathMax(rh,(int)b+2*ry);
        }
      W+=cw[c]+1;
     }
   TextGetSize(titel,a,b);
   const int fehlt=(int)a+2*rx+2-W;
   if(fehlt>0)
      for(int c=0; c<g_tCols; c++)
        {
         const int z=(fehlt+c)/g_tCols;
         cw[c]+=z;
         W+=z;
        }
   const int H=(rh+1)*(g_tRows+1)+1;
   const uint cb=Pm(COL_TABBG,0),cl=Over(cb,Pm(C'120,123,134',60)),cr=Over(cb,Pm(C'120,123,134',30));
   l.Alloc(W,H,cb);
   for(int r=0; r<=g_tRows; r++)
      l.Rect(0,(r+1)*(rh+1),W-1,(r+1)*(rh+1),cl);
   int x=0;
   for(int c=0; c<g_tCols; c++)
     {
      for(int r=0; r<g_tRows; r++)
        {
         const int j=r*g_tCols+c;
         if(g_tb[j]>=0)
            l.Rect(x+1,(r+1)*(rh+1)+1,x+cw[c],(r+2)*(rh+1)-1,Pm((color)g_tb[j],0));
        }
      x+=cw[c]+1;
      if(c<g_tCols-1)
         l.Rect(x,rh+1,x,H-1,cl);
     }
   l.Frame(0,0,W-1,H-1,cr);
   TextOut(titel,W/2,1+rh/2,TA_CENTER|TA_VCENTER,l.px,W,H,ColorToARGB(COL_TXT,255),COLOR_FORMAT_XRGB_NOALPHA);
   x=0;
   for(int c=0; c<g_tCols; c++)
     {
      for(int r=0; r<g_tRows; r++)
        {
         const int j=r*g_tCols+c;
         if(g_tx[j]!="")
            TextOut(g_tx[j],x+1+cw[c]/2,(r+1)*(rh+1)+1+rh/2,TA_CENTER|TA_VCENTER,l.px,W,H,ColorToARGB(g_tc[j],255),COLOR_FORMAT_XRGB_NOALPHA);
        }
      x+=cw[c]+1;
     }
   for(int j=W*H-1; j>=0; j--)
      l.px[j]|=0xFF000000;            // Tabelle ist undurchsichtig
   l.Show(InpLblPrice ? 0 : g_win,false);
  }

// nx = linker Rand in Pixeln, falls die Tabelle ausweichen muss (-1 = normaler Platz)
void TabPlace(const CLayer &l,const ENUM_CB_POS pos,const int win,const int nx)
  {
   if(ObjectFind(0,l.obj)<0)
      return;
   const int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0),ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,win);
   const int m=(int)MathRound(8*g_dpi),o=(int)MathRound(20*g_dpi);      // oben links steht der Symbolname
   int x=m,y=m;
   ENUM_BASE_CORNER  ecke=CORNER_LEFT_UPPER;
   ENUM_ANCHOR_POINT an=ANCHOR_LEFT_UPPER;
   switch(pos)
     {
      case POS_OL:
         y=o;
         break;
      case POS_OM:
         x=cw/2;
         an=ANCHOR_UPPER;
         break;
      case POS_OR:
         ecke=CORNER_RIGHT_UPPER;
         an=ANCHOR_RIGHT_UPPER;
         break;
      case POS_ML:
         y=ch/2;
         an=ANCHOR_LEFT;
         break;
      case POS_MR:
         ecke=CORNER_RIGHT_UPPER;
         y=ch/2;
         an=ANCHOR_RIGHT;
         break;
      case POS_UL:
         ecke=CORNER_LEFT_LOWER;
         an=ANCHOR_LEFT_LOWER;
         break;
      case POS_UM:
         ecke=CORNER_LEFT_LOWER;
         x=cw/2;
         an=ANCHOR_LOWER;
         break;
      case POS_UR:
         ecke=CORNER_RIGHT_LOWER;
         an=ANCHOR_RIGHT_LOWER;
         break;
     }
   if(nx>=0)
      x=(pos==POS_OR || pos==POS_MR || pos==POS_UR ? cw-nx-l.w : pos==POS_OM || pos==POS_UM ? nx+l.w/2 : nx);
   ObjectSetInteger(0,l.obj,OBJPROP_CORNER,ecke);
   ObjectSetInteger(0,l.obj,OBJPROP_ANCHOR,an);
   ObjectSetInteger(0,l.obj,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,l.obj,OBJPROP_YDISTANCE,y);
  }

//--- Lage einer Tabelle in Pixeln (linke obere Ecke)
void TabXY(const CLayer &l,const ENUM_CB_POS pos,const int cw,const int ch,int &x,int &y)
  {
   const int m=(int)MathRound(8*g_dpi),o=(int)MathRound(20*g_dpi);
   x=(pos==POS_OL || pos==POS_ML || pos==POS_UL ? m : pos==POS_OM || pos==POS_UM ? (cw-l.w)/2 : cw-m-l.w);
   y=(pos==POS_OL ? o : pos==POS_OM || pos==POS_OR ? m : pos==POS_ML || pos==POS_MR ? (ch-l.h)/2 : ch-m-l.h);
  }

//--- beide Tabellen platzieren; passen sie nicht übereinander, rückt die Backtest-Tabelle neben das Dashboard
void PlaceTabs(void)
  {
   const int win=(InpLblPrice ? 0 : g_win);
   if(InpDashShow)
      TabPlace(g_lDash,InpDashPos,win,-1);
   if(!InpTabShow)
      return;
   int nx=-1;
   if(InpDashShow)
     {
      const int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0),ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,win);
      const int m=(int)MathRound(8*g_dpi);
      int x1,y1,x2,y2;
      TabXY(g_lDash,InpDashPos,cw,ch,x1,y1);
      TabXY(g_lTab,InpTabPos,cw,ch,x2,y2);
      if(x1<x2+g_lTab.w && x2<x1+g_lDash.w && y1<y2+g_lTab.h && y2<y1+g_lDash.h)
        {
         const int li=x1-m-g_lTab.w,re=x1+g_lDash.w+m;
         const bool l=(li>=0),r=(re+g_lTab.w<=cw);
         if(l || r)
            nx=(l && (!r || MathAbs(li-x2)<=MathAbs(re-x2)) ? li : re);
        }
     }
   TabPlace(g_lTab,InpTabPos,win,nx);
  }

string Join(const string a,const string b) { return(a=="" ? b : a+", "+b); }

void DrawTables(void)
  {
   if(InpDashShow)
     {
      string l="",s="";
      if(InpSigBuySmall)
         l=Join(l,"Small");
      if(InpSigBuyBig)
         l=Join(l,"Big");
      if(InpSigBuyDiv)
         l=Join(l,"Div");
      if(InpSigGold)
         l=Join(l,"Gold");
      if(InpSigSomL)
         l=Join(l,"Sommi");
      if(InpSigSelSmall)
         s=Join(s,"Small");
      if(InpSigSelBig)
         s=Join(s,"Big");
      if(InpSigSelDiv)
         s=Join(s,"Div");
      if(InpSigSomS)
         s=Join(s,"Sommi");
      string sl;
      switch(InpSlMode)
        {
         case SLM_SWING: sl="Swing "+IntegerToString(g_slLen)+(InpSlAtrBuf>0.0 ? " + "+Zahl(InpSlAtrBuf,4)+" ATR" : ""); break;
         case SLM_SIG:   sl=Zahl(InpSlMult,4)+"x Hoch/Tief der Signalkerze"; break;
         case SLM_SLEN:  sl=Zahl(InpSlMult,4)+"x Länge der Signalkerze"; break;
         case SLM_ELEN:  sl=Zahl(InpSlMult,4)+"x Länge der Einstiegskerze"; break;
         default:        sl=Zahl(InpSlMult,4)+"x ATR "+IntegerToString(InpSlAtrLen)+" ("+TfName(InpSlAtrTF)+")"; break;
        }
      const string kopf="VMC + SMC – Long: "+(l=="" ? "aus" : l)+" | Short: "+(s=="" ? "aus" : s)
                        +(InpQqeUse ? " | QQE: "+(InpQqeMode==QQE_BALKEN ? "Balken" : "0-Linie") : "")+" | SMC: "+SmcRegel()+" | SL: "+sl
                        +(InpSlMinPct>0.0 ? " | min. "+Zahl(InpSlMinPct,4)+" %" : "");
      TabReset(6);
      TabRow();
      TabSet(0,"RR",COL_TXT);
      TabSet(1,"Trades",COL_TXT);
      TabSet(2,"Gewinner",COL_TXT);
      TabSet(3,"Winrate",COL_TXT);
      TabSet(4,"Summe R",COL_TXT);
      TabSet(5,"R / 100 Trades",COL_TXT);
      const int m=ArraySize(g_rr);
      int    best=-1;
      double bv=-1e10;
      for(int i=0; i<m; i++)
         if(g_rTr[i]>0 && R9(g_rSum[i]/g_rTr[i])>bv)
           {
            bv=R9(g_rSum[i]/g_rTr[i]);
            best=i;
           }
      for(int i=0; i<m; i++)
        {
         const int    t=g_rTr[i];
         const double r100=(t>0 ? g_rSum[i]/t*100.0 : 0.0);
         const color  c=(t==0 ? clrGray : r100>0.0 ? COL_POS : COL_NEG);
         TabRow();
         TabSet(0,"1:"+Zahl(g_rr[i],4)+(g_rIn[i] ? " (offen)" : ""),COL_TXT);
         TabSet(1,IntegerToString(t),COL_TXT);
         TabSet(2,IntegerToString(g_rWin[i]),COL_TXT);
         TabSet(3,t>0 ? DoubleToString((double)g_rWin[i]/t*100.0,1)+" %" : "–",COL_TXT);
         TabSet(4,Zahl(g_rSum[i],2),c);
         TabSet(5,t>0 ? Zahl(r100,1) : "–",c);
         if(i==best)
            for(int z=0; z<6; z++)
               g_tb[(g_tRows-1)*6+z]=(int)COL_BEST;
        }
      if(InpPosShow)
        {
         const double r100=(g_pN>0 ? g_pSum/g_pN*100.0 : 0.0),ns=g_pSum-g_pFee,n100=(g_pN>0 ? ns/g_pN*100.0 : 0.0);
         const color  c=(g_pN==0 ? clrGray : r100>0.0 ? COL_POS : COL_NEG),c2=(g_pN==0 ? clrGray : n100>0.0 ? COL_POS : COL_NEG);
         TabRow();
         TabSet(0,"Boxen 1:"+Zahl(InpPosRR,4),COL_YELLOW);
         TabSet(1,IntegerToString(g_pN),COL_TXT);
         TabSet(2,IntegerToString(g_pWin),COL_TXT);
         TabSet(3,g_pN>0 ? DoubleToString((double)g_pWin/g_pN*100.0,1)+" %" : "–",COL_TXT);
         TabSet(4,Zahl(g_pSum,2),c);
         TabSet(5,g_pN>0 ? Zahl(r100,1) : "–",c);
         TabRow();
         TabSet(0,"nach Gebühren",COL_YELLOW);
         TabSet(1,Zahl(InpFeePct,4)+" %",COL_TXT);
         TabSet(4,Zahl(ns,2),c2);
         TabSet(5,g_pN>0 ? Zahl(n100,1) : "–",c2);
        }
      TabShow(g_lDash,kopf,InpDashSize);
     }
   if(InpTabShow)
     {
      const string nam[10]={"Buy klein","BUY","BUY Div","GOLD","Sommi Long","Sell klein","SELL","SELL Div","Sommi Short","Gesamt"};
      const bool   an[10]={InpSigBuySmall,InpSigBuyBig,InpSigBuyDiv,InpSigGold,InpSigSomL,InpSigSelSmall,InpSigSelBig,InpSigSelDiv,InpSigSomS,true};
      const double tp[3]={InpTp1,InpTp2,InpTp3};
      TabReset(8);
      TabRow();
      TabSet(0,"Signal",COL_TXT);
      TabSet(1,"Anzahl",COL_TXT);
      for(int z=0; z<3; z++)
        {
         TabSet(2+z*2,"TP"+IntegerToString(z+1)+" ("+Zahl(tp[z],4)+"R) Treffer",COL_TXT);
         TabSet(3+z*2,"Summe R",COL_TXT);
        }
      for(int t=0; t<10; t++)
        {
         if(!an[t])
            continue;
         TabRow();
         TabSet(0,nam[t],t==9 ? COL_YELLOW : COL_TXT);
         TabSet(1,IntegerToString(g_sAnz[t]),COL_TXT);
         for(int z=0; z<3; z++)
           {
            const int    n=g_sZu[t*3+z],w=g_sWin[t*3+z];
            const double rs=w*tp[z]-(n-w);
            TabSet(2+z*2,n>0 ? IntegerToString(w)+" ("+DoubleToString((double)w/n*100.0,1)+" %)" : "–",COL_TXT);
            TabSet(3+z*2,n>0 ? (rs>0.0 ? "+" : "")+Zahl(rs,1)+" R" : "–",n==0 ? clrGray : rs>0.0 ? COL_POS : COL_NEG);
           }
        }
      TabShow(g_lTab,"Backtest je Signal (ohne Gebühren, SL = -1R)",InpTabSize);
     }
   PlaceTabs();
  }

//+------------------------------------------------------------------+
//| Steuerung der Anzeige                                            |
//+------------------------------------------------------------------+
//--- löscht Labels, Linien und Boxen-Zeichen dieser Instanz.
//    MT5 legt Zeichnungen verzögert an. ObjectDelete reiht sich dahinter ein, ObjectsDeleteAll würde gerade erst
//    angelegte übersehen. Deshalb wird einzeln beim Namen gelöscht; neu angelegte bekommen danach neue Namen.
void ClearObjects(void)
  {
   if(g_pre=="")
      return;
   for(int j=0; j<g_labN; j++)
      if(g_lab[j].da)
        {
         ObjectDelete(0,g_pre+"L"+IntegerToString(g_lab[j].id));
         g_lab[j].da=false;
         g_lab[j].id=g_labId++;
        }
   for(int j=0; j<g_conN; j++)
      if(g_con[j].da)
        {
         ObjectDelete(0,g_pre+"C"+IntegerToString(g_con[j].id));
         g_con[j].da=false;
         g_con[j].id=g_labId++;
        }
   for(int j=0; j<g_posN; j++)
     {
      KillPos(j);
      g_pos[j].fertig=false;
     }
   g_posGen++;
   g_posAb=0;
   g_objDirty=true;
  }

//--- sofort = Chart wurde verschoben oder neu gerechnet, sonst höchstens 4 Bilder je Sekunde
void Paint(const bool sofort)
  {
   if(!g_draw || g_n<10)
      return;
   const ulong jetzt=GetTickCount64();
   if(!sofort && jetzt<g_tBlick && !(g_objDirty && g_win>=0))
      return;                         // bei schnellen Ticks nicht jedes Mal den Chart abfragen; der Timer holt es nach
   const int win=ChartWindowFind();
   g_tBlick=jetzt+(win<0 ? 1000 : 100);
   if(win<0)
      return;                         // Indikator liegt nicht im Chart (z. B. von einem EA geladen)
   bool neu=false;
   if(win!=g_win)
     {
      g_win=win;
      if(!InpLblPrice)
         ClearObjects();
      g_oscDirty=true;
      g_tabDirty=true;
     }
//--- Welle
   SView v;
   if(GetView(win,v))
     {
      const bool gleich=SameView(v,g_vOsc);
      if(!gleich || (g_oscDirty && (sofort || jetzt-g_tOsc>=250)))
        {
         FitScale(v);
         if(InpRender==REND_TV)
           {
            DrawOsc(v);
            neu=true;
           }
         else
            if(v.scale!=g_balken)      // Money-Flow-Balken so breit wie die Kerzen
              {
               g_balken=v.scale;
               PlotIndexSetInteger(26,PLOT_LINE_WIDTH,MathMax(1,(1<<v.scale)-1));
               neu=true;
              }
         g_vOsc=v;
         g_oscDirty=false;
         g_tOsc=jetzt;
        }
     }
//--- Labels und Boxen
   if(g_objDirty)
     {
      g_objDirty=SyncLabels();
      neu=true;
     }
   if((InpPosShow || g_smcZeig) && GetView(0,v))
     {
      const bool gleich=SameView(v,g_vBox);
      const bool faellig=(g_boxDirty && (sofort || jetzt-g_tBox>=250));
      if(faellig)
        {
         g_boxDirty=SyncBoxes();
         neu=true;
        }
      if((InpRender==REND_TV || g_smcZeig) && (!gleich || faellig))
        {
         DrawBoxes(v);
         neu=true;
        }
      if(!gleich || faellig)
        {
         g_vBox=v;
         g_tBox=jetzt;
        }
     }
//--- Tabellen
   if(g_tabDirty)
     {
      DrawTables();
      g_tabDirty=false;
      neu=true;
     }
   if(g_neuObj>0)
     {
      const int tw=(InpLblPrice ? 0 : g_win);
      if(InpDashShow)
         g_lDash.Front(tw);
      if(InpTabShow)
         g_lTab.Front(tw);
      PlaceTabs();
      g_neuObj=0;
     }
   if(neu)
      ChartRedraw(0);
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id!=CHARTEVENT_CHART_CHANGE || !g_draw)
      return;
   Paint(true);
   PlaceTabs();
  }

void OnTimer(void)
  {
   if(g_n<10)
      return;
   if(g_htfWait && LoadHtf())         // Daten der höheren Zeitrahmen sind inzwischen da
     {
      g_htfWait=false;
      ResetAll();
      Rechne(0);
     }
   if(!g_draw)
      return;
//--- wurden die Zeichnungen von außen gelöscht, neu aufbauen
   if(g_win>=0 && InpRender==REND_TV && g_tOsc>0 && ObjectFind(0,g_lOsc.obj)<0)
     {
      ClearObjects();
      g_oscDirty=true;
      g_boxDirty=true;
      g_tabDirty=true;
     }
   Paint(false);
  }

//+------------------------------------------------------------------+
//| Start und Ende                                                   |
//+------------------------------------------------------------------+
void Plot(const int p,const int breite,const color c1,const color c2=clrNONE,const color c3=clrNONE)
  {
   PlotIndexSetInteger(p,PLOT_LINE_WIDTH,breite);
   if(c2==clrNONE)
      PlotIndexSetInteger(p,PLOT_LINE_COLOR,c1);
   else
     {
      PlotIndexSetInteger(p,PLOT_COLOR_INDEXES,c3==clrNONE ? 2 : 3);
      PlotIndexSetInteger(p,PLOT_LINE_COLOR,0,c1);
      PlotIndexSetInteger(p,PLOT_LINE_COLOR,1,c2);
      if(c3!=clrNONE)
         PlotIndexSetInteger(p,PLOT_LINE_COLOR,2,c3);
     }
  }

void Level(const int n,const double y,const color c,const ENUM_LINE_STYLE st,const int breite)
  {
   IndicatorSetDouble(INDICATOR_LEVELVALUE,n,y);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR,n,c);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE,n,st);
   IndicatorSetInteger(INDICATOR_LEVELWIDTH,n,breite);
  }

void SetupPlots(void)
  {
   for(int p=0; p<PLOTS; p++)
     {
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,p<13 || p==21 || p==22 ? 0.0 : EMPTY_VALUE);
      PlotIndexSetInteger(p,PLOT_SHOW_DATA,p<2 || (p>=13 && p<18));
     }
   if(InpRender==REND_TV || !g_draw)
     {
      for(int p=PLOTS_WERT; p<PLOTS; p++)
         PlotIndexSetInteger(p,PLOT_DRAW_TYPE,DRAW_NONE);
      return;
     }
//--- MT5 kann Flächen nur deckend zeichnen, deshalb die Farben passend zum Hintergrund abdunkeln
   const color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   const bool  hell=((((uint)bg&0xFF)*3+(((uint)bg>>8)&0xFF)*6+(((uint)bg>>16)&0xFF))/10>150);
   const color ws=(hell ? clrBlack : clrWhite);
   const color mUp=(g_mcb ? COL_GREEN : InpColMfUp),mDn=(g_mcb ? C'255,16,0' : InpColMfDn);
   const color k1=(g_mcb ? C'144,202,249' : Mix(InpColWt1,30,bg));                                                    // nur WT1
   const color k2=(g_mcb ? Mix(C'13,71,161',20,k1) : Mix(InpColWt2,25,k1));                                           // WT2 über WT1
   const color k3=(g_mcb ? Mix(C'13,71,161',20,bg) : Mix(InpColWt2,25,bg));                                           // nur WT2
   Plot(23,1,k1,k1);
   Plot(24,1,k2,k2);
   Plot(25,1,k3,k3);
   Plot(26,1,Mix(mUp,g_mcb ? 20 : 35,bg),Mix(mDn,g_mcb ? 20 : 35,bg));
   Plot(27,g_mcb ? 2 : 1,g_mcb ? COL_YELLOW : Mix(InpColVwap==clrWhite ? ws : InpColVwap,20,bg));
   Plot(28,1,Mix(mUp,g_mcb ? 30 : 60,bg),Mix(mDn,g_mcb ? 30 : 60,bg));
   Plot(29,2,InpColDivBear);
   Plot(30,2,InpColDivBull);
   Plot(31,2,InpColDivBear);
   Plot(32,2,InpColDivBull);
   Plot(33,2,g_mcb ? COL_GREEN : InpColRsiOs,g_mcb ? COL_RED : InpColRsiOb,g_mcb ? COL_PURPLE : InpColRsiNa);
   Plot(34,1,C'230,0,0');
   Plot(35,1,C'56,255,66');
   Plot(36,2,Mix(InpColStK,55,bg));
   Plot(37,1,Mix(InpColStD,60,bg));
   Plot(38,1,C'230,0,0');
   Plot(39,1,C'56,255,66');
   Plot(40,2,Mix(C'103,58,183',10,ws));
   Plot(41,2,Mix(COL_YELLOW,40,bg));
   const int code[10]={79,79,117,117,159,159,159,108,108,108};
   for(int j=0; j<10; j++)
      PlotIndexSetInteger(42+j,PLOT_ARROW,code[j]);
   Plot(42,1,COL_PINK);
   Plot(43,1,COL_BLUEL);
   Plot(44,1,COL_PINK);
   Plot(45,1,COL_BLUEL);
   Plot(46,3,InpColDotUp,InpColDotDn);
   Plot(47,2,Mix(COL_GREEN,40,bg));
   Plot(48,2,Mix(COL_RED,40,bg));
   Plot(49,1,COL_GREEN);
   Plot(50,1,COL_RED);
   Plot(51,2,COL_ORANGE);
   if(g_mcb)
     {
      const color c=Mix(ws,45,bg);
      IndicatorSetInteger(INDICATOR_LEVELS,6);
      Level(0,0.0,Mix(ws,50,bg),STYLE_SOLID,1);
      Level(1,InpOb1,c,STYLE_DOT,1);
      Level(2,InpOb2,c,STYLE_SOLID,2);
      Level(3,InpOb3,c,STYLE_DOT,1);
      Level(4,InpOs1,c,STYLE_DOT,1);
      Level(5,InpOs2,c,STYLE_SOLID,2);
     }
   else
     {
      IndicatorSetInteger(INDICATOR_LEVELS,4);
      Level(0,0.0,Mix(ws,50,bg),STYLE_SOLID,1);
      Level(1,InpOb2,Mix(ws,80,bg),STYLE_SOLID,1);
      Level(2,InpOb3,Mix(ws,88,bg),STYLE_DOT,1);
      Level(3,InpOs2,Mix(ws,80,bg),STYLE_SOLID,1);
     }
  }

//--- Kennzahl des Charts, passt genau in eine globale Variable
double ChartKey(void) { return((double)(ChartID()%1000000007)); }

//--- Reste einer früheren Instanz entfernen (z. B. nach einem Absturz des Terminals)
void CleanOld(void)
  {
   string tot[];
   for(int j=ObjectsTotal(0)-1; j>=0; j--)
     {
      const string n=ObjectName(0,j);
      if(StringFind(n,PRAEFIX)!=0)
         continue;
      const int e=StringFind(n,"_",StringLen(PRAEFIX));
      if(e<0)
         continue;
      const string id=StringSubstr(n,0,e+1);
      if(id==g_pre || (GlobalVariableCheck(id) && GlobalVariableGet(id)==ChartKey()))
         continue;                    // gehört zu dieser oder einer anderen laufenden Instanz in diesem Chart
      bool da=false;
      for(int z=ArraySize(tot)-1; z>=0; z--)
         if(tot[z]==id)
            da=true;
      if(!da)
        {
         const int m=ArraySize(tot);
         ArrayResize(tot,m+1);
         tot[m]=id;
        }
     }
   for(int z=ArraySize(tot)-1; z>=0; z--)
      ObjectsDeleteAll(0,tot[z]);
  }

int OnInit(void)
  {
   UDbl u;
   u.u=0x7FF8000000000000;
   NaN=u.d;
//--- Einstellungen absichern
   g_mcb=(InpLook==LOOK_MCB);
   g_chLen=MathMax(1,InpWtChLen);
   g_avgLen=MathMax(1,InpWtAvgLen);
   g_wtMaLen=MathMax(1,InpWtMaLen);
   g_mfiLen=MathMax(1,InpMfiPeriod);
   g_stLen=MathMax(1,InpStLen);
   g_stK=MathMax(1,InpStK);
   g_stD=MathMax(1,InpStD);
   g_tcLen=MathMax(1,InpTcLen);
   g_slLen=MathMax(1,InpSlLen);
   g_bbLen=MathMax(1,InpQqeBbLen);
   g_posMax=MathMin(150,MathMax(1,InpPosMax));
   g_swing=MathMax(1,MathMin(50,InpSwingLength));
   g_zonen=MathMax(5,MathMin(SMC_ZONEN,InpHistory));
   g_hoehe=MathMax(1.0,MathMin(10.0,InpBoxWidth));
   g_kerzen=MathMax(1,InpSmcKerzen);
   g_tol=MathMax(0.0,InpSmcTol);
   g_smcZeig=(InpSmcShow || InpShowSwings || InpShowZigZag);
   g_sec=PeriodSeconds(_Period);
   g_dpi=MathMax(1.0,TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0);
   g_draw=(!InpOnlyCalc && !(MQLInfoInteger(MQL_TESTER)!=0 && MQLInfoInteger(MQL_VISUAL_MODE)==0) && MQLInfoInteger(MQL_OPTIMIZATION)==0);
   g_n=0;
   g_off=0;
   g_erst=true;
//--- RR-Stufen lesen
   string t[];
   const int m=StringSplit(InpDashRR,',',t);
   ArrayResize(g_rr,0);
   for(int j=0; j<m && ArraySize(g_rr)<15; j++)
     {
      StringReplace(t[j]," ","");
      const double x=StringToDouble(t[j]);
      if(x>0.0)
        {
         const int n=ArraySize(g_rr);
         ArrayResize(g_rr,n+1);
         g_rr[n]=x;
        }
     }
   if(ArraySize(g_rr)==0)
     {
      ArrayResize(g_rr,1);
      g_rr[0]=2.0;
     }
   const int rn=ArraySize(g_rr);
   ArrayResize(g_rSl,rn);
   ArrayResize(g_rTp,rn);
   ArrayResize(g_rSum,rn);
   ArrayResize(g_rDir,rn);
   ArrayResize(g_rTr,rn);
   ArrayResize(g_rWin,rn);
   ArrayResize(g_rIn,rn);
//--- Buffer
   int b=0;
   SetIndexBuffer(b++,bLong);
   SetIndexBuffer(b++,bShort);
   SetIndexBuffer(b++,bBuyS);
   SetIndexBuffer(b++,bBuyB);
   SetIndexBuffer(b++,bBuyD);
   SetIndexBuffer(b++,bGold);
   SetIndexBuffer(b++,bSomL);
   SetIndexBuffer(b++,bSelS);
   SetIndexBuffer(b++,bSelB);
   SetIndexBuffer(b++,bSelD);
   SetIndexBuffer(b++,bSomS);
   SetIndexBuffer(b++,bWarnL);
   SetIndexBuffer(b++,bWarnS);
   SetIndexBuffer(b++,bWt1);
   SetIndexBuffer(b++,bWt2);
   SetIndexBuffer(b++,bVwap);
   SetIndexBuffer(b++,bMfi);
   SetIndexBuffer(b++,bRsi);
   SetIndexBuffer(b++,bStK);
   SetIndexBuffer(b++,bStD);
   SetIndexBuffer(b++,bTc);
   SetIndexBuffer(b++,bSmcL);
   SetIndexBuffer(b++,bSmcS);
   SetIndexBuffer(b++,dA1);
   SetIndexBuffer(b++,dA1z);
   SetIndexBuffer(b++,dA2);
   SetIndexBuffer(b++,dA2z);
   SetIndexBuffer(b++,dA3);
   SetIndexBuffer(b++,dA3z);
   SetIndexBuffer(b++,dAm);
   SetIndexBuffer(b++,dAmC,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(b++,dVl);
   SetIndexBuffer(b++,dMb1);
   SetIndexBuffer(b++,dMb2);
   SetIndexBuffer(b++,dLb);
   SetIndexBuffer(b++,dLu);
   SetIndexBuffer(b++,dLb2);
   SetIndexBuffer(b++,dLu2);
   SetIndexBuffer(b++,dRsi);
   SetIndexBuffer(b++,dRsiC,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(b++,dRb);
   SetIndexBuffer(b++,dRu);
   SetIndexBuffer(b++,dStK);
   SetIndexBuffer(b++,dStD);
   SetIndexBuffer(b++,dSb);
   SetIndexBuffer(b++,dSu);
   SetIndexBuffer(b++,dTc);
   SetIndexBuffer(b++,dSv);
   SetIndexBuffer(b++,dFb);
   SetIndexBuffer(b++,dFu);
   SetIndexBuffer(b++,dDb);
   SetIndexBuffer(b++,dDu);
   SetIndexBuffer(b++,dX);
   SetIndexBuffer(b++,dXc,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(b++,dCb);
   SetIndexBuffer(b++,dCs);
   SetIndexBuffer(b++,dVb);
   SetIndexBuffer(b++,dVs);
   SetIndexBuffer(b++,dGo);
   IndicatorSetString(INDICATOR_SHORTNAME,NAMEKURZ);
   IndicatorSetInteger(INDICATOR_DIGITS,1);
   g_yMax=(InpLblPrice ? 116.0 : 150.0);
   g_yMin=-g_yMax;
   IndicatorSetDouble(INDICATOR_MAXIMUM,g_yMax);
   IndicatorSetDouble(INDICATOR_MINIMUM,g_yMin);
   SetupPlots();
//--- eigener Name je Instanz, damit sich zwei Indikatoren im selben Chart nicht stören
   g_pre=PRAEFIX+IntegerToString((GetTickCount64()*31+GetMicrosecondCount())%100000000)+"_";
   GlobalVariableTemp(g_pre);
   GlobalVariableSet(g_pre,ChartKey());
   g_lOsc.Name(g_pre+"osc");
   g_lBox.Name(g_pre+"box");
   g_lDash.Name(g_pre+"dash");
   g_lTab.Name(g_pre+"tab");
   if(g_draw)
      CleanOld();
   g_vOsc.w=0;
   g_vBox.w=0;
   g_balken=-1;
   EventSetMillisecondTimer(200);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   GlobalVariableDel(g_pre);
   if(g_draw)
     {
      ClearObjects();
      g_lOsc.Kill();
      g_lBox.Kill();
      g_lDash.Kill();
      g_lTab.Kill();
      ObjectsDeleteAll(0,g_pre);
      for(int j=ArraySize(g_img)-1; j>=0; j--)
         ResourceFree(g_img[j].res);
      ArrayFree(g_img);
      ChartRedraw(0);
     }
  }
//+------------------------------------------------------------------+
