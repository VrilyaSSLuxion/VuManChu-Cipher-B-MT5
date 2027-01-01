//+------------------------------------------------------------------+
//|                                        VuManChu-SMC-Kombi-v5.mq5 |
//|           VuManChu B Divergences V17 + SMC Lite für MetaTrader 5 |
//+------------------------------------------------------------------+
// Verbindet zwei Indikatoren: Ein Signal gibt es nur, wenn beide übereinstimmen.
//
//   VuManChu (Fassung "VuManChu-Cipher-B-V17") löst aus: BUY, BUY Div, GOLD, SELL, SELL Div ...
//   SMC Lite (Fassung "SMCLite_v1") muss an derselben Kerze zustimmen. Die Regel ist einstellbar:
//      Zone      Long nur an einer Demand-Zone, Short nur an einer Supply-Zone (Standard)
//      Erst Zone, dann Signal   siehe unten
//      Zone vom großen Chart    neues Preset, siehe unten
//      BOS       der letzte Bruch einer Zone zeigt in die Signalrichtung
//      Struktur  letztes Hoch und Tief sind HH + HL (Long) oder LH + LL (Short)
//      und Mischungen daraus. "Aus" = alle VuManChu-Signale wie in V17.
//   Das gilt für Labels, Positions-Boxen, beide Tabellen, die Alarme 1 bis 3 und die Buffer 0, 1, 11 und 12.
//   Eine Zone zählt erst ab der Kerze, an der sie wirklich feststand. Es gibt also keinen Blick in die Zukunft.
//
// Der Indikator läuft im eigenen Fenster und zeichnet Zonen, Labels, Positions-Boxen und Tabellen in den Preis-Chart.
// VuManChu-Cipher-B-V17 und SMCLite_v1 müssen dafür nicht geladen sein.
//
// SEIT v2 – PRESET "Erst Zone, dann Signal" (oberste Auswahl in den Einstellungen):
//   1. SMC Lite zeichnet eine Supply- oder Demand-Zone.
//   2. Der Kurs war von der Zone weg und läuft sie an.
//   3. Sie hält: Keine Kerze schließt jenseits der Zone, und die Signalkerze schließt wieder außerhalb (abschaltbar).
//   4. Erst danach zählt das VuManChu-Signal: Long an Demand, Short an Supply, bis 20 Kerzen nach der letzten Berührung.
//   Voreingestellt bleibt "Standard", das rechnet wie v1.
//
// SEIT v2 – FILTER (alle einzeln schaltbar und am Anfang aus; dann rechnet der Indikator genau wie v1).
// Ein Signal braucht dann VuManChu, SMC Lite und die Filter:
//    1 Trend-EMA       EMA einer höheren Zeitebene, Standard EMA 200 vom 4h-Chart: Kurs-Seite, Richtung, beides oder EMA 50/200
//    2 Zweite EMA      dasselbe noch einmal, Standard EMA 200 auf dem Chart selbst
//    3 Volumen-Spitze  Signale nach einer Volumen-Spitze meiden (oder verlangen)
//    4 Absorption      Signale nach einem Absorptions-Muster meiden (oder verlangen), Näherung aus Kerze und Volumen
//    5 ADX             nur unter (oder nur über) einer Grenze
//    6 Stop-Abstand    Signale weglassen, deren Stop-Loss zu nah liegt
//   Punkte: Standard ist, dass alle eingeschalteten Filter 1 bis 5 passen müssen. Es geht auch "mindestens X". Filter 6 gilt immer.
//   Die Filter gelten für Labels, Positions-Boxen, beide Tabellen, die Alarme 1 bis 3 und die Buffer 0, 1, 11 und 12.
//   Von höheren Zeitebenen zählen nur fertige Kerzen. Ein Signal verschwindet also nicht nachträglich, und es gibt keinen Blick in die Zukunft.
//   Fehlt für einen Filter noch Verlauf (die EMA 200 vom 4h-Chart braucht 200 Kerzen zu 4 Stunden), passt er nicht.
//   Auf Wunsch zeigt ein graues x, welche Signale die Filter aussortiert haben (die letzten 500, der Grund steht im Tooltip).
//
// SEIT v3 – BOXEN ÜBERSICHTLICHER (Einstellungen: Positions-Boxen -> Darstellung):
//   Standard: Nur das aktuelle Signal hat eine Box, alte Signale bekommen einen grünen Haken oder ein rotes X.
//   Auch möglich: nur die aktuelle Box, alle Boxen schmal, Striche statt Boxen, nur BUY/SELL oder alle Boxen wie in v2.
//   Die aktuelle Box reicht 5 Kerzen nach rechts (einstellbar). Entry, SL und TP stehen in der Mitte oder rechts, auf Wunsch mit Preis.
//   Das ändert nur die Anzeige. Signale, Dashboard, Backtest-Tabelle, Alarme und Buffer rechnen wie in v2.
//
// SEIT v4 – PRESET "Zone vom großen Chart" (oberste Auswahl in den Einstellungen):
//   1. Auf H4 (wählbar M5 bis W1, bis zu drei Zeitebenen zugleich) gibt es eine Supply- oder Demand-Zone.
//   2. Der Kurs war von der Zone weg, läuft sie an und wird abgelehnt: Eine Kerze berührt die Zone und schließt wieder außerhalb.
//      Wählbar ist, ob dafür die Kerze der Zone (z. B. H4) oder eine Kerze auf dem Chart zählt.
//   3. Danach zählt das nächste VuManChu-Signal auf dem Chart: Short an Supply, Long an Demand, bis 3 Kerzen der Zone lang.
//      Schließt eine Kerze jenseits der Zone, ist es vorbei.
//   Der Stop-Loss bleibt wie eingestellt oder kommt hinter die Zone. Zonen entstehen nur aus fertigen Kerzen der großen Zeitebene.
//   Voreingestellt bleibt "Standard", das rechnet wie v3.
//
// SEIT v4 – KERZEN-COUNTDOWN (Einstellungen: Kerzen-Countdown, am Anfang aus):
//   Zeigt neben der laufenden Kerze auf Kurshöhe, wie lange sie noch läuft, z. B. "<--- M15 - 07:42". Weitere Zeitebenen stehen
//   darüber und darunter. Die Ziffern werden kurz vor dem Schluss rot und orange und zu Beginn der neuen Kerze grün.
//   Der Countdown rechnet mit der Serverzeit des Brokers. Er ändert nur die Anzeige.
//
// NEU IN v5 – FERTIGE PRESETS (Einstellungen: Preset: fertige Einstellungen, am Anfang aus):
//   Tagestrend     Signale nur in Richtung des Tagestrends (EMA 50/200 und MACD vom Tageschart), Stop-Loss 2 ATR, Ziel 1:5.
//                  Gedacht für 1h bis 4h. Es gewinnt nur etwa jeder fünfte Trade, dafür sind die Gewinne größer als die Verluste.
//   Sweep          Erst ein Sweep (Docht über ein Hoch oder unter ein Tief), dann eine Inverse FVG, dann das Signal.
//   Verlustserie   Alle Signal-Arten sind an, aber ein Signal zählt erst nach X Verlusten in Folge.
//
// NEU IN v5 – WEITERE FILTER (einzeln schaltbar, am Anfang aus; Zeitebene bei 7 bis 10 frei wählbar):
//    7 MACD            über/unter der Signallinie, über/unter 0 oder beides
//    8 Stochastik      kommt aus dem überverkauften/überkauften Bereich, auf Wunsch mit Kreuzung
//    9 RSI             über/unter 50, nur im Extrem oder nicht im Extrem
//   10 Supertrend      nur in Richtung des Supertrends
//   11 Sweep und FVG   Sweep, Fair Value Gap (hält), Inverse FVG oder erst Sweep und dann eine davon
//   Sie zählen wie die Filter 1 bis 5 für "So viele Filter müssen passen".
//
// NEU IN v5 – VERLUSTSERIEN-MODUS (am Anfang aus):
//   Jedes Signal wird mit Stop-Loss und Ziel verfolgt. Gemeldet und gezeichnet wird erst das Signal nach X Verlusten in Folge.
//   Es zählen nur Trades, die beim Signal schon beendet waren. Eine Serie macht den nächsten Trade nicht wahrscheinlicher zum Gewinn.
//
// NEU IN v5 – ANZEIGE:
//   Klick auf ein altes BUY oder SELL, einen Haken oder ein X öffnet die Box dieses Signals, der nächste Klick schließt sie wieder.
//   Knopfleiste rechts unten: alte Signale, aktuelle Box, Countdown, Zonen oder den ganzen Indikator ausblenden. Alarme laufen weiter.
//   Schriftgrößen für BUY/SELL, für Haken/X und für Entry/SL/TP lassen sich als Zahl eingeben.
//   Kosten: statt einer Gebühr in Prozent kann das Dashboard mit dem Spread des Brokers rechnen.
//
// KNÖPFE IM CHART (abschaltbar mit "Knöpfe anzeigen"):
//   Dashboard und Backtest-Tabelle haben rechts in der Titelzeile einen Knopf zum Minimieren. Übrig bleibt eine kleine
//   Leiste; ein Klick darauf öffnet die Tabelle wieder.
//   Die Welle hat rechts oben denselben Knopf. Er blendet das untere Fenster ganz aus, der Preis-Chart bekommt den Platz.
//   Zurück geht es mit der Leiste "VuManChu Cipher B" links unten im Preis-Chart.
//   Der Zustand bleibt beim Wechsel der Zeitebene und nach einem Neustart von MT5 erhalten.
//
// BUFFER FÜR EAs (iCustom + CopyBuffer, ab Kerze 1 lesen, denn Kerze 0 kann sich noch ändern):
//    0 Long-Signal                 1 Short-Signal                  beide stimmen überein: Signal = 1, sonst 0
//    2 Buy klein    3 BUY groß     4 BUY Div     5 GOLD      6 Sommi Long      (nur VuManChu, ohne SMC Lite und Filter)
//    7 Sell klein   8 SELL groß    9 SELL Div   10 Sommi Short
//   11 Div-Vorwarnung Long        12 Div-Vorwarnung Short
//   13 WT1   14 WT2   15 Fast WT   16 Money Flow   17 RSI   18 Stoch K   19 Stoch D   20 Schaff TC
//   21 SMC Lite stimmt Long zu    22 SMC Lite stimmt Short zu     (nach der gewählten Regel)
//   23 Filter passen zu Long      24 Filter passen zu Short       (Filter 1 bis 5 und 7 bis 11; ohne eingeschaltete Filter immer 1)
//   Alle Signale stehen an der Kerze, an der sie wirklich feststanden (Div und Gold also 2 Kerzen nach dem Punkt).
//   Sommi (6 und 10) wird gerechnet, wenn es irgendwo eingeschaltet ist, und immer, wenn ein EA den Indikator lädt.
//
// AUS EINEM EA LADEN:
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v5",true);          // true = nur rechnen, nichts zeichnen
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v5",true,"",1);     // dasselbe mit Regel 1 = BOS
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v5",true,"",9);     // Preset "Erst Zone, dann Signal"
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v5",true,"",10);    // Preset "Zone vom großen Chart" (H4)
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v5",true,"",0,5,0.0,0,false,"",20,1,true,false,"",240,0,0,0,3,false,0,10.0,0,true,"",0,true,true,16408,50,200,2.0,5.0,"",1);   // Standard, dazu Filter 1: Kurs über/unter EMA 200 vom 4h-Chart
//    int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v5",true,"",0,5,0.0,0,false,"",20,1,true,false,"",240,0,0,0,3,false,0,10.0,0,true,"",1);   // Preset Tagestrend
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
#property version     "5.00"
#property description "VuManChu B Divergences V17 + SMC Lite in einem Indikator"
#property description "Signal nur, wenn beide übereinstimmen: VuManChu löst aus, SMC Lite (Zone, BOS oder Struktur) stimmt zu."
#property description "Mit Filtern: Trend-EMA einer höheren Zeitebene, zweite EMA, Volumen, Absorption, ADX und Stop-Abstand"
#property description "Kein sicheres Handelssignal, keine Anlageberatung."
#property indicator_separate_window
#property indicator_buffers 61
#property indicator_plots   54

//--- 1 bis 25: Signale und Werte (nur Datenfenster und EAs, werden nicht gezeichnet)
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
#property indicator_type24 DRAW_NONE
#property indicator_label24 "Filter Long"
#property indicator_type25 DRAW_NONE
#property indicator_label25 "Filter Short"
//--- 26 bis 54: Zeichnung für die Darstellung "Einfach"
#property indicator_type26 DRAW_FILLING
#property indicator_type27 DRAW_FILLING
#property indicator_type28 DRAW_FILLING
#property indicator_type29 DRAW_COLOR_HISTOGRAM
#property indicator_type30 DRAW_LINE
#property indicator_type31 DRAW_FILLING
#property indicator_type32 DRAW_LINE
#property indicator_type33 DRAW_LINE
#property indicator_type34 DRAW_LINE
#property indicator_type35 DRAW_LINE
#property indicator_type36 DRAW_COLOR_LINE
#property indicator_type37 DRAW_LINE
#property indicator_type38 DRAW_LINE
#property indicator_type39 DRAW_LINE
#property indicator_type40 DRAW_LINE
#property indicator_type41 DRAW_LINE
#property indicator_type42 DRAW_LINE
#property indicator_type43 DRAW_LINE
#property indicator_type44 DRAW_LINE
#property indicator_type45 DRAW_ARROW
#property indicator_type46 DRAW_ARROW
#property indicator_type47 DRAW_ARROW
#property indicator_type48 DRAW_ARROW
#property indicator_type49 DRAW_COLOR_ARROW
#property indicator_type50 DRAW_ARROW
#property indicator_type51 DRAW_ARROW
#property indicator_type52 DRAW_ARROW
#property indicator_type53 DRAW_ARROW
#property indicator_type54 DRAW_ARROW

//+------------------------------------------------------------------+
//| Auswahllisten                                                    |
//+------------------------------------------------------------------+
enum ENUM_SMC_REGEL
  {
   SMC_ZONE = 0,        // Standard: Zone berührt (Long an Demand, Short an Supply)
   SMC_ERST = 9,        // Erst Zone, dann Signal: angelaufen, hält, danach das Signal
   SMC_HTF = 10,        // Zone vom großen Chart: abgelehnt, danach das Signal hier
   SMC_BOS = 1,         // BOS: letzter Bruch in Signalrichtung
   SMC_ODER,            // Zone oder BOS
   SMC_UND,             // Zone und BOS
   SMC_STRUKTUR,        // Struktur: HH + HL = Long, LH + LL = Short
   SMC_ZONE_STRUKTUR,   // Zone und Struktur
   SMC_BOS_STRUKTUR,    // BOS und Struktur
   SMC_ALLE,            // Zone, BOS und Struktur
   SMC_AUS              // Aus (alle VuManChu-Signale)
  };
enum ENUM_HZ_TF
  {
   HZT_AUS = 0,         // Aus
   HZT_M5 = 5,          // M5
   HZT_M15 = 15,        // M15
   HZT_M30 = 30,        // M30
   HZT_H1 = 60,         // H1
   HZT_H2 = 120,        // H2
   HZT_H4 = 240,        // H4
   HZT_H8 = 480,        // H8
   HZT_H12 = 720,       // H12
   HZT_D1 = 1440,       // D1
   HZT_W1 = 10080       // W1
  };
enum ENUM_HZ_ART
  {
   HZA_GROSS = 0,       // Kerze der Zone (z. B. H4) schließt wieder außerhalb
   HZA_KLEIN            // Kerze auf dem Chart schließt wieder außerhalb (früher)
  };
enum ENUM_HZ_SL
  {
   HZS_NORMAL = 0,      // Wie unten unter Stop-Loss eingestellt
   HZS_ZONE,            // Hinter der Zone
   HZS_WEITER           // Der weitere von beiden
  };
enum ENUM_HZ_ZEIG
  {
   HZZ_PRESET = 0,      // Nur bei diesem Preset
   HZZ_IMMER,           // Immer
   HZZ_NIE              // Nie
  };
enum ENUM_SMC_LIVE
  {
   SMC_LIVE = 0,        // Wie TradingView (laufende Kerze zählt mit)
   SMC_FEST             // Nur geschlossene Kerzen (nichts verschwindet wieder)
  };
enum ENUM_CB_FEMA
  {
   FE_AUS = 0,          // Aus
   FE_KURS,             // Kurs über EMA: nur Long, darunter: nur Short
   FE_RICHTUNG,         // EMA steigt: nur Long, fällt: nur Short
   FE_BEIDES,           // Kurs UND Richtung müssen passen
   FE_STAPEL            // Schnelle EMA über langsamer: nur Long, sonst Short
  };
enum ENUM_CB_FWAHL
  {
   FW_AUS = 0,          // Aus
   FW_MEIDEN,           // Meiden (kein Signal danach)
   FW_NUR               // Verlangen (Signal nur danach)
  };
enum ENUM_CB_FABS
  {
   FB_DOCHT = 0,        // Langer Docht bei viel Volumen
   FB_KLEIN,            // Kleine Kerze bei viel Volumen
   FB_BEIDE             // Eins von beiden
  };
enum ENUM_CB_FADX
  {
   FA_AUS = 0,          // Aus
   FA_UNTER,            // Nur unter der Grenze (kein starker Trend)
   FA_UEBER             // Nur über der Grenze (starker Trend)
  };
enum ENUM_CB_FVOL
  {
   FV_AUTO = 0,         // Echtes Volumen, falls vorhanden, sonst Tick-Volumen
   FV_TICK              // Immer Tick-Volumen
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
enum ENUM_CB_BOX
  {
   BOX_HAKEN = 0,       // Nur aktuelles Signal, alte mit Haken oder X
   BOX_AKTUELL,         // Nur aktuelles Signal
   BOX_KURZ,            // Alle Signale, alte Boxen schmal
   BOX_STRICHE,         // Striche statt Boxen
   BOX_LABELS,          // Keine Boxen, nur BUY / SELL
   BOX_ALLE             // Alle Boxen in voller Länge (wie früher)
  };
enum ENUM_CB_BTEXT
  {
   BTX_MITTE = 0,       // In der Mitte der Box
   BTX_RECHTS,          // Rechts neben der Box
   BTX_AUS              // Aus
  };
enum ENUM_TM_POS
  {
   TMP_AUTO = 0,        // Rechts neben Kerze und aktueller Box
   TMP_KERZE,           // Direkt neben der laufenden Kerze
   TMP_RECHTS           // Am rechten Chartrand
  };
enum ENUM_TM_ART
  {
   TMA_RAHMEN = 0,      // Rahmen um alles, eine Box je Zeitebene
   TMA_EINE,            // Eine gemeinsame Box
   TMA_BOXEN            // Nur Boxen, ohne Rahmen
  };
enum ENUM_TM_FMT
  {
   TMF_AUTO = 0,        // Automatisch (07:42 oder 01:07:42)
   TMF_MS,              // Immer Minuten:Sekunden
   TMF_HMS              // Immer Stunden:Minuten:Sekunden
  };
enum ENUM_CB_PRESET
  {
   PS_AUS = 0,          // Aus (eigene Einstellungen)
   PS_TREND = 1,        // Tagestrend: mit dem Trend, weiter Stop, weites Ziel
   PS_SWEEP = 2,        // Erst Sweep, dann Inverse FVG, dann Signal
   PS_SERIE = 3         // Verlustserie: alle Signale an, erst nach X Verlusten
  };
enum ENUM_CB_FMACD
  {
   FM_AUS = 0,          // Aus
   FM_SIGNAL,           // Long nur über der Signallinie, Short darunter
   FM_NULL,             // Long nur über 0, Short unter 0
   FM_BEIDES            // Beides zugleich
  };
enum ENUM_CB_FSTO
  {
   FT_AUS = 0,          // Aus
   FT_EXTREM,           // Long nach überverkauft, Short nach überkauft
   FT_KREUZ,            // Ebenso, und K hat D schon gekreuzt
   FT_KD                // Long nur wenn K über D, Short darunter
  };
enum ENUM_CB_FRSI
  {
   FI_AUS = 0,          // Aus
   FI_MITTE,            // Long nur über 50, Short nur unter 50
   FI_EXTREM,           // Long nur überverkauft, Short nur überkauft
   FI_NICHT             // Long nicht überkauft, Short nicht überverkauft
  };
enum ENUM_CB_FX
  {
   FX_AUS = 0,          // Aus
   FX_SWEEP,            // Sweep: Hoch oder Tief kurz durchbrochen
   FX_FVG,              // Fair Value Gap angelaufen und hält
   FX_IFVG,             // Inverse FVG
   FX_SWFVG,            // Erst Sweep, dann FVG, die hält
   FX_SWIFVG,           // Erst Sweep, dann Inverse FVG
   FX_SWBEI             // Erst Sweep, dann eine von beiden
  };
enum ENUM_CB_FXQ
  {
   FQ_SWING = 0,        // Letztes Swing-Hoch/Tief
   FQ_TAG,              // Hoch/Tief vom Vortag
   FQ_BEIDE             // Beide (eines reicht)
  };
enum ENUM_CB_VS
  {
   VS_AUS = 0,          // Aus
   VS_SEITE,            // An, BUY und SELL getrennt zählen
   VS_ZUS               // An, BUY und SELL zusammen zählen
  };
enum ENUM_CB_VSB
  {
   VSB_EINS = 0,        // Nur das nächste Signal, dann neu zählen
   VSB_GEWINN           // Alle Signale bis zum ersten Gewinn
  };
enum ENUM_CB_KLICK
  {
   KL_EINE = 0,         // Ja, immer nur eine Box offen
   KL_MEHR,             // Ja, mehrere Boxen gleichzeitig
   KL_AUS               // Nein
  };
enum ENUM_CB_KOST
  {
   KO_PROZENT = 0,      // Gebühr in Prozent (Zeile darüber)
   KO_SPREAD            // Aktueller Spread vom Broker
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
input ENUM_SMC_REGEL   InpSmcRegel    = SMC_ZONE;     // Preset: Wann gilt ein VuManChu-Signal?
input int              InpSmcKerzen   = 5;            // Standard: berührt in den letzten X Kerzen (1 = Signalkerze)
input double           InpSmcTol      = 0.0;          // Zonen: auch knapp davor zählt, bis x ATR (0 = muss berühren)
input int              InpSmcBosMax   = 0;            // BOS: nur in den letzten X Kerzen (0 = egal wie alt)
input bool             InpSmcPunkte   = false;        // Große Punkte unten auch nur zeigen, wenn beide übereinstimmen

input group "Preset: Erst Zone, dann Signal (nur wenn oben gewählt)"
input int              InpErstMax     = 20;           // Signal höchstens X Kerzen nach der letzten Berührung der Zone
input int              InpErstAb      = 1;            // Signal frühestens X Kerzen nach dem Anlaufen (0 = sofort)
input bool             InpErstRaus    = true;         // Signalkerze muss wieder außerhalb der Zone schließen
input bool             InpErstFrisch  = false;        // Nur beim ersten Anlaufen einer Zone (frische Zone)

input group "Preset: Zone vom großen Chart (nur wenn oben gewählt)"
input ENUM_HZ_TF       InpHzTF1       = HZT_H4;       // Zeitebene der Zonen
input ENUM_HZ_TF       InpHzTF2       = HZT_AUS;      // Zweite Zeitebene (eine von allen reicht)
input ENUM_HZ_TF       InpHzTF3       = HZT_AUS;      // Dritte Zeitebene
input ENUM_HZ_ART      InpHzArt       = HZA_GROSS;    // Wann gilt die Zone als abgelehnt?
input int              InpHzMax       = 3;            // Signal bis X Kerzen der Zone nach der Ablehnung
input bool             InpHzFrisch    = false;        // Nur beim ersten Anlaufen einer Zone (frische Zone)
input ENUM_HZ_SL       InpHzSl        = HZS_NORMAL;   // Stop-Loss bei diesem Preset
input double           InpHzPuf       = 10.0;         // Stop hinter der Zone: Puffer in % der Zonenhöhe
input ENUM_HZ_ZEIG     InpHzZeig      = HZZ_PRESET;   // Große Zonen im Chart anzeigen
input bool             InpHzNur       = true;         // Bei diesem Preset die Zonen und BOS vom Chart ausblenden

input group "Preset: fertige Einstellungen"
input ENUM_CB_PRESET   InpPreset      = PS_AUS;       // Preset
input bool             InpPsSmc       = true;         // Beim Preset muss SMC Lite nicht zustimmen
input bool             InpTrMacd      = true;         // Tagestrend: MACD muss auch über/unter 0 liegen
input ENUM_TIMEFRAMES  InpTrTF        = PERIOD_D1;    // Tagestrend: Zeitebene des Trends
input int              InpTrFast      = 50;           // Tagestrend: schnelle EMA
input int              InpTrSlow      = 200;          // Tagestrend: langsame EMA
input double           InpTrAtr       = 2.0;          // Tagestrend: Stop-Loss in ATR vom Chart (0 = Stop wie unten)
input double           InpTrRR        = 5.0;          // Tagestrend: Ziel der Boxen in R (0 = RR wie unten)

input group "Filter 1: Trend-EMA (Standard: EMA 200 vom 4h-Chart)"
input ENUM_CB_FEMA     InpF1Art       = FE_AUS;       // Filter 1
input ENUM_TIMEFRAMES  InpF1TF        = PERIOD_H4;    // Zeitebene der EMA
input int              InpF1Len       = 200;          // EMA Länge
input int              InpF1Schnell   = 50;           // Länge der schnellen EMA (nur für "Schnelle EMA ...")
input int              InpF1Zur       = 5;            // Richtung: Vergleich mit dem Wert vor X Kerzen
input color            InpF1Farbe     = C'41,98,255'; // Farbe der Linie

input group "Filter 2: Zweite EMA (Standard: EMA 200 auf dem Chart)"
input ENUM_CB_FEMA     InpF2Art       = FE_AUS;       // Filter 2
input ENUM_TIMEFRAMES  InpF2TF        = PERIOD_CURRENT; // Zeitebene der EMA (aktuell = Chart)
input int              InpF2Len       = 200;          // EMA Länge
input int              InpF2Schnell   = 50;           // Länge der schnellen EMA (nur für "Schnelle EMA ...")
input int              InpF2Zur       = 5;            // Richtung: Vergleich mit dem Wert vor X Kerzen
input color            InpF2Farbe     = C'255,152,0'; // Farbe der Linie

input group "Filter 3: Volumen-Spitzen"
input ENUM_CB_FWAHL    InpF3Art       = FW_AUS;       // Filter 3
input double           InpF3Fak       = 2.0;          // Spitze = mindestens X-faches Durchschnitts-Volumen
input int              InpF3Kerzen    = 5;            // In den letzten X Kerzen (mit Signalkerze)

input group "Filter 4: Absorption (Näherung aus Kerze und Volumen)"
input ENUM_CB_FWAHL    InpF4Art       = FW_AUS;       // Filter 4
input ENUM_CB_FABS     InpF4Muster    = FB_DOCHT;     // Muster
input double           InpF4Fak       = 1.5;          // Mindestens X-faches Durchschnitts-Volumen
input double           InpF4Docht     = 40.0;         // Langer Docht: mindestens X % der Kerze
input double           InpF4Klein     = 1.0;          // Kleine Kerze: höchstens X ATR lang
input int              InpF4Kerzen    = 5;            // In den letzten X Kerzen (mit Signalkerze)

input group "Filter 5: ADX (Trendstärke)"
input ENUM_CB_FADX     InpF5Art       = FA_AUS;       // Filter 5
input ENUM_TIMEFRAMES  InpF5TF        = PERIOD_CURRENT; // Zeitebene (aktuell = Chart)
input int              InpF5Len       = 14;           // ADX Länge
input double           InpF5Grenze    = 25.0;         // Grenze

input group "Filter 6: Stop-Loss zu nah (Gebühren fressen den Gewinn)"
input double           InpF6Pct       = 0.0;          // Signal weglassen, wenn der Stop näher ist als X % (0 = aus)

input group "Filter 7: MACD"
input ENUM_CB_FMACD    InpF7Art       = FM_AUS;       // Filter 7
input ENUM_TIMEFRAMES  InpF7TF        = PERIOD_D1;    // Zeitebene (aktuell = Chart)
input int              InpF7Schnell   = 12;           // Schnelle EMA
input int              InpF7Langsam   = 26;           // Langsame EMA
input int              InpF7Signal    = 9;            // Signallinie

input group "Filter 8: Stochastik"
input ENUM_CB_FSTO     InpF8Art       = FT_AUS;       // Filter 8
input ENUM_TIMEFRAMES  InpF8TF        = PERIOD_CURRENT; // Zeitebene (aktuell = Chart)
input int              InpF8K         = 14;           // K Länge
input int              InpF8Glatt     = 3;            // K Glättung
input int              InpF8D         = 3;            // D Länge
input double           InpF8Unten     = 20.0;         // Überverkauft unter
input double           InpF8Oben      = 80.0;         // Überkauft über
input int              InpF8Kerzen    = 5;            // Extrem in den letzten X Kerzen

input group "Filter 9: RSI"
input ENUM_CB_FRSI     InpF9Art       = FI_AUS;       // Filter 9
input ENUM_TIMEFRAMES  InpF9TF        = PERIOD_CURRENT; // Zeitebene (aktuell = Chart)
input int              InpF9Len       = 14;           // RSI Länge
input double           InpF9Unten     = 30.0;         // Überverkauft unter
input double           InpF9Oben      = 70.0;         // Überkauft über

input group "Filter 10: Supertrend"
input bool             InpF10An       = false;        // Filter 10: Long nur im Aufwärtstrend, Short im Abwärtstrend
input ENUM_TIMEFRAMES  InpF10TF       = PERIOD_H4;    // Zeitebene (aktuell = Chart)
input int              InpF10Len      = 10;           // ATR Länge
input double           InpF10Fak      = 3.0;          // Faktor

input group "Filter 11: Sweep, Fair Value Gap und Inverse FVG"
input ENUM_CB_FX       InpF11Art      = FX_AUS;       // Filter 11
input ENUM_CB_FXQ      InpF11Quelle   = FQ_SWING;     // Sweep von welchem Hoch/Tief?
input int              InpF11Swing    = 10;           // Swing: Kerzen links und rechts vom Hoch/Tief
input int              InpF11Kerzen   = 10;           // Signal in den letzten X Kerzen danach
input int              InpF11Abst     = 30;           // Höchstens X Kerzen zwischen Sweep und FVG
input double           InpF11Min      = 0.2;          // FVG: Mindestgröße in ATR
input int              InpF11Alter    = 100;          // FVG: gilt höchstens X Kerzen

input group "Filter: Punkte, Volumen und Anzeige"
input int              InpFPunkte     = 0;            // So viele Filter müssen passen (0 = alle aktiven, Nr. 6 immer)
input ENUM_CB_FVOL     InpFVolArt     = FV_AUTO;      // Volumen für Filter 3 und 4
input int              InpFVolLen     = 50;           // Durchschnitts-Volumen über X Kerzen davor
input bool             InpFLinien     = true;         // EMA-Linien der aktiven Filter im Preis-Chart zeigen
input bool             InpFWeg        = false;        // Aussortierte Signale als graues x zeigen
input bool             InpFKreise     = false;        // Große Punkte unten auch nur zeigen, wenn die Filter passen

input group "Verlustserien-Modus: Signal erst nach X Verlusten in Folge"
input ENUM_CB_VS       InpVsArt       = VS_AUS;       // Verlustserien-Modus
input int              InpVsN         = 4;            // Signal erst nach X Verlusten in Folge
input ENUM_CB_VSB      InpVsBis       = VSB_EINS;     // Welche Signale gelten dann?
input double           InpVsRR        = 0.0;          // Ziel für Gewinn/Verlust in R (0 = RR der Boxen)
input bool             InpVsZeig      = false;        // Längste Serien immer im Dashboard zeigen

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

input group "VuManChu – Long (gilt für Labels, Trades, Tabellen und Alarme)"
input bool             InpSigBuySmall = false;        // Buy (Small green dot)
input bool             InpSigBuyBig   = true;         // Buy (Big green circle)
input bool             InpSigBuyDiv   = true;         // Buy (Big green circle + Div)
input bool             InpSigGold     = true;         // GOLD Buy (Big GOLDEN circle)
input bool             InpSigSomL     = false;        // Sommi bullish flag/diamond

input group "VuManChu – Short (gilt für Labels, Trades, Tabellen und Alarme)"
input bool             InpSigSelSmall = false;        // Sell (Small red dot)
input bool             InpSigSelBig   = true;         // Sell (Big red circle)
input bool             InpSigSelDiv   = true;         // Sell (Big red circle + Div)
input bool             InpSigSomS     = false;        // Sommi bearish flag/diamond

input group "Label Settings"
input bool             InpLblShow     = true;         // BUY/SELL Labels anzeigen
input bool             InpLblPrice    = true;         // Labels auf dem Preis-Chart (aus = im Indikator-Fenster)
input ENUM_CB_SIZE     InpLblSize     = SZ_SMALL;     // Label Größe
input double           InpLblPt       = 0;            // BUY/SELL: eigene Schriftgröße als Zahl (0 = Label Größe)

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
input ENUM_CB_KOST     InpKosten      = KO_PROZENT;   // Kosten für die Zeile "nach Gebühren" (nur Dashboard)

input group "Knöpfe im Chart"
input bool             InpKnopf       = true;         // Knöpfe anzeigen (Tabellen minimieren, Welle ausblenden)
input bool             InpMinDash     = false;        // Dashboard beim Laden minimiert
input bool             InpMinTab      = false;        // Backtest-Tabelle beim Laden minimiert
input bool             InpMinWelle    = false;        // Welle (unteres Fenster) beim Laden ausgeblendet
input bool             InpMenue       = true;         // Knopfleiste zum Ein- und Ausblenden anzeigen
input ENUM_CB_POS      InpMnPos       = POS_UR;       // Platz der Knopfleiste
input ENUM_CB_SIZE     InpMnSize      = SZ_SMALL;     // Größe der Knopfleiste
input bool             InpMnSig       = true;         // Knopf: alte Signale (BUY/SELL, Haken, X)
input bool             InpMnBox       = true;         // Knopf: aktuelle Box
input bool             InpMnTm        = true;         // Knopf: Countdown (wenn eingeschaltet)
input bool             InpMnZone      = true;         // Knopf: Zonen
input bool             InpMnAlles     = true;         // Knopf: ganzer Indikator
input ENUM_CB_KLICK    InpKlick       = KL_EINE;      // Klick auf ein Signal öffnet seine Box

input group "Kerzen-Countdown (Restzeit bis zum Kerzenschluss)"
input bool             InpTmShow      = false;        // Countdown anzeigen
input string           InpTmListe     = "M1,M5,M15,H1"; // Weitere Zeitebenen (bis W1 und MN1, leer = nur Chart)
input ENUM_TM_POS      InpTmPos       = TMP_AUTO;     // Platz
input int              InpTmAbst      = 30;           // Abstand zur laufenden Kerze (Pixel)
input bool             InpTmRand      = true;         // Rechten Chartrand einschalten und bei Bedarf verbreitern
input ENUM_TM_ART      InpTmArt       = TMA_RAHMEN;   // Aufbau
input ENUM_TM_FMT      InpTmFmt       = TMF_AUTO;     // Format der Zeit
input bool             InpTmName      = true;         // Zeitebene davorschreiben
input string           InpTmPfeil     = "<--- ";      // Text vor der Zeile des Charts (leer = nichts)
input int              InpTmPt        = 8;            // Schriftgröße
input color            InpTmCol       = clrWhite;     // Schrift: Zeitebene des Charts
input color            InpTmCol2      = clrSilver;    // Schrift: weitere Zeitebenen
input color            InpTmBg        = C'20,20,20';  // Hintergrund
input color            InpTmGold      = clrGold;      // Rahmen: Zeitebene des Charts
input color            InpTmGrau      = clrDimGray;   // Rahmen: weitere Zeitebenen
input color            InpTmAussen    = clrSilver;    // Rahmen um alles
input bool             InpTmAmpel     = true;         // Ampel: Ziffern kurz vor und nach dem Schluss färben
input bool             InpTmAmpelNur  = false;        // Ampel nur in der Zeile des Charts
input int              InpTmRot       = 10;           // Ampel rot: ab X Sekunden vor Schluss (0 = aus)
input int              InpTmOrange    = 5;            // Ampel orange: letzte X Sekunden (0 = aus)
input int              InpTmGruen     = 5;            // Ampel grün: erste X Sekunden der neuen Kerze (0 = aus)
input color            InpTmColRot    = clrRed;       // Ampel: Farbe rot
input color            InpTmColOr     = clrOrange;    // Ampel: Farbe orange
input color            InpTmColGr     = clrLime;      // Ampel: Farbe grün
input string           InpTmEigene    = "";           // Eigene Zeiten rot/orange/grün, z. B. M5=60/30/5; H1=60/30/5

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
input ENUM_CB_BOX      InpBoxArt      = BOX_HAKEN;    // Darstellung
input int              InpBoxAkt      = 5;            // Aktuelle Box: X Kerzen nach rechts verlängern
input int              InpBoxBreit    = 3;            // Alte Boxen und Striche: X Kerzen breit
input bool             InpBoxHaken    = true;         // Haken oder X bei fertigen Trades
input ENUM_CB_BTEXT    InpBoxText     = BTX_MITTE;    // Aktuelle Box: Entry, SL und TP beschriften
input bool             InpBoxPreis    = true;         // Aktuelle Box: Preise dazuschreiben
input color            InpEntryCol    = clrWhite;     // Entry-Linie: Farbe
input int              InpEntryDick   = 1;            // Entry-Linie und Striche: Dicke (1-5)
input double           InpPosRR       = 2.0;          // Festes RR (Gewinnziel in R)
input bool             InpPosMulti    = true;         // Jedes Signal zeichnen (auch überlappend)
input bool             InpPosLoss     = true;         // Verlust-Trades auch zeigen
input int              InpPosMax      = 100;          // Anzahl gezeichneter Boxen (die letzten, max. 150)
input int              InpPosBars     = 120;          // Nur "wie früher": lange Boxen ausblenden ab (Kerzen, 0 = nie)
input ENUM_CB_SIZE     InpPosTxt      = SZ_NORMAL;    // Textgröße Haken/RR
input double           InpHakenPt     = 0;            // Haken und X: eigene Schriftgröße (0 = Textgröße oben)
input double           InpBoxPt       = 0;            // Entry, SL, TP: eigene Schriftgröße (0 = Textgröße oben)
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
#define NAMEKURZ   "VMC + SMC Kombi v5"
#define PRAEFIX    "VMCSMC5_"         // Anfang aller Objektnamen
#define PLOTS      54
#define PLOTS_WERT 25                 // so viele Plots sind reine Werte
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
#define M_EL    0x100     // erst Zone: Demand angelaufen und hält (Bits 16-23: Kerzen seit der letzten Berührung)
#define M_ES    0x200     // erst Zone: Supply angelaufen und hält (Bits 24-31: Kerzen seit der letzten Berührung)
#define M_HL    0x400     // Zone vom großen Chart: Demand abgelehnt
#define M_HS    0x800     // Zone vom großen Chart: Supply abgelehnt
#define SMC_ATR   50      // ta.atr(50)
#define SMC_ZONEN 50      // Obergrenze für die Anzahl Zonen je Seite
#define SMC_LISTE 500     // wie max_lines_count und max_labels_count in Pine

//--- Bits der Filter je Kerze. Filter 1 bis 5 belegen je zwei Bits: 1 = passt zu Long, 2 = passt zu Short
#define F_OL    0x00400   // genug Filter passen: Long erlaubt
#define F_OS    0x00800   // genug Filter passen: Short erlaubt
#define F_XL    0x01000   // Stop-Loss zu nah (Long)
#define F_XS    0x02000
#define F_VL    0x1000000 // Verlustserien-Modus: noch nicht genug Verluste (Long)
#define F_VS    0x2000000
#define F_TL    0x4000000 // Preset Tagestrend passt zu Long
#define F_TS    0x8000000
#define COL_WEG C'120,123,134'

//+------------------------------------------------------------------+
//| Buffer                                                           |
//+------------------------------------------------------------------+
double bLong[],bShort[],bBuyS[],bBuyB[],bBuyD[],bGold[],bSomL[],bSelS[],bSelB[],bSelD[],bSomS[],bWarnL[],bWarnS[];
double bWt1[],bWt2[],bVwap[],bMfi[],bRsi[],bStK[],bStD[],bTc[];
double dA1[],dA1z[],dA2[],dA2z[],dA3[],dA3z[],dAm[],dAmC[],dVl[],dMb1[],dMb2[];
double dLb[],dLu[],dLb2[],dLu2[],dRsi[],dRsiC[],dRb[],dRu[],dStK[],dStD[],dSb[],dSu[],dTc[],dSv[];
double dFb[],dFu[],dDb[],dDu[],dX[],dXc[],dCb[],dCs[],dVb[],dVs[],dGo[];
double bSmcL[],bSmcS[];
double bFltL[],bFltS[];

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
//--- vom Preset abhängige Einstellungen (PresetSetup)
ENUM_SMC_REGEL g_regel=SMC_ZONE;
bool   g_sigBuySmall=false,g_sigBuyBig=true,g_sigBuyDiv=true,g_sigGold=true,g_sigSomL=false;
bool   g_sigSelSmall=false,g_sigSelBig=true,g_sigSelDiv=true,g_sigSomS=false;
ENUM_CB_SL      g_slMode=SLM_SWING;
double          g_slMult=1.0,g_posRR=2.0;
ENUM_TIMEFRAMES g_slAtrTF=PERIOD_M5;
int             g_slAtrLen=14;
bool            g_trend=false;        // Preset Tagestrend
ENUM_CB_FX      g_fxArt=FX_AUS;
ENUM_CB_FXQ     g_fxQuelle=FQ_SWING;
int             g_fxSwing=10,g_fxKerzen=10,g_fxAbst=30,g_fxAlter=100;
double          g_fxMin=0.2;
ENUM_CB_VS      g_vsArt=VS_AUS;
int             g_vsN=4;
double          g_vsRR=2.0;
bool            g_vsRech=false;       // Serien mitrechnen (Modus an oder Anzeige gewünscht)
double          g_spread=0.0;

void PresetSetup(void)
  {
   g_regel=(InpPreset!=PS_AUS && InpPsSmc ? SMC_AUS : InpSmcRegel);
   const bool a=(InpPreset==PS_SERIE);
   g_sigBuySmall=(a || InpSigBuySmall);
   g_sigBuyBig=(a || InpSigBuyBig);
   g_sigBuyDiv=(a || InpSigBuyDiv);
   g_sigGold=(a || InpSigGold);
   g_sigSomL=(a || InpSigSomL);
   g_sigSelSmall=(a || InpSigSelSmall);
   g_sigSelBig=(a || InpSigSelBig);
   g_sigSelDiv=(a || InpSigSelDiv);
   g_sigSomS=(a || InpSigSomS);
   g_slMode=InpSlMode;
   g_slMult=InpSlMult;
   g_slAtrTF=InpSlAtrTF;
   g_slAtrLen=InpSlAtrLen;
   g_posRR=InpPosRR;
   g_trend=(InpPreset==PS_TREND);
   if(g_trend && InpTrAtr>0.0)
     {
      g_slMode=SLM_ATR;
      g_slMult=InpTrAtr;
      g_slAtrTF=PERIOD_CURRENT;
      g_slAtrLen=14;
     }
   if(g_trend && InpTrRR>0.0)
      g_posRR=InpTrRR;
   const bool sw=(InpPreset==PS_SWEEP && InpF11Art==FX_AUS);         // eigene Wahl bei Filter 11 geht vor
   g_fxArt=(sw ? FX_SWIFVG : InpF11Art);
   g_fxQuelle=InpF11Quelle;
   g_fxSwing=MathMax(1,MathMin(200,InpF11Swing));
   g_fxKerzen=MathMax(1,InpF11Kerzen);
   g_fxAbst=MathMax(0,InpF11Abst);
   g_fxAlter=MathMax(1,MathMin(1000,InpF11Alter));
   g_fxMin=MathMax(0.0,InpF11Min);
   g_vsArt=(a && InpVsArt==VS_AUS ? VS_SEITE : InpVsArt);
   g_vsN=MathMax(1,InpVsN);
   g_vsRR=(InpVsRR>0.0 ? InpVsRR : g_posRR);
   g_vsRech=(g_vsArt!=VS_AUS || InpVsZeig);
   g_spread=SymbolInfoInteger(_Symbol,SYMBOL_SPREAD)*_Point;
  }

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
   bool              Load(const datetime from,const datetime to,const int vorher=600)
     {
      if(!need)
         return(true);
      MqlRates x[];
      ResetLastError();
      const int got=CopyRates(_Symbol,tf,(datetime)MathMax(0,(long)from-(long)sec*vorher),to,x);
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
//| Filter: EMA und ADX, auf dem Chart oder einer höheren Zeitebene  |
//+------------------------------------------------------------------+
//--- Ende einer höheren Kerze (Monate sind verschieden lang)
datetime HtfEnde(const CHtf &h,const int j)
  {
   if(h.tf!=PERIOD_MN1)
      return(h.r[j].time+h.sec);
   MqlDateTime d;
   TimeToStruct(h.r[j].time,d);
   d.mon++;
   if(d.mon>12)
     {
      d.mon=1;
      d.year++;
     }
   d.day=1;
   d.hour=0;
   d.min=0;
   d.sec=0;
   return(StructToTime(d));
  }

//--- letzte höhere Kerze, die zum Schluss der Chart-Kerze k fertig ist (-1 = keine)
int Fertig(const CHtf &h,const int k)
  {
   const datetime t=gT[k]+g_sec;
   const int j=h.Containing(t-1);
   if(j<0)
      return(-1);
   const datetime e=HtfEnde(h,j);
   if(e<=gT[k])                       // die höhere Kerze zu dieser Chart-Kerze ist noch nicht geladen
      return(-1);
   return(e>t ? j-1 : j);
  }

//--- reicht der geladene Verlauf bis zur laufenden Chart-Kerze? Nach dem Start hinkt MT5 manchmal kurz hinterher.
bool Aktuell(const CHtf &h)
  {
   return(h.n>0 && HtfEnde(h,h.n-1)>gT[g_n-1]);
  }

//--- EMA-Filter. Zeitebenen kleiner als der Chart gibt es nicht, dann gilt der Chart.
class CFiEma
  {
   double            m_ka,m_kb;
   double            m_a[],m_b[];     // EMA und schnelle EMA je Chart-Kerze (nur wenn die EMA auf dem Chart rechnet)
   double            m_sa,m_sb;       // Stand vor der ersten ausgewerteten Kerze
   int               m_vor;           // Anzahl Kerzen, die darin schon stecken
public:
   CHtf              h;
   ENUM_CB_FEMA      art;
   int               len,fast,zur;
   bool              an,chart;
   double            v[],w[];         // Werte, mit denen die Chart-Kerze verglichen wurde (für die Linien)
                     CFiEma(void) { art=FE_AUS; an=false; chart=true; len=200; fast=50; zur=5; m_vor=0; m_sa=0.0; m_sb=0.0; m_ka=1.0; m_kb=1.0; }
   void              Set(const ENUM_CB_FEMA a,const ENUM_TIMEFRAMES tf,const int l,const int f,const int z)
     {
      art=a;
      an=(a!=FE_AUS);
      len=MathMax(1,l);
      fast=MathMax(1,f);
      zur=MathMax(1,z);
      m_ka=2.0/(len+1.0);
      m_kb=2.0/(fast+1.0);
      chart=(PeriodSeconds(tf)<=g_sec);
      h.Set(chart ? PERIOD_CURRENT : tf,an && !chart);
     }
   //--- Kerzen vor dem ausgewerteten Bereich (Einstellung "Nur die letzten X Kerzen") fließen in die EMA mit ein
   void              Vorlauf(const double &c[],const int n)
     {
      m_vor=(an && chart ? n : 0);
      m_sa=0.0;
      m_sb=0.0;
      for(int j=0; j<m_vor; j++)
        {
         m_sa=(j>0 ? m_ka*c[j]+(1.0-m_ka)*m_sa : c[j]);
         m_sb=(j>0 ? m_kb*c[j]+(1.0-m_kb)*m_sb : c[j]);
        }
     }
   void              Size(const int n)
     {
      if(!an)
         return;
      ArrayResize(v,n,RESERVE);
      ArrayResize(w,n,RESERVE);
      if(chart)
        {
         ArrayResize(m_a,n,RESERVE);
         ArrayResize(m_b,n,RESERVE);
        }
     }
   bool              Laden(const datetime von,const datetime bis)
     {
      if(!h.need)
         return(true);
      if(!h.Load(von,bis,MathMax(600,10*MathMax(len,fast))))
         return(false);
      for(int j=0; j<h.n; j++)
        {
         h.a[j]=(j>0 ? m_ka*h.r[j].close+(1.0-m_ka)*h.a[j-1] : h.r[j].close);
         h.b[j]=(j>0 ? m_kb*h.r[j].close+(1.0-m_kb)*h.b[j-1] : h.r[j].close);
        }
      return(!h.mehr && Aktuell(h));
     }
   //--- 1 = passt zu Long, 2 = passt zu Short, 0 = zu keinem
   int               Calc(const int k)
     {
      double e=NaN,p=NaN,s=NaN;       // EMA, EMA vor "zur" Kerzen, schnelle EMA
      if(chart)
        {
         const double x=gC[k];
         m_a[k]=(k>0 ? m_ka*x+(1.0-m_ka)*m_a[k-1] : m_vor>0 ? m_ka*x+(1.0-m_ka)*m_sa : x);
         m_b[k]=(k>0 ? m_kb*x+(1.0-m_kb)*m_b[k-1] : m_vor>0 ? m_kb*x+(1.0-m_kb)*m_sb : x);
         if(k+m_vor>=len-1)
            e=m_a[k];
         if(k+m_vor>=fast-1)
            s=m_b[k];
         if(k>=zur && k+m_vor-zur>=len-1)
            p=m_a[k-zur];
        }
      else
        {
         const datetime t=gT[k]+g_sec;
         const int j=Fertig(h,k);
         if(j>=0)
           {
            //--- endet die höhere Kerze zusammen mit der Chart-Kerze, ist deren Schluss auch ihr Schluss
            const bool zus=(j>0 && HtfEnde(h,j)==t);
            if(j>=len-1)
               e=(zus ? m_ka*gC[k]+(1.0-m_ka)*h.a[j-1] : h.a[j]);
            if(j>=fast-1)
               s=(zus ? m_kb*gC[k]+(1.0-m_kb)*h.b[j-1] : h.b[j]);
            if(j-zur>=len-1)
               p=h.a[j-zur];
           }
        }
      v[k]=e;
      w[k]=s;
      const double c=R9(gC[k]),a=R9(e),b=R9(p),f=R9(s);
      switch(art)
        {
         case FE_KURS:     return(c>a ? 1 : c<a ? 2 : 0);
         case FE_RICHTUNG: return(a>b ? 1 : a<b ? 2 : 0);
         case FE_BEIDES:   return(c>a && a>b ? 1 : c<a && a<b ? 2 : 0);
         case FE_STAPEL:   return(f>a ? 1 : f<a ? 2 : 0);
         default:          break;
        }
      return(3);
     }
  };

//--- ADX (wie ta.dmi)
class CFiAdx
  {
   CRma              m_t,m_p,m_m,m_x;
   double            m_pl[],m_mi[];
   int               m_len;
   //--- eine Kerze: Hoch und Tief, dazu Hoch, Tief und Schluss der Kerze davor
   double            Schritt(const int k,const double hi,const double lo,const double hp,const double lp,const double cp)
     {
      double tr=NaN,dp=NaN,dm=NaN;
      if(Ok(cp))
        {
         const double u=hi-hp,d=lp-lo;
         tr=MathMax(hi-lo,MathMax(MathAbs(hi-cp),MathAbs(lo-cp)));
         dp=(u>d && u>0.0 ? u : 0.0);
         dm=(d>u && d>0.0 ? d : 0.0);
        }
      const double t=m_t.Calc(k,tr),p=m_p.Calc(k,dp),m=m_m.Calc(k,dm);
      const bool   ok=(Ok(t) && t>0.0);
      m_pl[k]=(ok ? 100.0*p/t : k>0 ? m_pl[k-1] : NaN);
      m_mi[k]=(ok ? 100.0*m/t : k>0 ? m_mi[k-1] : NaN);
      const double s=m_pl[k]+m_mi[k];
      return(100.0*m_x.Calc(k,Ok(s) ? MathAbs(m_pl[k]-m_mi[k])/(s==0.0 ? 1.0 : s) : NaN));
     }
public:
   CHtf              h;
   bool              an,chart;
                     CFiAdx(void) { an=false; chart=true; m_len=14; }
   void              Set(const bool ein,const ENUM_TIMEFRAMES tf,const int l)
     {
      an=ein;
      m_len=MathMax(1,l);
      chart=(PeriodSeconds(tf)<=g_sec);
      h.Set(chart ? PERIOD_CURRENT : tf,an && !chart);
     }
   void              Init(void)
     {
      m_t.Init(m_len);
      m_p.Init(m_len);
      m_m.Init(m_len);
      m_x.Init(m_len);
     }
   void              Platz(const int n)
     {
      m_t.Size(n);
      m_p.Size(n);
      m_m.Size(n);
      m_x.Size(n);
      ArrayResize(m_pl,n,RESERVE);
      ArrayResize(m_mi,n,RESERVE);
     }
   void              Start(void)      { if(an && chart) Init(); }
   void              Size(const int n) { if(an && chart) Platz(n); }
   bool              Laden(const datetime von,const datetime bis)
     {
      if(!h.need)
         return(true);
      if(!h.Load(von,bis,MathMax(600,20*m_len)))
         return(false);
      Init();
      Platz(h.n);
      for(int j=0; j<h.n; j++)
         h.a[j]=(j>0 ? Schritt(j,h.r[j].high,h.r[j].low,h.r[j-1].high,h.r[j-1].low,h.r[j-1].close) : Schritt(j,h.r[j].high,h.r[j].low,NaN,NaN,NaN));
      return(!h.mehr && Aktuell(h));
     }
   double            Calc(const int k)
     {
      if(chart)
         return(k>0 ? Schritt(k,gH[k],gL[k],gH[k-1],gL[k-1],gC[k-1]) : Schritt(k,gH[k],gL[k],NaN,NaN,NaN));
      const datetime t=gT[k]+g_sec;
      const int j=Fertig(h,k);
      if(j<0)
         return(NaN);
      if(j>0 && HtfEnde(h,j)==t)
         return(Schritt(j,MathMax(h.r[j].high,gH[k]),MathMin(h.r[j].low,gL[k]),h.r[j-1].high,h.r[j-1].low,h.r[j-1].close));
      return(h.a[j]);
     }
  };

CFiEma g_f1,g_f2;
CFiAdx g_f5;
bool   g_fEin[10];                     // Filter 1 bis 5 eingeschaltet
int    g_fAkt=0,g_fSoll=0;            // so viele sind an, so viele müssen passen
int    g_fVor=0,g_fNach=0;            // Signale ohne und mit Filter
int    g_f3N=5,g_f4N=5,g_volLen=50;
bool   g_fAn=false,g_fVol=false;      // irgendein Filter an / Volumen wird gebraucht
bool   g_volEcht=false;               // echtes Volumen statt Tick-Volumen
bool   g_emaZeig=false;
int    g_nachN=0;                     // so oft noch nachsehen, ob älterer Verlauf der höheren Zeitebenen dazukommt
ulong  g_nachT=0;
double gV[],aVs[],aRv[];              // Volumen, laufende Summe, Vielfaches des Durchschnitts davor
uchar  aAbs[];                        // Absorptions-Muster: 1 = Docht unten, 2 = Docht oben, 4 = kleine Kerze
uint   aFlt[],aSig0[];                // Filter je Kerze, Signale ohne Filter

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
   if(g_hzPreset || g_hzZeig)
     {
      ArrayResize(aHzL,n,RESERVE);
      ArrayResize(aHzS,n,RESERVE);
      ArrayResize(aHzN,n,RESERVE);
     }
   FilterSize(n);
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
         hAtr.CalcAtr(MathMax(1,g_slAtrLen));
      else
         ok=false;
   if(!g_f1.Laden(a,e))
      ok=false;
   if(!g_f2.Laden(a,e))
      ok=false;
   if(!g_f5.Laden(a,e))
      ok=false;
   if(!g_f7.Laden(a,e))
      ok=false;
   if(!g_f8.Laden(a,e))
      ok=false;
   if(!g_f9.Laden(a,e))
      ok=false;
   if(!g_f10.Laden(a,e))
      ok=false;
   if(!g_ftE.Laden(a,e))
      ok=false;
   if(!g_ftM.Laden(a,e))
      ok=false;
   if(!HzLaden(a,e))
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
   const bool som=(g_sigSomL || g_sigSomS || InpAl7 || InpAl9 || ea);
   g_needFlag=(InpSoFlagShow || InpSoVwapShow || som);
   g_needDia=(InpSoDiaShow || som);
   hWave.Set(InpSoVwapTF,g_needFlag);
   hTf1.Set(InpSoTF1,g_needDia);
   hTf2.Set(InpSoTF2,g_needDia);
   hMacd.Set(InpMacdTF,InpMacdShow);
   hAtr.Set(g_slAtrTF,g_slMode==SLM_ATR);
   g_f1.Set(InpF1Art,InpF1TF,InpF1Len,InpF1Schnell,InpF1Zur);
   g_f2.Set(InpF2Art,InpF2TF,InpF2Len,InpF2Schnell,InpF2Zur);
   g_f5.Set(g_fEin[4],InpF5TF,InpF5Len);
   g_f7.Set(g_fEin[5],InpF7TF,InpF7Schnell,InpF7Langsam,InpF7Signal);
   g_f8.Set(g_fEin[6],InpF8TF,InpF8K,InpF8Glatt,InpF8D);
   g_f9.Set(g_fEin[7],InpF9TF,InpF9Len);
   g_f10.Set(g_fEin[8],InpF10TF,InpF10Len,InpF10Fak);
   g_ftE.Set(g_trend ? FE_STAPEL : FE_AUS,InpTrTF,InpTrSlow,InpTrFast,5);
   g_ftM.Set(g_trend && InpTrMacd,InpTrTF,12,26,9);
   HzSetup();
   g_nachN=(g_f1.h.need || g_f2.h.need || g_f5.h.need || g_f7.h.need || g_f8.h.need || g_f9.h.need || g_f10.h.need || g_ftE.h.need || g_ftM.h.need || g_hzAn[0] || g_hzAn[1] || g_hzAn[2] ? 10 : 0);
   g_nachT=GetTickCount64()+1000;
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

//--- Grundgerüst für Filter, die auf dem Chart oder auf einer höheren Zeitebene Kerze für Kerze rechnen
class CFiReihe
  {
protected:
   int               m_vorher;        // so viele höhere Kerzen vor dem Chart werden mitgeladen
   virtual void      Start0(void)          { }
   virtual void      Platz(const int n)    { }
   //--- eine Kerze: Hoch, Tief, Schluss, dazu Schluss der Kerze davor
   virtual void      Schritt(const int j,const double hi,const double lo,const double c,const double cp) { }
public:
   CHtf              h;
   bool              an,chart;
                     CFiReihe(void) { an=false; chart=true; m_vorher=600; }
   void              SetTf(const bool ein,const ENUM_TIMEFRAMES tf,const int lang)
     {
      an=ein;
      m_vorher=MathMax(600,10*lang);
      chart=(PeriodSeconds(tf)<=g_sec);
      h.Set(chart ? PERIOD_CURRENT : tf,an && !chart);
     }
   void              Start(void)       { if(an && chart) Start0(); }
   void              Size(const int n) { if(an && chart) Platz(n); }
   bool              Laden(const datetime von,const datetime bis)
     {
      if(!h.need)
         return(true);
      if(!h.Load(von,bis,m_vorher))
         return(false);
      Start0();
      Platz(h.n);
      for(int j=0; j<h.n; j++)
         Schritt(j,h.r[j].high,h.r[j].low,h.r[j].close,j>0 ? h.r[j-1].close : NaN);
      return(!h.mehr && Aktuell(h));
     }
   //--- rechnet und liefert die Nummer der Kerze, die zum Schluss der Chart-Kerze k gilt (-1 = keine)
   int               Stelle(const int k)
     {
      if(chart)
        {
         Schritt(k,gH[k],gL[k],gC[k],k>0 ? gC[k-1] : NaN);
         return(k);
        }
      const int j=Fertig(h,k);
      if(j>=0 && HtfEnde(h,j)==gT[k]+g_sec)                // endet zusammen mit der Chart-Kerze: deren Schluss gilt
         Schritt(j,MathMax(h.r[j].high,gH[k]),MathMin(h.r[j].low,gL[k]),gC[k],j>0 ? h.r[j-1].close : NaN);
      return(j);
     }
  };

//--- MACD wie ta.macd: beide Linien und die Signallinie sind EMAs
class CFiMacd : public CFiReihe
  {
   double            m_kf,m_ks,m_kg,m_f[],m_s[],m_g[];
   int               m_ab,m_len;
protected:
   virtual void      Platz(const int n)
     {
      ArrayResize(m_f,n,RESERVE);
      ArrayResize(m_s,n,RESERVE);
      ArrayResize(m_g,n,RESERVE);
     }
   virtual void      Schritt(const int j,const double hi,const double lo,const double c,const double cp)
     {
      m_f[j]=(j>0 ? m_kf*c+(1.0-m_kf)*m_f[j-1] : c);
      m_s[j]=(j>0 ? m_ks*c+(1.0-m_ks)*m_s[j-1] : c);
      const double m=m_f[j]-m_s[j];
      m_g[j]=(j>0 ? m_kg*m+(1.0-m_kg)*m_g[j-1] : m);
     }
public:
   void              Set(const bool ein,const ENUM_TIMEFRAMES tf,const int f,const int s,const int g)
     {
      const int a=MathMax(1,f),b=MathMax(1,s),d=MathMax(1,g);
      m_kf=2.0/(a+1.0);
      m_ks=2.0/(b+1.0);
      m_kg=2.0/(d+1.0);
      m_len=MathMax(a,b);
      m_ab=m_len+d-2;
      SetTf(ein,tf,m_len+d);
     }
   int               Calc(const int k,const ENUM_CB_FMACD art)
     {
      const int j=Stelle(k);
      if(j<(art==FM_NULL ? m_len-1 : m_ab))
         return(0);
      const double m=R9(m_f[j]-m_s[j]),g=R9(m_g[j]);
      const int a=(m>g ? 1 : m<g ? 2 : 0),b=(m>0.0 ? 1 : m<0.0 ? 2 : 0);
      return(art==FM_SIGNAL ? a : art==FM_NULL ? b : a&b);
     }
  };

//--- Stochastik: K geglättet, D = Mittel von K
class CFiSto : public CFiReihe
  {
   double            m_h[],m_l[],m_r[],m_k[],m_d[];
   int               m_n,m_gl,m_dl;
protected:
   virtual void      Platz(const int n)
     {
      ArrayResize(m_h,n,RESERVE);
      ArrayResize(m_l,n,RESERVE);
      ArrayResize(m_r,n,RESERVE);
      ArrayResize(m_k,n,RESERVE);
      ArrayResize(m_d,n,RESERVE);
     }
   virtual void      Schritt(const int j,const double hi,const double lo,const double c,const double cp)
     {
      m_h[j]=hi;
      m_l[j]=lo;
      m_r[j]=NaN;
      if(j>=m_n-1)
        {
         double a=hi,b=lo;
         for(int q=j-m_n+1; q<j; q++)
           {
            a=MathMax(a,m_h[q]);
            b=MathMin(b,m_l[q]);
           }
         m_r[j]=(a>b ? 100.0*(c-b)/(a-b) : 50.0);
        }
      m_k[j]=Mittel(m_r,j,m_gl);
      m_d[j]=Mittel(m_k,j,m_dl);
     }
   double            Mittel(const double &a[],const int j,const int n) const
     {
      if(j<n-1)
         return(NaN);
      double s=0.0;
      for(int q=j-n+1; q<=j; q++)
         s+=a[q];                     // NaN bleibt NaN
      return(s/n);
     }
public:
   void              Set(const bool ein,const ENUM_TIMEFRAMES tf,const int n,const int gl,const int d)
     {
      m_n=MathMax(1,n);
      m_gl=MathMax(1,gl);
      m_dl=MathMax(1,d);
      SetTf(ein,tf,m_n+m_gl+m_dl);
     }
   int               Calc(const int k)
     {
      const int j=Stelle(k);
      if(j<0)
         return(0);
      const double x=R9(m_k[j]),y=R9(m_d[j]);
      const int kd=(x>y ? 1 : x<y ? 2 : 0);
      if(InpF8Art==FT_KD)
         return(kd);
      int e=0;
      for(int q=j; q>j-MathMax(1,InpF8Kerzen) && q>=0; q--)
         e|=(R9(m_k[q])<R9(InpF8Unten) ? 1 : 0)|(R9(m_k[q])>R9(InpF8Oben) ? 2 : 0);
      return(InpF8Art==FT_KREUZ ? e&kd : e);
     }
  };

class CFiRsi : public CFiReihe
  {
   CRsi              m_x;
   double            m_v[];
   int               m_n;
protected:
   virtual void      Start0(void) { m_x.Init(m_n); }
   virtual void      Platz(const int n)
     {
      m_x.Size(n);
      ArrayResize(m_v,n,RESERVE);
     }
   virtual void      Schritt(const int j,const double hi,const double lo,const double c,const double cp) { m_v[j]=m_x.Calc(j,c,cp); }
public:
   void              Set(const bool ein,const ENUM_TIMEFRAMES tf,const int n)
     {
      m_n=MathMax(1,n);
      SetTf(ein,tf,2*m_n);
     }
   int               Calc(const int k)
     {
      const int j=Stelle(k);
      if(j<0 || !Ok(m_v[j]))
         return(0);
      const double x=R9(m_v[j]),u=R9(InpF9Unten),o=R9(InpF9Oben);
      switch(InpF9Art)
        {
         case FI_MITTE:  return(x>50.0 ? 1 : x<50.0 ? 2 : 0);
         case FI_EXTREM: return((x<u ? 1 : 0)|(x>o ? 2 : 0));
         default:        break;
        }
      return((x<o ? 1 : 0)|(x>u ? 2 : 0));
     }
  };

//--- Supertrend wie ta.supertrend
class CFiSuper : public CFiReihe
  {
   CRma              m_a;
   double            m_o[],m_u[];     // obere und untere Grenze
   int               m_d[];           // 1 = aufwärts, -1 = abwärts, 0 = noch unbekannt
   int               m_n;
   double            m_f;
protected:
   virtual void      Start0(void) { m_a.Init(m_n); }
   virtual void      Platz(const int n)
     {
      m_a.Size(n);
      ArrayResize(m_o,n,RESERVE);
      ArrayResize(m_u,n,RESERVE);
      ArrayResize(m_d,n,RESERVE);
     }
   virtual void      Schritt(const int j,const double hi,const double lo,const double c,const double cp)
     {
      const double a=m_a.Calc(j,Ok(cp) ? MathMax(hi-lo,MathMax(MathAbs(hi-cp),MathAbs(lo-cp))) : hi-lo),m=(hi+lo)/2.0;
      m_o[j]=m+m_f*a;
      m_u[j]=m-m_f*a;
      m_d[j]=0;
      if(!Ok(a))
         return;
      if(j<1 || m_d[j-1]==0)
        {
         m_d[j]=-1;
         return;
        }
      if(!(R9(m_u[j])>R9(m_u[j-1]) || R9(cp)<R9(m_u[j-1])))
         m_u[j]=m_u[j-1];
      if(!(R9(m_o[j])<R9(m_o[j-1]) || R9(cp)>R9(m_o[j-1])))
         m_o[j]=m_o[j-1];
      m_d[j]=(m_d[j-1]<0 ? (R9(c)>R9(m_o[j]) ? 1 : -1) : (R9(c)<R9(m_u[j]) ? -1 : 1));
     }
public:
   void              Set(const bool ein,const ENUM_TIMEFRAMES tf,const int n,const double f)
     {
      m_n=MathMax(1,n);
      m_f=MathMax(0.0,f);
      SetTf(ein,tf,20*m_n);
     }
   int               Calc(const int k)
     {
      const int j=Stelle(k);
      return(j<0 ? 0 : m_d[j]>0 ? 1 : m_d[j]<0 ? 2 : 0);
     }
  };

CFiMacd  g_f7,g_ftM;                  // Filter 7, MACD des Presets Tagestrend
CFiSto   g_f8;
CFiRsi   g_f9;
CFiSuper g_f10;
CFiEma   g_ftE;                       // EMA 50/200 vom Tageschart (Preset Tagestrend)
int  Schub(const int f) { return(f<5 ? 2*f : 2*f+4); }   // Filter 1-5: Bits 0-9, Filter 7-11: Bits 14-23

//+------------------------------------------------------------------+
//| Filter 11: Sweeps, Fair Value Gaps und Inverse FVGs              |
//+------------------------------------------------------------------+
// Sweep:       Docht unter das letzte bestätigte Tief, Schluss wieder darüber (Long), am Hoch umgekehrt (Short).
// FVG:         Lücke zwischen Kerze 1 und Kerze 3. Sie hält, wenn der Kurs hineinläuft und wieder außerhalb schließt.
// Inverse FVG: Eine Kerze schließt auf der anderen Seite der Lücke. Danach gilt sie für die Gegenrichtung.
#define FX_NIE -1000000000
struct SGap
  {
   double            o,u;             // Oberkante, Unterkante
   int               dir,k;
  };
struct SFx
  {
   int               s[2],w[2],v[2],cw[2],cv[2];    // letzte Kerze mit Sweep, FVG hält, Inverse FVG, Sweep->FVG, Sweep->Inverse (0 = Long, 1 = Short)
   double            ph,pl;           // letztes bestätigtes Hoch und Tief
   double            vh,vl,th,tl;     // Hoch und Tief von gestern und heute
   int               tag;
  };
SGap g_gap[];
int  g_gapN=0;
SFx  aFx[];

int SweepBar(const int k)
  {
   SFx z;
   if(k>0)
      z=aFx[k-1];
   else
     {
      for(int d=0; d<2; d++)
         z.s[d]=z.w[d]=z.v[d]=z.cw[d]=z.cv[d]=FX_NIE;
      z.ph=z.pl=z.vh=z.vl=z.th=z.tl=NaN;
      z.tag=-1;
     }
   const bool fest=(k<g_n-1);         // die laufende Kerze ändert an der Liste der Lücken nichts
   const double hi=R9(gH[k]),lo=R9(gL[k]),cl=R9(gC[k]);
//--- Hoch/Tief: links nichts höher, rechts alles tiefer
   const int c=k-g_fxSwing;
   if(c>=g_fxSwing)
     {
      bool oh=true,ot=true;
      for(int q=1; q<=g_fxSwing && (oh || ot); q++)
        {
         if(gH[c-q]>gH[c] || gH[c+q]>=gH[c])
            oh=false;
         if(gL[c-q]<gL[c] || gL[c+q]<=gL[c])
            ot=false;
        }
      if(oh)
         z.ph=gH[c];
      if(ot)
         z.pl=gL[c];
     }
   const int tag=(int)((long)gT[k]/86400);
   if(tag!=z.tag)
     {
      z.vh=z.th;
      z.vl=z.tl;
      z.th=gH[k];
      z.tl=gL[k];
      z.tag=tag;
     }
   else
     {
      z.th=MathMax(z.th,gH[k]);
      z.tl=MathMin(z.tl,gL[k]);
     }
   const bool sw=(g_fxQuelle!=FQ_TAG),vt=(g_fxQuelle!=FQ_SWING);
   if((sw && lo<R9(z.pl) && cl>R9(z.pl)) || (vt && lo<R9(z.vl) && cl>R9(z.vl)))
      z.s[0]=k;
   if((sw && hi>R9(z.ph) && cl<R9(z.ph)) || (vt && hi>R9(z.vh) && cl<R9(z.vh)))
      z.s[1]=k;
//--- bestehende Lücken
   bool inv[2]={false,false},halt[2]={false,false};
   int  geb[2]={FX_NIE,FX_NIE},m=0;
   for(int j=0; j<g_gapN; j++)
     {
      if(k-g_gap[j].k>g_fxAlter)
         continue;
      const bool   lg=(g_gap[j].dir>0);
      const double o=R9(g_gap[j].o),u=R9(g_gap[j].u);
      if(lg ? cl<u : cl>o)
        {
         inv[lg ? 1 : 0]=true;
         if(fest)
            continue;
        }
      else
         if(lg ? (lo<=o && cl>o) : (hi>=u && cl<u))
           {
            halt[lg ? 0 : 1]=true;
            geb[lg ? 0 : 1]=MathMax(geb[lg ? 0 : 1],g_gap[j].k);
           }
      if(fest)
         g_gap[m++]=g_gap[j];
     }
   if(fest)
     {
      g_gapN=m;
      //--- neue Lücke zwischen dieser Kerze und der vorletzten
      if(k>=2 && Ok(aAtr[k]))
        {
         const double g=R9(g_fxMin*aAtr[k]);
         const int    d=(R9(gL[k]-gH[k-2])>g ? 1 : R9(gL[k-2]-gH[k])>g ? -1 : 0);
         if(d!=0)
           {
            if(ArraySize(g_gap)<=g_gapN)
               ArrayResize(g_gap,g_gapN+256);
            g_gap[g_gapN].o=(d>0 ? gL[k] : gL[k-2]);
            g_gap[g_gapN].u=(d>0 ? gH[k-2] : gH[k]);
            g_gap[g_gapN].dir=d;
            g_gap[g_gapN].k=k;
            g_gapN++;
           }
        }
     }
   int r=0;
   for(int d=0; d<2; d++)
     {
      if(inv[d])
        {
         z.v[d]=k;
         if(k-z.s[d]<=g_fxAbst)
            z.cv[d]=k;
        }
      if(halt[d])
        {
         z.w[d]=k;
         if(k-z.s[d]<=g_fxAbst && geb[d]>=z.s[d])          // die Lücke entstand beim Sweep oder danach
            z.cw[d]=k;
        }
      int e=FX_NIE;
      switch(g_fxArt)
        {
         case FX_SWEEP:  e=z.s[d];  break;
         case FX_FVG:    e=z.w[d];  break;
         case FX_IFVG:   e=z.v[d];  break;
         case FX_SWFVG:  e=z.cw[d]; break;
         case FX_SWIFVG: e=z.cv[d]; break;
         default:        e=MathMax(z.cw[d],z.cv[d]); break;
        }
      if(k-e<g_fxKerzen)
         r|=1<<d;
     }
   aFx[k]=z;
   return(r);
  }

string SweepName(void)
  {
   switch(g_fxArt)
     {
      case FX_SWEEP:  return("Sweep");
      case FX_FVG:    return("FVG hält");
      case FX_IFVG:   return("Inverse FVG");
      case FX_SWFVG:  return("Sweep + FVG");
      case FX_SWIFVG: return("Sweep + Inverse FVG");
      default:        break;
     }
   return("Sweep + FVG/Inverse FVG");
  }

//+------------------------------------------------------------------+
//| Filter: passt die Kerze zu Long, passt sie zu Short?             |
//+------------------------------------------------------------------+
void FilterInit(void)
  {
   g_fEin[0]=(InpF1Art!=FE_AUS);
   g_fEin[1]=(InpF2Art!=FE_AUS);
   g_fEin[2]=(InpF3Art!=FW_AUS);
   g_fEin[3]=(InpF4Art!=FW_AUS);
   g_fEin[4]=(InpF5Art!=FA_AUS);
   g_fEin[5]=(InpF7Art!=FM_AUS);
   g_fEin[6]=(InpF8Art!=FT_AUS);
   g_fEin[7]=(InpF9Art!=FI_AUS);
   g_fEin[8]=InpF10An;
   g_fEin[9]=(g_fxArt!=FX_AUS);
   g_fAkt=0;
   for(int j=0; j<10; j++)
      if(g_fEin[j])
         g_fAkt++;
   g_fSoll=(InpFPunkte<=0 ? g_fAkt : MathMin(InpFPunkte,g_fAkt));
   g_fAn=(g_fAkt>0 || InpF6Pct>0.0 || g_trend || g_vsArt!=VS_AUS);
   g_fVol=(g_fEin[2] || g_fEin[3]);
   g_f3N=MathMax(1,InpF3Kerzen);
   g_f4N=MathMax(1,InpF4Kerzen);
   g_volLen=MathMax(1,InpFVolLen);
   g_emaZeig=(InpFLinien && (g_fEin[0] || g_fEin[1]));
  }

void FilterReset(void)
  {
   g_f5.Start();
   g_f7.Start();
   g_f8.Start();
   g_f9.Start();
   g_f10.Start();
   g_ftM.Start();
   SerieReset();
   g_fVor=0;
   g_fNach=0;
  }

//--- Volumen-Quelle wählen und die EMAs über die Kerzen vor dem ausgewerteten Bereich laufen lassen
void FilterVorlauf(const double &c[],const long &echt[],const int n)
  {
   int da=0;
   if(g_fVol && InpFVolArt==FV_AUTO)
      for(int j=g_off; j<n; j++)
         if(echt[j]>0)
            da++;
   g_volEcht=(da*2>n-g_off);          // echtes Volumen nur, wenn es mindestens jede zweite Kerze hat
   g_f1.Vorlauf(c,g_off);
   g_f2.Vorlauf(c,g_off);
   g_ftE.Vorlauf(c,g_off);
  }

void FilterSize(const int n)
  {
   ArrayResize(aFlt,n,RESERVE);
   ArrayResize(aSig0,n,RESERVE);
   g_f1.Size(n);
   g_f2.Size(n);
   g_f5.Size(n);
   g_f7.Size(n);
   g_f8.Size(n);
   g_f9.Size(n);
   g_f10.Size(n);
   g_ftE.Size(n);
   g_ftM.Size(n);
   if(g_fEin[9])
      ArrayResize(aFx,n,RESERVE);
   if(g_vsRech)
      ArrayResize(aSig1,n,RESERVE);
   if(!g_fVol)
      return;
   ArrayResize(gV,n,RESERVE);
   ArrayResize(aVs,n,RESERVE);
   ArrayResize(aRv,n,RESERVE);
   ArrayResize(aAbs,n,RESERVE);
  }

//--- Volumen der Kerze im Verhältnis zum Durchschnitt der Kerzen davor, dazu die Absorptions-Muster
void FilterVol(const int k)
  {
   aVs[k]=(k>0 ? aVs[k-1] : 0.0)+gV[k];
   const double m=(k>=g_volLen ? (aVs[k-1]-(k>g_volLen ? aVs[k-1-g_volLen] : 0.0))/g_volLen : 0.0);
   aRv[k]=(m>0.0 ? gV[k]/m : NaN);
   aAbs[k]=0;
   if(!(R9(aRv[k])>=R9(InpF4Fak)))
      return;
   const double rg=gH[k]-gL[k];
   uchar b=0;
   if(rg>0.0)
     {
      const double soll=R9(InpF4Docht/100.0),mitte=(gH[k]+gL[k])/2.0;
      if(R9((MathMin(gO[k],gC[k])-gL[k])/rg)>=soll && R9(gC[k])>R9(mitte))
         b|=1;
      if(R9((gH[k]-MathMax(gO[k],gC[k]))/rg)>=soll && R9(gC[k])<R9(mitte))
         b|=2;
     }
   if(R9(rg)<=R9(InpF4Klein*aAtr[k]))
      b|=4;
   aAbs[k]=b;
  }

//--- ist das Volumen der letzten n Kerzen bekannt?
bool FilterDa(const int k,const int n)
  {
   if(k-n+1<0)
      return(false);
   for(int j=k; j>k-n; j--)
      if(!Ok(aRv[j]))
         return(false);
   return(true);
  }

uint FilterBar(const int k)
  {
   if(!g_fAn)
      return(F_OL|F_OS);
   if(g_fVol)
      FilterVol(k);
   uint b=0;
   int  pl=0,ps=0;
   for(int f=0; f<10; f++)
     {
      if(!g_fEin[f])
         continue;
      int r=0;
      switch(f)
        {
         case 0:
            r=g_f1.Calc(k);
            break;
         case 1:
            r=g_f2.Calc(k);
            break;
         case 2:
            if(FilterDa(k,g_f3N))
              {
               bool sp=false;
               for(int j=k; j>k-g_f3N; j--)
                  if(R9(aRv[j])>=R9(InpF3Fak))
                     sp=true;
               r=(sp==(InpF3Art==FW_NUR) ? 3 : 0);
              }
            break;
         case 3:
            if(FilterDa(k,g_f4N))
              {
               uint da=0;
               for(int j=k; j>k-g_f4N; j--)
                  da|=aAbs[j];
               const uint ml=(InpF4Muster==FB_DOCHT ? 1 : InpF4Muster==FB_KLEIN ? 4 : 5),ms=(InpF4Muster==FB_DOCHT ? 2 : InpF4Muster==FB_KLEIN ? 4 : 6);
               const bool nur=(InpF4Art==FW_NUR);
               r=(((da&ml)!=0)==nur ? 1 : 0)|(((da&ms)!=0)==nur ? 2 : 0);
              }
            break;
         case 5:
            r=g_f7.Calc(k,InpF7Art);
            break;
         case 6:
            r=g_f8.Calc(k);
            break;
         case 7:
            r=g_f9.Calc(k);
            break;
         case 8:
            r=g_f10.Calc(k);
            break;
         case 9:
            r=SweepBar(k);
            break;
         default:
           {
            const double x=R9(g_f5.Calc(k)),g=R9(InpF5Grenze);
            r=((InpF5Art==FA_UNTER ? x<g : x>g) ? 3 : 0);
           }
         break;
        }
      b|=((uint)r)<<Schub(f);
      if((r&1)!=0)
         pl++;
      if((r&2)!=0)
         ps++;
     }
   int tr=3;                          // Preset Tagestrend: muss immer passen
   if(g_trend)
     {
      tr=g_ftE.Calc(k);
      if(InpTrMacd)
         tr&=g_ftM.Calc(k,FM_NULL);
     }
   if(g_trend)
      b|=((tr&1)!=0 ? F_TL : 0)|((tr&2)!=0 ? F_TS : 0);
   return(b|(pl>=g_fSoll && (tr&1)!=0 ? F_OL : 0)|(ps>=g_fSoll && (tr&2)!=0 ? F_OS : 0));
  }

//--- Filter 6: Liegt der Stop-Loss weit genug weg? Gerechnet mit dem Schluss der Signalkerze, denn der Einstieg kommt erst danach.
//    Bei "Länge der Einstiegskerze" steht der Stop dann noch nicht fest, deshalb zählt dort die Länge der Signalkerze.
bool StopWeit(const int k,const uint s,const bool b)
  {
   const bool nurL=((s&(S_BUYD|S_GOLD))!=0 && (s&(S_BUYS|S_BUYB|S_SOML))==0);
   const bool nurS=((s&S_SELD)!=0 && (s&(S_SELS|S_SELB|S_SOMS))==0);
   const int  fr=(InpDivFr==FR_SIG ? 1 : 2);
   const int  zur=(b ? (nurL ? ((s&S_GOLD)!=0 ? 2 : (s&S_SUL)!=0 ? 0 : fr) : 0) : (nurS ? ((s&S_SUS)!=0 ? 0 : fr) : 0));
   const int  sk=k-zur;
   double roh=NaN;
   switch(g_slMode)
     {
      case SLM_SWING:
         if(b)
            roh=gC[k]-(LowestAt(gL,k,g_slLen)-InpSlAtrBuf*aAtr[k]);
         else
            roh=(HighestAt(gH,k,g_slLen)+InpSlAtrBuf*aAtr[k])-gC[k];
         break;
      case SLM_SIG:
         if(sk>=0)
            roh=(b ? gC[k]-gL[sk] : gH[sk]-gC[k])*g_slMult;
         break;
      case SLM_SLEN:
         if(sk>=0)
            roh=(gH[sk]-gL[sk])*g_slMult;
         break;
      case SLM_ELEN:
         roh=(gH[k]-gL[k])*g_slMult;
         break;
      case SLM_ATR:
        {
         const int j=(hAtr.n>0 ? hAtr.Closed(k<g_n-1 ? gT[k]+g_sec : gT[k]) : -1);
         if(j>=0)
            roh=hAtr.a[j]*g_slMult;
        }
      break;
     }
   roh=HzStop(k,b,gC[k],roh);
   const double p=MathAbs(gC[k]);
   if(InpSlMinPct>0.0)
      roh=MathMax(Ok(roh) ? roh : 0.0,p*InpSlMinPct/100.0);
   return(p>0.0 && R9(roh/p*100.0)>=R9(InpF6Pct));
  }

//--- gewählte Signale: r = was an der Kerze anschlägt, v1 und v2 = Auswahl an den beiden Kerzen davor
uint Auswahl(const uint r,const bool lOk,const bool sOk,const uint v1,const uint v2)
  {
   const bool supL=(lOk && g_sigBuyDiv && (r&S_SUPL)!=0),supS=(sOk && g_sigSelDiv && (r&S_SUPS)!=0);
   const bool suL=(InpDivSu==SU_SIG && supL),suS=(InpDivSu==SU_SIG && supS);
   const bool frSig=(InpDivFr==FR_SIG);
   const bool divL=(frSig ? ((r&S_EARL)!=0 && (v1&S_SUL)==0) : ((r&S_BUYD)!=0 && (v2&S_SUL)==0));
   const bool divS=(frSig ? ((r&S_EARS)!=0 && (v1&S_SUS)==0) : ((r&S_SELD)!=0 && (v2&S_SUS)==0));
   uint s=S_ALLE;
   if(lOk && g_sigBuySmall && (r&S_BUYS)!=0)
      s|=S_BUYS;
   if(lOk && g_sigBuyBig && (r&S_BUYB)!=0)
      s|=S_BUYB;
   if(lOk && g_sigBuyDiv && (suL || divL))
      s|=S_BUYD;
   if(lOk && g_sigGold && (r&S_GOLD)!=0)
      s|=S_GOLD;
   if(lOk && g_sigSomL && (r&S_SOML)!=0)
      s|=S_SOML;
   if(sOk && g_sigSelSmall && (r&S_SELS)!=0)
      s|=S_SELS;
   if(sOk && g_sigSelBig && (r&S_SELB)!=0)
      s|=S_SELB;
   if(sOk && g_sigSelDiv && (suS || divS))
      s|=S_SELD;
   if(sOk && g_sigSomS && (r&S_SOMS)!=0)
      s|=S_SOMS;
   if(suL)
      s|=S_SUL;
   if(suS)
      s|=S_SUS;
   if(supL)
      s|=S_SUPL;
   if(supS)
      s|=S_SUPS;
   if(lOk && g_sigBuyDiv && (r&S_EARL)!=0)
      s|=S_EARL;
   if(sOk && g_sigSelDiv && (r&S_EARS)!=0)
      s|=S_EARS;
   if((InpDivFr==FR_WARN && (s&S_EARL)!=0) || (InpDivSu==SU_WARN && supL))
      s|=S_WARL;
   if((InpDivFr==FR_WARN && (s&S_EARS)!=0) || (InpDivSu==SU_WARN && supS))
      s|=S_WARS;
   return(s);
  }

//--- zählt, wie viele Signale die Filter durchlassen (nur geschlossene Kerzen)
void FilterZahl(const int k)
  {
   if(!g_fAn)
      return;
   const uint v=aSig0[k],s=aSig[k];
   if(((v&S_LONG)!=0)!=((v&S_SHORT)!=0))
      g_fVor++;
   if(((s&S_LONG)!=0)!=((s&S_SHORT)!=0))
      g_fNach++;
  }

string EmaName(const CFiEma &f)
  {
   const string z=(f.chart ? " Chart" : " "+TfName(f.h.tf));
   if(f.art==FE_STAPEL)
      return("EMA"+IntegerToString(f.fast)+"/"+IntegerToString(f.len)+z);
   return("EMA"+IntegerToString(f.len)+z+(f.art==FE_RICHTUNG ? " Richtung" : f.art==FE_BEIDES ? " Kurs+Richtung" : ""));
  }

string FilterName(const int f)
  {
   switch(f)
     {
      case 0:  return(EmaName(g_f1));
      case 1:  return(EmaName(g_f2));
      case 2:  return((InpF3Art==FW_NUR ? "Volumen-Spitze " : "keine Volumen-Spitze ")+Zahl(InpF3Fak,4)+"x");
      case 3:  return(InpF4Art==FW_NUR ? "Absorption" : "keine Absorption");
      case 5:  return("MACD"+(g_f7.chart ? "" : " "+TfName(g_f7.h.tf))+(InpF7Art==FM_SIGNAL ? " Signallinie" : InpF7Art==FM_NULL ? " Nulllinie" : " Signal+Null"));
      case 6:  return("Stoch"+(g_f8.chart ? "" : " "+TfName(g_f8.h.tf))+(InpF8Art==FT_KD ? " K/D" : " "+Zahl(InpF8Unten,2)+"/"+Zahl(InpF8Oben,2)+(InpF8Art==FT_KREUZ ? " Kreuz" : "")));
      case 7:  return("RSI"+(g_f9.chart ? "" : " "+TfName(g_f9.h.tf))+(InpF9Art==FI_MITTE ? " 50" : (InpF9Art==FI_NICHT ? " nicht " : " ")+Zahl(InpF9Unten,2)+"/"+Zahl(InpF9Oben,2)));
      case 8:  return("Supertrend"+(g_f10.chart ? "" : " "+TfName(g_f10.h.tf)));
      case 9:  return(SweepName());
      default: break;
     }
   return("ADX"+(g_f5.chart ? "" : " "+TfName(g_f5.h.tf))+(InpF5Art==FA_UNTER ? " < " : " > ")+Zahl(InpF5Grenze,4));
  }

//--- was sagen die Filter an der Kerze k? (für Tooltips und Alarme)
string FilterGrund(const int k,const bool lang)
  {
   if(!g_fAn || k<0 || k>=g_n)
      return("");
   const uint f=aFlt[k];
   string t="";
   for(int j=0; j<10; j++)
      if(g_fEin[j])
         t=Join(t,FilterName(j)+": "+((f&((uint)(lang ? 1 : 2)<<Schub(j)))!=0 ? "ja" : "nein"));
   if(g_trend)
      t=Join(t,TrendName()+": "+((f&(lang ? F_TL : F_TS))!=0 ? "ja" : "nein"));
   if((f&(lang ? F_VL : F_VS))!=0)
      t=Join(t,g_vsN==1 ? "noch kein Verlust" : "noch keine "+IntegerToString(g_vsN)+" Verluste in Folge");
   if((f&(lang ? F_XL : F_XS))!=0)
      t=Join(t,"Stop zu nah");
   return(t=="" ? "" : "Filter "+t);
  }

//--- lange Aufzählung an den Kommas umbrechen, damit das Dashboard nicht breiter wird
string Umbruch(const string t,const int breite)
  {
   string w[],z="",aus="";
   const int n=StringSplit(t,',',w);
   for(int j=0; j<n; j++)
     {
      string x=w[j]+(j<n-1 ? "," : "");
      if(z!="" && StringLen(z)+StringLen(x)>breite)
        {
         aus+=z+"\n";
         z="";
         StringTrimLeft(x);
        }
      z+=x;
     }
   return(aus+z);
  }

string TrendName(void) { return("Trend "+TfName(InpTrTF)+" (EMA "+IntegerToString(g_ftE.fast)+"/"+IntegerToString(g_ftE.len)+(InpTrMacd ? " + MACD" : "")+")"); }

//--- Zeilen für das Dashboard: welche Filter, und was sie bewirken
string FilterText(void)
  {
   string t="";
   for(int j=0; j<10; j++)
      if(g_fEin[j])
         t=Join(t,FilterName(j));
   if(g_fSoll<g_fAkt)
      t+=" (mindestens "+IntegerToString(g_fSoll)+" von "+IntegerToString(g_fAkt)+")";
   if(g_trend)
      t=Join(t,TrendName());
   if(g_vsArt!=VS_AUS)
      t=Join(t,"erst nach "+IntegerToString(g_vsN)+(g_vsN==1 ? " Verlust" : " Verlusten")+(g_vsArt==VS_ZUS ? " (BUY+SELL zusammen)" : " (BUY/SELL getrennt)"));
   if(InpF6Pct>0.0)
      t=Join(t,"Stop ab "+Zahl(InpF6Pct,4)+" %");
   string f="";                       // zu wenig Verlauf: dann passt der Filter nie
   if(g_htfWait)
      f="Daten werden geladen ...";
   else
      for(int j=0; j<2 && f==""; j++)
         if(g_fEin[j] && !Ok(j==0 ? g_f1.v[g_n-2] : g_f2.v[g_n-2]))
            f="zu wenig Verlauf für "+FilterName(j);
   if(f=="" && g_trend && !Ok(g_ftE.v[g_n-2]))
      f="zu wenig Verlauf für den Trend "+TfName(InpTrTF);
   const uint a=aFlt[g_n-2]&(F_OL|F_OS);                                   // letzte geschlossene Kerze
   if(f=="")
      f="zurzeit "+(a==(F_OL|F_OS) ? "Long und Short" : a==F_OL ? "nur Long" : a==F_OS ? "nur Short" : "kein Signal")+" erlaubt";
   return(Umbruch("Filter: "+t,66)+"\n"+IntegerToString(g_fNach)+" von "+IntegerToString(g_fVor)+" Signalen bleiben | "+f);
  }

//+------------------------------------------------------------------+
//| SMC Lite rechnen: Zonen, BOS, HH/LH/HL/LL und ZigZag             |
//+------------------------------------------------------------------+
// Rechnet wie SMCLite_v1. Zusätzlich merkt sich jede Zone, wann sie angelaufen und zuletzt berührt wurde.
struct SZone
  {
   bool              an;
   double            top,bottom,poi;
   int               links;           // Kerze des Hochs oder Tiefs
   int               touch;           // letzte Kerze, die die Zone berührt hat
   int               anlauf;          // Kerze, an der der Kurs sie von außen erreicht hat (-1 = noch nie)
   int               zahl;            // so oft wurde sie angelaufen
   bool              weg;             // der Kurs war seit der letzten Berührung von der Zone weg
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
int  g_swing=10,g_zonen=20,g_kerzen=5,g_erstMax=20,g_erstAb=1;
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
   z[0].anlauf=-1;
   z[0].zahl=0;
   z[0].weg=false;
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
           {
            if(z[j].weg && (z[j].anlauf<0 || i-z[j].touch>g_erstMax))
              {
               z[j].anlauf=i;         // Kurs kommt neu an die Zone; kurze Pausen dazwischen zählen zum selben Anlaufen
               z[j].zahl++;
              }
            z[j].weg=false;
            z[j].touch=i;
           }
         else
            z[j].weg=true;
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

//+------------------------------------------------------------------+
//| Preset "Zone vom großen Chart": Zonen höherer Zeitebenen         |
//+------------------------------------------------------------------+
struct SHzZone
  {
   bool              an;
   double            top,bottom,poi;
   datetime          t;               // Kerze des Hochs oder Tiefs
   int               touch;           // Chart-Kerze der letzten Berührung
   int               rej;             // Chart-Kerze der letzten Ablehnung (-1 = keine)
   int               zahl;            // so oft wurde die Zone von außen angelaufen
   bool              weg;             // der Kurs war seit der letzten Berührung von der Zone weg
  };
struct SHz
  {
   int               j;               // letzte verarbeitete große Kerze
   double            atr,trSum;
   int               trN;
   SHzZone           sup[SMC_ZONEN],dem[SMC_ZONEN];      // 0 = neueste
  };
CHtf   hHz[3];
SHz    g_hz[3],g_hzV[3];              // Stand nach der letzten geschlossenen Kerze / samt laufender Kerze
int    g_hzMx[3];                     // so viele Chart-Kerzen gilt eine Ablehnung
bool   g_hzAn[3];
bool   g_hzPreset=false,g_hzZeig=false;
double aHzL[],aHzS[];                 // Stop hinter der Zone, die an der Kerze gilt (leer = keine)
int    aHzN[];                        // dazu: Zeitebene und Alter für den Tooltip (Long Bits 0-15, Short 16-31)

void HzSetup(void)
  {
   const ENUM_HZ_TF w[3]={InpHzTF1,InpHzTF2,InpHzTF3};
   g_hzPreset=(g_regel==SMC_HTF);
   g_hzZeig=(g_draw && (InpHzZeig==HZZ_IMMER || (InpHzZeig==HZZ_PRESET && g_hzPreset)));
   for(int s=0; s<3; s++)
     {
      ENUM_TIMEFRAMES tf=PERIOD_CURRENT;
      switch(w[s])
        {
         case HZT_M5:  tf=PERIOD_M5;  break;
         case HZT_M15: tf=PERIOD_M15; break;
         case HZT_M30: tf=PERIOD_M30; break;
         case HZT_H1:  tf=PERIOD_H1;  break;
         case HZT_H2:  tf=PERIOD_H2;  break;
         case HZT_H4:  tf=PERIOD_H4;  break;
         case HZT_H8:  tf=PERIOD_H8;  break;
         case HZT_H12: tf=PERIOD_H12; break;
         case HZT_D1:  tf=PERIOD_D1;  break;
         case HZT_W1:  tf=PERIOD_W1;  break;
         default:      break;
        }
      g_hzAn[s]=((g_hzPreset || g_hzZeig) && w[s]!=HZT_AUS && PeriodSeconds(tf)>g_sec);
      for(int q=0; q<s; q++)
         if(g_hzAn[q] && hHz[q].tf==tf)
            g_hzAn[s]=false;          // doppelt gewählt
      hHz[s].Set(tf,g_hzAn[s]);
      g_hzMx[s]=(g_hzAn[s] ? (int)MathMin(1000000,(long)MathMax(0,MathMin(10000,InpHzMax))*hHz[s].sec/g_sec) : 0);
     }
  }

bool HzLaden(const datetime a,const datetime e)
  {
   bool ok=true;
   for(int s=0; s<3; s++)
      if(g_hzAn[s] && (!hHz[s].Load(a,e) || hHz[s].mehr || !Aktuell(hHz[s])))
         ok=false;
   return(ok);
  }

void HzReset(void)
  {
   for(int s=0; s<3; s++)
     {
      ZeroMemory(g_hz[s]);
      g_hz[s].j=-1;
      g_hzV[s]=g_hz[s];
     }
  }

//--- neue Zone, sofern im Umkreis von 2 ATR keine gleichartige liegt (Regel wie SMC Lite)
void HzNeu(SHzZone &z[],const int typ,const double wert,const double atr,const datetime t)
  {
   const double b=atr*(g_hoehe/10.0),top=(typ==1 ? wert : wert+b),bottom=(typ==1 ? wert-b : wert),poi=(top+bottom)/2.0;
   const bool   da=(atr>0.0);
   if(da)
      for(int j=0; j<g_zonen; j++)
         if(z[j].an && poi>=z[j].poi-atr*2.0 && poi<=z[j].poi+atr*2.0)
            return;
   for(int j=g_zonen-1; j>0; j--)
      z[j]=z[j-1];
   z[0].an=da;
   z[0].top=top;
   z[0].bottom=bottom;
   z[0].poi=poi;
   z[0].t=t;
   z[0].touch=-1000000;
   z[0].rej=-1;
   z[0].zahl=0;
   z[0].weg=false;
  }

//--- Berührung und Ablehnung durch eine Kerze (große oder Chart-Kerze). k = Chart-Kerze, an der sie schließt
void HzKerze(SHzZone &z,const int typ,const double hi,const double lo,const double cl,const int k,const int mx)
  {
   if(typ==1 ? hi<z.bottom : lo>z.top)
     {
      z.weg=true;
      return;
     }
   if(z.weg && (z.zahl==0 || k-z.touch>mx))
      z.zahl++;                       // neu angelaufen; kurze Pausen dazwischen zählen zum selben Anlaufen
   z.weg=false;
   z.touch=k;
   if(z.zahl>0 && (typ==1 ? cl<z.bottom : cl>z.top))
      z.rej=k;
  }

//--- eine fertige große Kerze: ATR, neue Zonen, Brüche
void HzGross(SHz &s,const CHtf &h,const int i,const int k,const int mx)
  {
   double tr=h.r[i].high-h.r[i].low;
   if(i>0)
      tr=MathMax(tr,MathMax(MathAbs(h.r[i].high-h.r[i-1].close),MathAbs(h.r[i].low-h.r[i-1].close)));
   if(s.trN<SMC_ATR)
     {
      s.trN++;
      s.trSum+=tr;
      if(s.trN==SMC_ATR)
         s.atr=s.trSum/SMC_ATR;
     }
   else
      s.atr=(s.atr*(SMC_ATR-1)+tr)/SMC_ATR;
   const int c=i-g_swing;
   if(c>=g_swing)
     {
      const double hi=h.r[c].high,lo=h.r[c].low;
      bool ph=true,pl=true;
      for(int j=1; j<=g_swing && (ph || pl); j++)
        {
         if(h.r[c-j].high>hi || h.r[c+j].high>=hi)
            ph=false;
         if(h.r[c-j].low<lo || h.r[c+j].low<=lo)
            pl=false;
        }
      if(ph)
         HzNeu(s.sup,1,hi,s.atr,h.r[c].time);
      else
         if(pl)
            HzNeu(s.dem,-1,lo,s.atr,h.r[c].time);
     }
   const double cl=h.r[i].close;
   for(int j=0; j<g_zonen; j++)
     {
      if(s.sup[j].an)
        {
         if(cl>=s.sup[j].top)
            s.sup[j].an=false;
         else
            if(InpHzArt==HZA_GROSS)
               HzKerze(s.sup[j],1,h.r[i].high,h.r[i].low,cl,k,mx);
        }
      if(s.dem[j].an)
        {
         if(cl<=s.dem[j].bottom)
            s.dem[j].an=false;
         else
            if(InpHzArt==HZA_GROSS)
               HzKerze(s.dem[j],-1,h.r[i].high,h.r[i].low,cl,k,mx);
        }
     }
   s.j=i;
  }

//--- wartet die Zone gerade auf ein Signal? (ohne den Schluss der Signalkerze)
bool HzGilt(const SHzZone &z,const int k,const int mx)
  {
   return(z.an && z.rej>=0 && k-z.rej<=mx && !(InpHzFrisch && z.zahl>1));
  }

//--- alle Zeitebenen an der Chart-Kerze k; Ergebnis: 1 = Long passt, 2 = Short passt
uint HzBar(const int k)
  {
   uint   m=0;
   double sl=NaN,ss=NaN;
   int    rl=-1,rs=-1,nl=0,ns=0;
   const bool live=(k>=g_n-1);
   for(int s=0; s<3; s++)
     {
      if(!g_hzAn[s] || hHz[s].n<1)
         continue;
      const int f=Fertig(hHz[s],k);
      if(live)
        {
         g_hzV[s]=g_hz[s];
         if(f>=0 && HtfEnde(hHz[s],f)>gT[k])
           {
            //--- die laufende Chart-Kerze ist die letzte dieser großen Kerze: aktuelle Kurse einsetzen
            hHz[s].r[f].high=MathMax(hHz[s].r[f].high,gH[k]);
            hHz[s].r[f].low=MathMin(hHz[s].r[f].low,gL[k]);
            hHz[s].r[f].close=gC[k];
           }
         m|=HzEbene(g_hzV[s],s,k,f,sl,ss,rl,rs,nl,ns);
        }
      else
         m|=HzEbene(g_hz[s],s,k,f,sl,ss,rl,rs,nl,ns);
     }
   aHzL[k]=sl;
   aHzS[k]=ss;
   aHzN[k]=((m&1)!=0 ? (nl<<13)|MathMin(8191,k-rl) : 0)|((m&2)!=0 ? ((ns<<13)|MathMin(8191,k-rs))<<16 : 0);
   return(m);
  }

uint HzEbene(SHz &z,const int s,const int k,const int f,double &sl,double &ss,int &rl,int &rs,int &nl,int &ns)
  {
   const int mx=g_hzMx[s];
   uint m=0;
   while(z.j<f)
      HzGross(z,hHz[s],z.j+1,k,mx);
   const double cl=gC[k];
   for(int j=0; j<g_zonen; j++)
     {
      if(z.sup[j].an)
        {
         if(InpHzArt==HZA_KLEIN)
            HzKerze(z.sup[j],1,gH[k],gL[k],cl,k,mx);
         if(cl>=z.sup[j].top)
            z.sup[j].rej=-1;          // Schluss jenseits der Zone: die Ablehnung ist hinfällig
         if(cl<z.sup[j].bottom && HzGilt(z.sup[j],k,mx))
           {
            const double x=z.sup[j].top+InpHzPuf/100.0*(z.sup[j].top-z.sup[j].bottom);
            m|=2;
            if(z.sup[j].rej>rs || (z.sup[j].rej==rs && x>ss))
              {
               rs=z.sup[j].rej;       // für Stop und Tooltip zählt die jüngste Ablehnung, bei Gleichstand die äußere Zone
               ss=x;
               ns=s;
              }
           }
        }
      if(z.dem[j].an)
        {
         if(InpHzArt==HZA_KLEIN)
            HzKerze(z.dem[j],-1,gH[k],gL[k],cl,k,mx);
         if(cl<=z.dem[j].bottom)
            z.dem[j].rej=-1;
         if(cl>z.dem[j].top && HzGilt(z.dem[j],k,mx))
           {
            const double x=z.dem[j].bottom-InpHzPuf/100.0*(z.dem[j].top-z.dem[j].bottom);
            m|=1;
            if(z.dem[j].rej>rl || (z.dem[j].rej==rl && x<sl))
              {
               rl=z.dem[j].rej;
               sl=x;
               nl=s;
              }
           }
        }
     }
   return(m);
  }

//--- Stop-Loss dieses Presets. g = Signalkerze, p = Einstieg, roh = Abstand nach der normalen Einstellung
double HzStop(const int g,const bool lang,const double p,const double roh)
  {
   if(!g_hzPreset || InpHzSl==HZS_NORMAL)
      return(roh);
   const double z=(lang ? aHzL[g] : aHzS[g]);
   if(!Ok(z))
      return(roh);
   const double d=(lang ? p-z : z-p);
   return(InpHzSl==HZS_ZONE ? d : MathMax(Ok(roh) ? roh : 0.0,d));
  }

string HzNamen(void)
  {
   string t="";
   for(int s=0; s<3; s++)
      if(g_hzAn[s])
         t+=(t=="" ? "" : " oder ")+TfName(hHz[s].tf);
   return(t);
  }

string HzGrund(const int k,const bool lang)
  {
   const int n=(lang ? aHzN[k] : aHzN[k]>>16)&0xFFFF,a=n&8191;
   return(TfName(hHz[n>>13].tf)+(lang ? "-Demand-Zone" : "-Supply-Zone")+" abgelehnt ("+(a==0 ? "an dieser Kerze" : a==8191 ? "vor über 8190 Kerzen" : "vor "+IntegerToString(a)+(a==1 ? " Kerze" : " Kerzen"))+")");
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

//--- Preset "Erst Zone, dann Signal": Zone wurde von außen angelaufen, hält noch, und die Berührung ist nicht zu lange her
bool Angelaufen(const SZone &z,const int k)
  {
   return(z.an && z.anlauf>=0 && k-z.anlauf>=g_erstAb && k-z.touch<=g_erstMax && !(InpErstFrisch && z.zahl>1));
  }

//--- was gilt nach der Kerze k, und stimmt SMC Lite nach der gewählten Regel zu?
uint SmcBits(const SSmc &s,const int k)
  {
   bool zl=false,zs=false,el=false,es=false;
   int  kl=255,ks=255;                // Kerzen seit der letzten Berührung
   for(int j=0; j<g_zonen; j++)
     {
      if(Angelaufen(s.dem[j],k) && (!InpErstRaus || gC[k]>s.dem[j].top))
        {
         el=true;
         kl=MathMin(kl,k-s.dem[j].touch);
        }
      if(Angelaufen(s.sup[j],k) && (!InpErstRaus || gC[k]<s.sup[j].bottom))
        {
         es=true;
         ks=MathMin(ks,k-s.sup[j].touch);
        }
      if(s.dem[j].an && k-s.dem[j].touch<g_kerzen)
         zl=true;
      if(s.sup[j].an && k-s.sup[j].touch<g_kerzen)
         zs=true;
     }
   const bool frisch=(InpSmcBosMax<=0 || k-s.bosK<InpSmcBosMax);
   const bool bl=(s.bosTyp==1 && frisch),bs=(s.bosTyp==-1 && frisch);
   const bool tl=(s.stH==1 && s.stL==1),ts=(s.stH==-1 && s.stL==-1);
   bool l=true,h=true;
   switch(g_regel)
     {
      case SMC_ZONE:          l=zl;               h=zs;               break;
      case SMC_ERST:          l=el;               h=es;               break;
      case SMC_BOS:           l=bl;               h=bs;               break;
      case SMC_ODER:          l=(zl || bl);       h=(zs || bs);       break;
      case SMC_UND:           l=(zl && bl);       h=(zs && bs);       break;
      case SMC_STRUKTUR:      l=tl;               h=ts;               break;
      case SMC_ZONE_STRUKTUR: l=(zl && tl);       h=(zs && ts);       break;
      case SMC_BOS_STRUKTUR:  l=(bl && tl);       h=(bs && ts);       break;
      case SMC_ALLE:          l=(zl && bl && tl); h=(zs && bs && ts); break;
      default:                break;
     }
   return((zl ? M_ZL : 0)|(zs ? M_ZS : 0)|(bl ? M_BL : 0)|(bs ? M_BS : 0)|(tl ? M_TL : 0)|(ts ? M_TS : 0)|(l ? M_OL : 0)|(h ? M_OS : 0)
          |(el ? M_EL|((uint)kl<<16) : 0)|(es ? M_ES|((uint)ks<<24) : 0));
  }

//--- geschlossene Kerzen kommen genau einmal dran, die laufende bei jedem Tick auf einer Kopie
uint SmcBar(const int k)
  {
   uint z=0,b;
   if(g_hzPreset || g_hzZeig)
      z=HzBar(k);
   if(k<g_n-1)
     {
      SmcStep(g_smc,k);
      b=SmcBits(g_smc,k);
     }
   else
     {
      g_smcV=g_smc;
      SmcStep(g_smcV,k);
      b=SmcBits(g_smcV,k);
     }
   if(!g_hzPreset)
      return(b);
   return((b&~(uint)(M_OL|M_OS))|((z&1)!=0 ? M_OL|M_HL : 0)|((z&2)!=0 ? M_OS|M_HS : 0));
  }

//--- wodurch SMC Lite an der Kerze k zustimmt (für Tooltips und Alarme)
string SmcGrund(const int k,const bool lang)
  {
   if(g_regel==SMC_AUS)
      return("");
   const uint m=aSmc[k];
   string t="";
   if((m&(lang ? M_HL : M_HS))!=0)
      return(HzGrund(k,lang));
   if(g_regel==SMC_ERST && (m&(lang ? M_EL : M_ES))!=0)
     {
      const int a=(int)((m>>(lang ? 16 : 24))&0xFF);
      t=(lang ? "Demand-Zone" : "Supply-Zone")+" angelaufen und hält (berührt "+(a==0 ? "an dieser Kerze" : a==255 ? "vor über 254 Kerzen" : "vor "+IntegerToString(a)+(a==1 ? " Kerze" : " Kerzen"))+")";
     }
   else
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
   switch(g_regel)
     {
      case SMC_ZONE:          return(z);
      case SMC_ERST:          return("Erst Zone, dann Signal (bis "+IntegerToString(g_erstMax)+(g_erstMax==1 ? " Kerze" : " Kerzen")+(InpErstFrisch ? ", nur erstes Anlaufen" : "")+(g_tol>0.0 ? ", bis "+Zahl(g_tol,4)+" ATR davor" : "")+")");
      case SMC_HTF:
        {
         const string n=HzNamen();
         if(n=="")
            return("Zone vom großen Chart (keine Zeitebene über dem Chart gewählt)");
         return("Zone "+n+" abgelehnt, dann Signal (bis "+IntegerToString(MathMax(0,InpHzMax))+(InpHzMax==1 ? " Kerze" : " Kerzen")+" der Zone"+(InpHzFrisch ? ", nur erstes Anlaufen" : "")+")");
        }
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

//+------------------------------------------------------------------+
//| Verlustserien: Signal erst nach X Verlusten in Folge             |
//+------------------------------------------------------------------+
// Jedes Signal (nach allen Filtern) ist ein eigener gedachter Trade. Gezählt wird in der Reihenfolge, in der die Trades enden.
struct SVTrade
  {
   int               dir;
   double            sl,tp;
  };
struct SVZahl
  {
   int               l,g,f;           // Verluste und Gewinne in Folge, Verluste seit dem letzten freigegebenen Signal
   int               ml,mg;           // längste Serien
  };
SVTrade g_vt[];
int     g_vtN=0,g_vtK=-1;
SVZahl  g_vz[3];                      // Long, Short, zusammen
uint    aSig1[];                      // Signale nach den Filtern, vor dem Verlustserien-Modus

void SerieReset(void)
  {
   g_vtN=0;
   g_vtK=-1;
   for(int j=0; j<3; j++)
      ZeroMemory(g_vz[j]);
   g_gapN=0;
   g_spread=SymbolInfoInteger(_Symbol,SYMBOL_SPREAD)*_Point;
  }

void SerieZahl(SVZahl &z,const bool gewinn)
  {
   if(gewinn)
     {
      z.g++;
      z.l=0;
      z.f=0;
      z.mg=MathMax(z.mg,z.g);
     }
   else
     {
      z.l++;
      z.f++;
      z.g=0;
      z.ml=MathMax(z.ml,z.l);
     }
  }

//--- s = Signale der Kerze k nach den Filtern; Ergebnis = was der Modus übrig lässt
uint SerieBar(const int k,uint s)
  {
   const bool fest=(k<g_n-1);
   if(k>g_vtK)                        // Einstieg zur Eröffnung dieser Kerze
     {
      g_vtK=k;
      int    d;
      double q;
      uint   m;
      EntryVon(k,aSig1,d,q,m);
      if(d!=0)
        {
         if(ArraySize(g_vt)<=g_vtN)
            ArrayResize(g_vt,g_vtN+256);
         g_vt[g_vtN].dir=d;
         g_vt[g_vtN].sl=R9(gO[k]-d*q);
         g_vt[g_vtN].tp=R9(gO[k]+d*g_vsRR*q);
         g_vtN++;
        }
     }
   SVZahl z[3];
   for(int j=0; j<3; j++)
      z[j]=g_vz[j];
   const double hi=R9(gH[k]),lo=R9(gL[k]);
   int m=0;
   for(int j=0; j<g_vtN; j++)
     {
      const bool lg=(g_vt[j].dir>0);
      const bool aus=(lg ? lo<=g_vt[j].sl : hi>=g_vt[j].sl),ziel=(lg ? hi>=g_vt[j].tp : lo<=g_vt[j].tp);
      if(aus || ziel)
        {
         SerieZahl(z[lg ? 0 : 1],!aus);
         SerieZahl(z[2],!aus);
        }
      else
         if(fest)
            g_vt[m++]=g_vt[j];
     }
   if(fest)
      g_vtN=m;
   if(g_vsArt!=VS_AUS)
      for(int d=0; d<2; d++)
        {
         const uint a=(d==0 ? S_LONG : S_SHORT);
         if((s&a)==0)
            continue;
         const int i=(g_vsArt==VS_ZUS ? 2 : d);
         if((InpVsBis==VSB_EINS ? z[i].f : z[i].l)>=g_vsN)
           {
            if(InpVsBis==VSB_EINS)
               z[i].f=0;
           }
         else
           {
            s&=~(a|(d==0 ? S_SUL : S_SUS));
            aFlt[k]|=(d==0 ? F_VL : F_VS);
           }
        }
   if(fest)
      for(int j=0; j<3; j++)
         g_vz[j]=z[j];
   return(s);
  }

string PresetName(void)
  {
   return(InpPreset==PS_TREND ? "Tagestrend" : InpPreset==PS_SWEEP ? "Sweep" : "Verlustserie");
  }

//--- Zeilen für das Dashboard
string SerieText(void)
  {
   string t="Serien bei 1:"+Zahl(g_vsRR,4)+" | Verluste in Folge jetzt: BUY "+IntegerToString(g_vz[0].l)+", SELL "+IntegerToString(g_vz[1].l)+", beide "+IntegerToString(g_vz[2].l);
   t+="\nlängste Verlustserie: BUY "+IntegerToString(g_vz[0].ml)+", SELL "+IntegerToString(g_vz[1].ml)+", beide "+IntegerToString(g_vz[2].ml);
   t+="\nlängste Gewinnserie: BUY "+IntegerToString(g_vz[0].mg)+", SELL "+IntegerToString(g_vz[1].mg)+", beide "+IntegerToString(g_vz[2].mg);
   return(t);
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

//--- ATR 14 für Swing-Puffer und Filter
   double tr=rg;
   if(k>0)
      tr=MathMax(rg,MathMax(MathAbs(gH[k]-gC[k-1]),MathAbs(gL[k]-gC[k-1])));
   aAtr[k]=rAtr.Calc(k,tr);

//--- SMC Lite muss zustimmen
   const uint sm=SmcBar(k);
   aSmc[k]=sm;
   const bool jaL=((sm&M_OL)!=0),jaS=((sm&M_OS)!=0);
   lOk=(lOk && jaL);
   sOk=(sOk && jaS);

//--- Filter
   const uint fl=FilterBar(k);
   const bool fL=((fl&F_OL)!=0),fS=((fl&F_OS)!=0);
   aFlt[k]=fl;

//--- frühe Divergenz und Super-Früherkennung (nur WT)
   bool e1b,e1u,e2b,e2u,s1b,s1u,s2b,s2u;
   vWt.Early(k,aWt2,e1b,e1u);
   vWt2.Early(k,aWt2,e2b,e2u);
   vWt.Super(k,aWt2,s1b,s1u);
   vWt2.Super(k,aWt2,s2b,s2u);
   const bool earBull=(InpWtShowDiv && (e1u || e2u)),earBear=(InpWtShowDiv && (e1b || e2b));
   const bool supL=(InpWtShowDiv && (s1u || s2u) && Prob(k,1)>=InpDivSuMin);
   const bool supS=(InpWtShowDiv && (s1b || s2b) && Prob(k,-1)>=InpDivSuMin);
//--- ungefilterte Signale (wie die Alarme im Original)
   aRaw[k]=(crossUp ? S_BUYS : 0)|(buySignal ? S_BUYB : 0)|(buyDiv ? S_BUYD : 0)|(gold ? S_GOLD : 0)|(somL ? S_SOML : 0)
           |(crossDn ? S_SELS : 0)|(sellSignal ? S_SELB : 0)|(sellDiv ? S_SELD : 0)|(somS ? S_SOMS : 0);

//--- gewählte Signale, erst ohne und dann mit Filter
   const uint roh=aRaw[k]|(earBull ? S_EARL : 0)|(earBear ? S_EARS : 0)|(supL ? S_SUPL : 0)|(supS ? S_SUPS : 0);
   uint s=Auswahl(roh,lOk,sOk,k>0 ? aSig0[k-1] : 0,k>1 ? aSig0[k-2] : 0);
   aSig0[k]=s;
   if(g_fAn)
     {
      s=Auswahl(roh,lOk && fL,sOk && fS,k>0 ? (g_vsRech ? aSig1[k-1] : aSig[k-1]) : 0,k>1 ? (g_vsRech ? aSig1[k-2] : aSig[k-2]) : 0);
      if(InpF6Pct>0.0)
        {
         const bool nahL=((s&S_LONG)!=0 && !StopWeit(k,s,true)),nahS=((s&S_SHORT)!=0 && !StopWeit(k,s,false));
         if(nahL)
           {
            s&=~(uint)(S_LONG|S_SUL);
            aFlt[k]|=F_XL;
           }
         if(nahS)
           {
            s&=~(uint)(S_SHORT|S_SUS);
            aFlt[k]|=F_XS;
           }
        }
     }
   if(g_vsRech)
     {
      aSig1[k]=s;
      s=SerieBar(k,s);
     }
   aSig[k]=s;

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
   bFltL[i]=(fL ? 1.0 : 0.0);
   bFltS[i]=(fS ? 1.0 : 0.0);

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
   const bool pL=((jaL || !InpSmcPunkte) && (fL || !InpFKreise)),pS=((jaS || !InpSmcPunkte) && (fS || !InpFKreise));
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
void EntryAt(const int k,int &dir,double &risk,uint &mask) { EntryVon(k,aSig,dir,risk,mask); }
void EntryVon(const int k,const uint &sig[],int &dir,double &risk,uint &mask)
  {
   dir=0;
   risk=0.0;
   mask=0;
   const int g=(g_slMode==SLM_ELEN ? k-2 : k-1);          // Signalkerze
   if(g<0)
      return;
   const uint s=sig[g];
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
   switch(g_slMode)
     {
      case SLM_SWING:
         if(b)
            roh=gO[k]-(LowestAt(gL,k-1,g_slLen)-InpSlAtrBuf*aAtr[k-1]);
         else
            roh=(HighestAt(gH,k-1,g_slLen)+InpSlAtrBuf*aAtr[k-1])-gO[k];
         break;
      case SLM_SIG:
         if(sk>=0)
            roh=(b ? gO[k]-gL[sk] : gH[sk]-gO[k])*g_slMult;
         break;
      case SLM_SLEN:
         if(sk>=0)
            roh=(gH[sk]-gL[sk])*g_slMult;
         break;
      case SLM_ELEN:
         roh=(gH[k-1]-gL[k-1])*g_slMult;
         break;
      case SLM_ATR:
        {
         const int j=(hAtr.n>0 ? hAtr.Containing(gT[k]) : -1);
         if(j>0)
            roh=hAtr.a[j-1]*g_slMult;
        }
      break;
     }
   roh=HzStop(g,b,gO[k],roh);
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
   int               sig;             // Signalkerze
   bool              auf;             // durch Klick geöffnet
   int               hk,hl;           // Bild und Abstand von Haken oder X
  };
SPos   g_pos[];
int    g_posN=0;
int    g_open[];                      // Nummern der offenen Boxen
int    g_openN=0;
int    g_auf[];                       // angeklickte Boxen
int    g_aufN=0;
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
   g_pos[g_posN].tp=gO[k]+d*g_posRR*q;
   g_pos[g_posN].res=0;
   g_pos[g_posN].shown=0;
   g_pos[g_posN].fertig=false;
   g_pos[g_posN].sig=(g_slMode==SLM_ELEN ? k-2 : k-1);
   g_pos[g_posN].auf=false;
   g_pos[g_posN].hk=-1;
   g_pos[g_posN].hl=0;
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
      g_pSum+=(h==1 ? g_posRR : -1.0);
      if(InpKosten==KO_SPREAD)
         g_pFee+=g_spread/MathAbs(g_pos[n].entry-g_pos[n].sl);
      else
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
   datetime          t,ts;            // Kerze, an der es steht; Kerze des Signals
   double            y;
   bool              buy;             // true = unter der Kerze
   bool              kasten;          // false = nur kleines Zeichen
   string            txt,grund;
   color             bg,fg;
   string            filt;            // was die Filter dazu sagen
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
datetime g_labTs=0;
SConn g_con[];
int   g_conN=0;

string g_grL="",g_grS="";             // wodurch SMC Lite an der gerade bearbeiteten Kerze zustimmt
string g_fgL="",g_fgS="";             // Filter an der gerade bearbeiteten Kerze (für die Tooltips)

//--- von den Filtern aussortierte Signale: eigene Liste, damit sie den echten Labels keinen Platz wegnehmen
struct SWeg
  {
   datetime          t;
   double            y;
   bool              buy;
   string            tip;
   int               lift,hoehe;
   int               im;
   int               id;
   bool              da;
  };
SWeg  g_weg[];
int   g_wegN=0;

void AddWeg(const int k,const bool buy,const string tip)
  {
   if(g_wegN>=2*MAXLABELS)
     {
      for(int j=0; j<MAXLABELS; j++)
         if(g_weg[j].da)
            ObjectDelete(0,g_pre+"W"+IntegerToString(g_weg[j].id));
      for(int j=0; j<MAXLABELS; j++)
         g_weg[j]=g_weg[j+MAXLABELS];
      g_wegN=MAXLABELS;
     }
   if(ArraySize(g_weg)<2*MAXLABELS)
      ArrayResize(g_weg,2*MAXLABELS);
   g_weg[g_wegN].t=gT[k];
   g_weg[g_wegN].y=(InpLblPrice ? (buy ? gL[k] : gH[k]) : (buy ? -110.0 : 110.0));
   g_weg[g_wegN].buy=buy;
   g_weg[g_wegN].tip=tip;
   g_weg[g_wegN].lift=0;
   g_weg[g_wegN].hoehe=0;
   g_weg[g_wegN].im=-1;
   g_weg[g_wegN].id=g_labId++;
   g_weg[g_wegN].da=false;
   g_wegN++;
  }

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
   g_lab[g_labN].ts=g_labTs;
   g_lab[g_labN].y=(InpLblPrice ? (buy ? gL[k] : gH[k]) : (buy ? -110.0 : 110.0));
   g_lab[g_labN].buy=buy;
   g_lab[g_labN].kasten=kasten;
   g_lab[g_labN].txt=txt;
   g_lab[g_labN].grund=(buy ? g_grL : g_grS);
   g_lab[g_labN].bg=bg;
   g_lab[g_labN].fg=fg;
   g_lab[g_labN].filt=(buy ? g_fgL : g_fgS);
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
   g_labTs=gT[k];
   const uint s=aSig[k],r=aRaw[k],v1=(k>0 ? aSig[k-1] : 0),v2=(k>1 ? aSig[k-2] : 0);
   const uint s0=aSig0[k];
   const bool wegL=(InpFWeg && (s0&S_LONG)!=0 && (s&S_LONG)==0),wegS=(InpFWeg && (s0&S_SHORT)!=0 && (s&S_SHORT)==0);
   if((s&~S_ALLE)==0 && (v2&(S_SUL|S_SUS))==0 && !wegL && !wegS)
      return;
   g_grL=SmcGrund(k,true);
   g_grS=SmcGrund(k,false);
   g_fgL=FilterGrund(k,true);
   g_fgS=FilterGrund(k,false);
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
//--- von den Filtern aussortierte Signale
   if(wegL)
      AddWeg(k,true,"aussortiert: "+SigNames(s0,true)+" | "+g_fgL);
   if(wegS)
      AddWeg(k,false,"aussortiert: "+SigNames(s0,false)+" | "+g_fgS);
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
      t[0]="Long-Signal ("+SigNames(s,true)+(g_regel==SMC_AUS ? "" : " | SMC: "+SmcGrund(k,true))+")";
     }
   if(InpAl2 && sh && !lg)
     {
      m|=2;
      t[1]="Short-Signal ("+SigNames(s,false)+(g_regel==SMC_AUS ? "" : " | SMC: "+SmcGrund(k,false))+")";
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
   HzReset();
   FilterReset();
   g_done=-1;
   g_entryK=-1;
   g_liveK=-1;
   ClearObjects();
   g_labN=0;
   g_conN=0;
   g_wegN=0;
   g_posN=0;
   g_openN=0;
   g_aufN=0;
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
      FilterZahl(k);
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
   ArrayInitialize(bFltL,0.0);
   ArrayInitialize(bFltS,0.0);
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
   ArraySetAsSeries(tick_volume,false);
   ArraySetAsSeries(volume,false);

   bool voll=(prev_calculated<=0 || prev_calculated>rates_total || g_n<1 || prev_calculated!=g_n+g_off || gT[0]!=time[g_off]);
   if(!voll && g_htfWait && LoadHtf())
      voll=true;                      // Daten der höheren Zeitrahmen sind inzwischen da
   if(voll)
     {
      SetupHtf();
      g_off=(InpMaxBars>0 ? MathMax(0,rates_total-MathMax(InpMaxBars,300)) : 0);
      ResetAll();
      FillEmpty();
      FilterVorlauf(close,volume,rates_total);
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
      if(g_fVol)
         gV[k]=(double)(g_volEcht ? volume[k+g_off] : tick_volume[k+g_off]);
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
   string            obj,res,tip;     // tip = Tooltip
   int               fen,x0,y0;       // Fenster und linke obere Ecke
   int               kx,ky,kb,kh;     // Knopf in dieser Fläche (Lage, Breite, Höhe)
                     CLayer(void) { w=0; h=0; m_sw=-1; m_sh=-1; fen=-1; x0=0; y0=0; kx=0; ky=0; kb=0; kh=0; }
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
         ObjectSetString(0,obj,OBJPROP_TOOLTIP,tip=="" ? "\n" : tip);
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

//--- frei eingegebene Schriftgröße in Punkt, 0 = die gewählte Stufe
int PtZahl(const double x,const ENUM_CB_SIZE s) { return(x>0.0 ? (int)MathRound(10.0*MathMax(4.0,MathMin(60.0,x))) : Pt(s)); }
int PtKlein(void) { return(InpLblPt>0.0 ? PtZahl(InpLblPt,InpLblSize) : MathMax(Pt(InpLblSize),Pt(SZ_NORMAL))); }   // Zeichen ohne Kasten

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
   const bool ka=(art<=2 || art==5 || art==6),rund=(art==5 || art==6);
   const int  rx=(ka ? (int)MathRound(5*g_dpi) : 1),ry=(ka && !rund ? (int)MathRound(2*g_dpi) : 0);
   int bw=tw+2*rx;
   int bh=th+2*ry;
   if(rund)
      bw=bh=(MathMax(tw,th)|1);
   if((bw&1)==0)
      bw++;                           // ungerade Breite, damit das Label genau über dem Docht steht
   const int sp=(art<=1 ? (int)MathRound(5*g_dpi) : 0);    // Höhe der Spitze
   const int lu=(art==2 || art==7 ? 0 : (int)MathRound(3*g_dpi));    // Luft zur Kerze
   const int W=bw,H=bh+sp+lu+lift;
   const bool oben=(art==0 || art==3 || art==5);                      // Kerze liegt oberhalb des Bildes
   const int by=(oben ? lift+lu+sp : 0);                    // Oberkante des Kastens
   uint p[];
   ArrayResize(p,W*H);
   ArrayFill(p,0,W*H,0);
   if(ka)
     {
      const uint   cb=Pm(bg,0);
      const double r=(rund ? bh/2.0 : 3.0*g_dpi),cx=(W-1)/2.0,cy=by+(bh-1)/2.0;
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
   const int  ox=(bw-tw)/2,oy=by+(rund ? (bh-th)/2 : ry);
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

//--- Wörter im Preis-Chart; jedes wird nur einmal gemalt
struct SWort
  {
   string            t;
   int               pt;
   uchar             m[];
   int               w,h;
  };
SWort g_wort[];

int Wort(const string t,const int pt)
  {
   const int n=ArraySize(g_wort);
   for(int j=0; j<n; j++)
      if(g_wort[j].t==t && g_wort[j].pt==pt)
         return(j);
   ArrayResize(g_wort,n+1);
   g_wort[n].t=t;
   g_wort[n].pt=pt;
   TextMask(t,pt,g_wort[n].m,g_wort[n].w,g_wort[n].h);
   return(n);
  }

void Schreibe(const int n,const double x,const double y,const uint c)
  {
   Zeichen(g_lBox,g_wort[n].m,g_wort[n].w,g_wort[n].h,x,y,c);
  }

//--- Linie aus Werten je Kerze. Ergebnis = letzte sichtbare Kerze mit Wert (-1 = keine)
int EmaLinie(const SView &v,const double &a[],const double breite,const uint c)
  {
   const int    kA=MathMax(1,v.iL-g_off),kB=MathMin(g_n-1,v.iL-g_off+v.vis+1);
   const double hw=breite*g_dpi/2.0;
   int letzte=-1;
   for(int k=kA; k<=kB; k++)
     {
      if(!Ok(a[k]) || !Ok(a[k-1]))
         continue;
      const double xb=Xi(v,k+g_off),yb=Yv(v,a[k]);
      g_lBox.CovSeg(Xi(v,k-1+g_off),Yv(v,a[k-1]),xb,yb,hw);
      if(hw>=0.8)
         g_lBox.CovDisc(xb,yb,hw-0.25);
      if(xb<=v.w)
         letzte=k;
     }
   g_lBox.CovPaint(c);
   return(letzte);
  }

//--- EMA-Linien der Filter 1 und 2: genau die Werte, mit denen die Filter verglichen haben
void DrawEma(const SView &v)
  {
   double y[2]={0.0,0.0};
   int    e[2]={-1,-1};
   for(int f=1; f>=0; f--)
     {
      if(!g_fEin[f])
         continue;
      const uint c=Pm(f==0 ? InpF1Farbe : InpF2Farbe,0);
      if(f==0)
        {
         if(g_f1.art==FE_STAPEL)
            EmaLinie(v,g_f1.w,1.0,c);
         e[0]=EmaLinie(v,g_f1.v,2.0,c);
         if(e[0]>=0)
            y[0]=Yv(v,g_f1.v[e[0]]);
        }
      else
        {
         if(g_f2.art==FE_STAPEL)
            EmaLinie(v,g_f2.w,1.0,c);
         e[1]=EmaLinie(v,g_f2.v,2.0,c);
         if(e[1]>=0)
            y[1]=Yv(v,g_f2.v[e[1]]);
        }
     }
//--- Name am rechten Ende; bei zwei Linien steht er bei der oberen darüber, bei der unteren darunter
   double rand[2]={0.0,0.0};
   for(int f=0; f<2; f++)
     {
      if(e[f]<0)
         continue;
      if(y[f]<0.0 || y[f]>=v.h)       // Linie liegt außerhalb des sichtbaren Preisbereichs: Name mit Pfeil am linken Rand
        {
         const int  u=(y[f]<0.0 ? 0 : 1),n=Wort(ShortToString((ushort)(u==0 ? 0x2191 : 0x2193))+" "+FilterName(f),Pt(SZ_SMALL));
         const double h=g_wort[n].h,ab=(u==0 ? 20.0 : 4.0)*g_dpi+rand[u]+h/2.0;                // oben links steht der Symbolname
         Schreibe(n,6.0*g_dpi+g_wort[n].w/2.0,u==0 ? ab : v.h-ab,Pm(f==0 ? InpF1Farbe : InpF2Farbe,0));
         rand[u]+=h;
         continue;
        }
      const int    n=Wort(FilterName(f),Pt(SZ_SMALL));
      const bool   allein=(e[1-f]<0 || y[1-f]<0.0 || y[1-f]>=v.h);
      const bool   oben=(allein || y[f]<y[1-f] || (y[f]==y[1-f] && f==0));
      const double xr=Xi(v,e[f]+g_off)+8.0*g_dpi+g_wort[n].w/2.0;
      Schreibe(n,MathMin(xr,v.w-g_wort[n].w/2.0-4.0*g_dpi),y[f]+(oben ? -1.0 : 1.0)*(g_wort[n].h/2.0+2.0*g_dpi),Pm(f==0 ? InpF1Farbe : InpF2Farbe,0));
     }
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

int SmcWort(const string t) { return(Wort(t,10*MathMax(5,InpFontSize))); }

void DrawZonen(const SZone &z[],const bool sup,const SView &v,const color bg,const int k)
  {
   const uint cf=Pm(Lesbar(sup ? InpSupplyColor : InpDemandColor,bg),sup ? InpSupplyTransp : InpDemandTransp);
   const uint cr=Pm(Lesbar(sup ? InpSupplyOutline : InpDemandOutline,bg),sup ? InpSupplyOutTr : InpDemandOutTr);
   const uint ct=Pm(Lesbar(InpPoiColor,bg),0),cp=Pm(Lesbar(InpPoiColor,bg),InpPoiTransp);
   const int  wn=SmcWort(sup ? "SUPPLY" : "DEMAND"),wp=SmcWort("POI");
   const int  wa=(g_regel==SMC_ERST ? SmcWort(sup ? "SUPPLY angelaufen, wartet auf Short" : "DEMAND angelaufen, wartet auf Long") : wn);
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
      const int wz=(wa!=wn && Angelaufen(z[j],k) ? wa : wn);
      //--- POI am linken Rand, SUPPLY/DEMAND in der Mitte des sichtbaren Teils
      const double li=MathMax(0.0,x)+2.0*g_dpi,pw=g_wort[wp].w,zw=g_wort[wz].w;
      Schreibe(wp,li+pw/2.0,yp,ct);
      Schreibe(wz,MathMax((li+v.w)/2.0,li+pw+8.0*g_dpi+zw/2.0),yp,ct);
     }
  }

//--- Zonen der großen Zeitebenen
void DrawHz(const SView &v,const color bg)
  {
   const int k=(InpCalcMode==SMC_LIVE ? g_n-1 : g_n-2);
   const uint ct=Pm(Lesbar(InpPoiColor,bg),0);
   for(int s=2; s>=0; s--)
     {
      if(!g_hzAn[s])
         continue;
      const string tf=TfName(hHz[s].tf);
      for(int typ=1; typ>=-1; typ-=2)
        {
         const bool sup=(typ==1);
         const uint cf=Pm(Lesbar(sup ? InpSupplyColor : InpDemandColor,bg),sup ? InpSupplyTransp : InpDemandTransp);
         const uint cr=Pm(Lesbar(sup ? InpSupplyOutline : InpDemandOutline,bg),sup ? InpSupplyOutTr : InpDemandOutTr);
         for(int j=g_zonen-1; j>=0; j--)
           {
            SHzZone z;
            if(InpCalcMode==SMC_LIVE)
               z=(sup ? g_hzV[s].sup[j] : g_hzV[s].dem[j]);
            else
               z=(sup ? g_hz[s].sup[j] : g_hz[s].dem[j]);
            if(!z.an)
               continue;
            const int i=MathMax(0,ArrayBsearch(gT,z.t));
            const double x=Xi(v,i+g_off),yo=Yv(v,z.top),yu=Yv(v,z.bottom);
            if(x>=v.w || yu<0.0 || yo>=v.h)
               continue;
            const int x1=(int)MathRound(x),y1=(int)MathRound(yo),y2=(int)MathRound(yu);
            g_lBox.Rect(x1,y1,v.w,y2,cf);
            g_lBox.Frame(x1,y1,v.w,y2,cr);
            const bool gilt=(g_hzPreset && HzGilt(z,k,g_hzMx[s]));
            const int  w=SmcWort(tf+(sup ? " SUPPLY" : " DEMAND")+(gilt ? (sup ? " abgelehnt, wartet auf Short" : " abgelehnt, wartet auf Long") : ""));
            Schreibe(w,MathMax((MathMax(0.0,x)+v.w)/2.0,MathMax(0.0,x)+8.0*g_dpi+g_wort[w].w/2.0),(yo+yu)/2.0,ct);
           }
        }
     }
  }

void DrawSmc(const SSmc &s,const SView &v,const color bg)
  {
   if(g_hzZeig)
      DrawHz(v,bg);
   if(InpSmcShow && !(g_regel==SMC_HTF && InpHzNur))
     {
      const int k=(InpCalcMode==SMC_LIVE ? g_n-1 : g_n-2);
      DrawZonen(s.sup,true,v,bg,k);
      DrawZonen(s.dem,false,v,bg,k);
      const uint cs=Pm(Lesbar(InpSupplyOutline,bg),InpSupplyOutTr),cd=Pm(Lesbar(InpDemandOutline,bg),InpDemandOutTr),ct=Pm(Lesbar(InpBosColor,bg),0);
      const int  wb=SmcWort("BOS");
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
         Schreibe(SmcWort(o ? (s.sw[j].hoeher ? "HH" : "LH") : (s.sw[j].hoeher ? "HL" : "LL")),x,Yv(v,s.sw[j].y)+(o ? -9.0 : 9.0)*g_dpi,c);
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
//--- was gerade ausgeblendet ist (Bits in g_klein)
#define KN_WELLE   4                  // Welle ist ausgeblendet
#define KN_SIG     8                  // alte Signale
#define KN_BOX     16                 // aktuelle Box
#define KN_TM      32                 // Countdown
#define KN_ZONE    64                 // Zonen
#define KN_ALLES   128                // ganzer Indikator
int  g_klein=0;                       // was gerade minimiert oder ausgeblendet ist (KN_...)
bool Aus(const int b) { return((g_klein&(b|KN_ALLES))!=0); }
datetime g_labAb=0;                   // Labels vor diesem Signal sind ausgeblendet

//--- ab welchem Signal werden Labels gezeigt?
void LabelsAb(void)
  {
   g_labAb=0;
   if(Aus(0))
      g_labAb=D'3000.01.01';
   else
      if(Aus(KN_SIG))
         g_labAb=(g_posN>0 ? gT[g_pos[g_posN-1].sig] : g_labN>0 ? g_lab[g_labN-1].ts : 0);
  }
//--- ist diese Box gerade ausgeblendet?
bool PosAus(const int n) { return(!g_pos[n].auf && Aus(n==g_posN-1 ? KN_BOX : KN_SIG)); }

//--- graue x der aussortierten Signale. true = es fehlen noch welche
bool SyncWeg(const int win,const int pt)
  {
   int a=MathMax(0,g_wegN-MAXLABELS);
   while(a<g_wegN && g_weg[a].t<g_labAb)
      a++;
   for(int j=0; j<a; j++)
      if(g_weg[j].da)
        {
         ObjectDelete(0,g_pre+"W"+IntegerToString(g_weg[j].id));
         g_weg[j].da=false;
        }
   int ab=g_wegN,frei=PORTION;
   while(ab>a && frei>0)
     {
      ab--;
      if(!g_weg[ab].da)
         frei--;
     }
   for(int j=ab; j<g_wegN; j++)
     {
      if(g_weg[j].da)
         continue;
      const bool u=g_weg[j].buy;
      if(g_weg[j].im<0)
        {
         int lift=0;                  // liegt an der Kerze schon ein Label, kommt das x dahinter
         for(int z=g_labN-1; z>=0; z--)
            if(g_lab[z].im>=0 && g_lab[z].t==g_weg[j].t && g_lab[z].buy==u)
               lift=MathMax(lift,g_lab[z].lift+g_lab[z].hoehe);
         g_weg[j].im=Img(ShortToString(0x2715),COL_WEG,COL_WEG,u ? 3 : 4,PtKlein(),lift);
         g_weg[j].lift=lift;
         g_weg[j].hoehe=g_img[g_weg[j].im].h-lift;
        }
      g_weg[j].da=PutBmp(g_pre+"W"+IntegerToString(g_weg[j].id),win,g_weg[j].t,g_weg[j].y,g_weg[j].im,u ? ANCHOR_UPPER : ANCHOR_LOWER,g_weg[j].tip);
     }
   for(int j=a; j<ab; j++)
      if(!g_weg[j].da)
         return(true);
   return(false);
  }

//--- legt fehlende Labels und Linien an, die neuesten zuerst. true = es fehlen noch welche, die kommen beim nächsten Mal dran
bool SyncLabels(void)
  {
   const int win=(InpLblPrice ? 0 : g_win);
   const int pt=PtZahl(InpLblPt,InpLblSize);
   const int a0=MathMax(0,g_labN-MAXLABELS);
   LabelsAb();
   int a=a0;
   while(a<g_labN && g_lab[a].ts<g_labAb)
      a++;
   for(int j=0; j<a; j++)
      if(g_lab[j].da)
        {
         ObjectDelete(0,g_pre+"L"+IntegerToString(g_lab[j].id));
         g_lab[j].da=false;
        }
//--- liegt an dieser Kerze schon etwas, rückt das neue Label dahinter
   for(int j=a0; j<g_labN; j++)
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
      for(int z=g_wegN-1; z>=0; z--)
         if(g_weg[z].im>=0 && g_weg[z].t==g_lab[j].t && g_weg[z].buy==u)
            lift=MathMax(lift,g_weg[z].lift+g_weg[z].hoehe);
      const int  im=Img(g_lab[j].txt,g_lab[j].bg,g_lab[j].fg,g_lab[j].kasten ? (u ? 0 : 1) : (u ? 3 : 4),g_lab[j].kasten ? pt : PtKlein(),lift);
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
      if(g_lab[j].filt!="")
         tip+=" | "+g_lab[j].filt;
      g_lab[j].da=PutBmp(g_pre+"L"+IntegerToString(g_lab[j].id),win,g_lab[j].t,g_lab[j].y,g_lab[j].im,g_lab[j].buy ? ANCHOR_UPPER : ANCHOR_LOWER,tip);
     }
   bool fehlt=false;
   for(int j=a; j<ab && !fehlt; j++)
      fehlt=!g_lab[j].da;
   if(SyncWeg(win,pt))
      fehlt=true;
//--- Verbindungslinien der Divergenzen
   int b=MathMax(0,g_conN-MAXLABELS);
   while(b<g_conN && g_con[b].t2<g_labAb)
      b++;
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

int  g_aktRand=0;                     // so weit reicht die aktuelle Box samt Schrift nach rechts (Pixel)
int  g_boxAkt=5,g_boxBreit=3,g_entryDick=1;
bool g_boxNeu=true;                   // eine der neuen Darstellungen
bool Hell(const color c) { return(((uint)c&0xFF)*0.299+(((uint)c>>8)&0xFF)*0.587+(((uint)c>>16)&0xFF)*0.114>140.0); }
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
   if((g_pos[n].shown&8)!=0)
      ObjectDelete(0,p+"m");
   if((g_pos[n].shown&16)!=0)
      ObjectDelete(0,p+"e");
   if((g_pos[n].shown&32)!=0)
      for(int j=0; j<3; j++)
         ObjectDelete(0,p+IntegerToString(j));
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

//--- wie weit reicht schon Gezeichnetes an dieser Kerze? Der Haken kommt dahinter
int LabelHoehe(const datetime t,const bool buy)
  {
   int q=0;
   if(!InpLblPrice)
      return(0);
   for(int z=g_labN-1; z>=0; z--)
      if(g_lab[z].im>=0 && g_lab[z].t==t && g_lab[z].buy==buy)
         q=MathMax(q,g_lab[z].lift+g_lab[z].hoehe);
   for(int z=g_wegN-1; z>=0; z--)
      if(g_weg[z].im>=0 && g_weg[z].t==t && g_weg[z].buy==buy)
         q=MathMax(q,g_weg[z].lift+g_weg[z].hoehe);
   return(q);
  }

//--- Haken und Kreuze der neuen Darstellungen. shown: Bit 1/2 = Haken/Kreuz in der aktuellen Box, 3 = Zeichen am alten Signal,
//    4 = Entry-Linie, 5 = Beschriftung. true = es fehlen noch welche
bool SyncNeu(void)
  {
   const int a=MathMax(0,g_posN-MAXLABELS);
   for(int n=MathMin(g_posAb,g_posN); n<a; n++)
      KillPos(n);
   g_posAb=a;
   int frei=PORTION;
   for(int n=g_posN-1; n>=a; n--)
     {
      if(g_pos[n].fertig)
         continue;
      if(PosAus(n))
        {
         KillPos(n);
         g_pos[n].fertig=(n<g_posN-1);
         continue;
        }
      const bool akt=(n==g_posN-1);
      int  res,right;
      bool an;
      BoxState(n,res,right,an);
      an=(InpBoxHaken && res!=0 && (res==1 || InpPosLoss));
      const color  cf=(res==1 ? C'8,153,129' : C'214,40,57');
      const string zei=(res==1 ? ShortToString(0x2714) : ShortToString(0x2718)),tip=(g_pos[n].dir==1 ? "Long" : "Short")+(res==1 ? " Gewinn "+Zahl(g_posRR,4)+"R" : " Verlust -1R");
      if(akt)
        {
         if(an && InpBoxArt!=BOX_LABELS && !Aus(KN_BOX) && (g_pos[n].shown&6)==0)
           {
            const double e=g_pos[n].entry;
            PutBmp(PosName(n)+"r",0,BarTime((g_pos[n].left+right+g_boxAkt)/2),(e+(res==1 ? g_pos[n].tp : g_pos[n].sl))/2.0,
                   Img(zei+(res==1 ? " "+Zahl(g_posRR,4)+"R" : " -1R"),cf,clrWhite,2,PtZahl(InpHakenPt,InpPosTxt),0),ANCHOR_CENTER,tip);
            g_pos[n].shown|=(res==1 ? 2 : 4);
           }
         continue;
        }
      if((g_pos[n].shown&(g_pos[n].auf ? 7 : ~8))!=0)      // war bis eben das aktuelle Signal
         KillPos(n);
      if(!an || InpBoxArt==BOX_AKTUELL || InpBoxArt==BOX_LABELS)
        {
         g_pos[n].fertig=(g_pos[n].res!=0 || InpBoxArt==BOX_AKTUELL || InpBoxArt==BOX_LABELS);
         continue;
        }
      if(frei<=0)
         return(true);
      if(g_pos[n].shown==0)
         frei--;
      const int  k=g_pos[n].left-1;
      const bool u=(g_pos[n].dir==1);
      g_pos[n].hl=LabelHoehe(gT[k],u);
      g_pos[n].hk=Img(zei,cf,clrWhite,u ? 5 : 6,PtZahl(InpHakenPt,InpPosTxt),g_pos[n].hl);
      PutBmp(PosName(n)+"m",0,gT[k],u ? gL[k] : gH[k],g_pos[n].hk,u ? ANCHOR_UPPER : ANCHOR_LOWER,tip);
      g_pos[n].shown|=8;
      g_pos[n].fertig=(g_pos[n].res!=0 && g_n-1>k+3);      // Div-Labels können bis 2 Kerzen später noch dazukommen
     }
   return(false);
  }

// shown: Bit 0 = Kästen als Objekte, Bit 1 = Haken, Bit 2 = Kreuz. true = es fehlen noch welche
bool SyncBoxes(void)
  {
   if(!InpPosShow)
      return(false);
   if(g_boxNeu)
      return(SyncNeu());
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
      if(PosAus(n))
        {
         KillPos(n);
         g_pos[n].fertig=(n<g_posN-1);
         continue;
        }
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
         const string t=(res==1 ? ShortToString(0x2714)+" "+Zahl(g_posRR,4)+"R" : ShortToString(0x2718)+" -1R");
         const int im=Img(t,res==1 ? C'8,153,129' : C'178,40,51',clrWhite,2,PtZahl(InpHakenPt,InpPosTxt),0);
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

//--- Linie in der Fläche, dick in Pixeln
void Strich(const int x1,const int x2,const double y,const uint c)
  {
   const int o=(int)MathRound(y)-(g_entryDick-1)/2;
   g_lBox.Rect(x1,o,x2,o+g_entryDick-1,c);
  }

//--- eine Box mit Entry-Linie und Beschriftung. akt = aktuelles Signal, auf = angeklicktes altes Signal, sonst schmal
void DrawPos(const SView &v,const int n,const bool akt,const bool auf,const color ec)
  {
   const uint ct=Pm(InpPosColTP,InpPosTransp),cs=Pm(InpPosColSL,InpPosTransp),rt=Pm(InpPosColTP,40),rs=Pm(InpPosColSL,40);
   int  res,right;
   bool an;
   BoxState(n,res,right,an);
   const string p=PosName(n);
   if(res==-1 && !InpPosLoss && !auf)
     {
      if(akt)
         KillPos(n);
      return;
     }
   const double e=g_pos[n].entry,tp=g_pos[n].tp,sl=g_pos[n].sl;
   const int l=g_pos[n].left+g_off,r=(akt ? right+g_boxAkt : auf ? MathMax(right,g_pos[n].left+g_boxBreit) : g_pos[n].left+g_boxBreit)+g_off;
   if(r>=v.iL-1 && l<=v.iL+v.vis+1)
     {
      const int x1=(int)MathRound(Xi(v,l)),x2=(int)MathRound(Xi(v,r));
      const int ie=(int)MathRound(Yv(v,e)),it=(int)MathRound(Yv(v,tp)),is=(int)MathRound(Yv(v,sl));
      if(akt)
         g_aktRand=x2;
      if(InpBoxArt==BOX_STRICHE)
        {
         Strich(x1,x2,it,Pm(InpPosColTP,0));
         Strich(x1,x2,is,Pm(InpPosColSL,0));
        }
      else
        {
         g_lBox.Rect(x1,MathMin(ie,it),x2,MathMax(ie,it),ct);
         g_lBox.Rect(x1,MathMin(ie,is),x2,MathMax(ie,is),cs);
         g_lBox.Frame(x1,MathMin(ie,it),x2,MathMax(ie,it),rt);
         g_lBox.Frame(x1,MathMin(ie,is),x2,MathMax(ie,is),rs);
        }
      if(!akt && !auf)
         Strich(x1,x2,ie,Pm(ec,0));
     }
   if(!akt && !auf)
      return;
   //--- Entry-Linie und Schilder der aktuellen und der angeklickten Boxen liegen als Objekte vor den Kerzen
   PutLine(p+"e",0,gT[g_pos[n].left],e,BarTime(r-g_off),e,ec,g_entryDick,STYLE_SOLID,false);
   g_pos[n].shown|=16;
   if(InpBoxText==BTX_AUS)
      return;
   const bool   mitte=(InpBoxText==BTX_MITTE);
   const string na[3]={"TP","Entry","SL"};
   const double pr[3]={tp,e,sl};
   const color  bg[3]={C'8,153,129',ec,C'214,40,57'};
   const int    re=v.iL+(int)((v.w-v.x0)/v.bw);        // letzte Kerze, die noch ins Bild passt
   for(int j=0; j<3; j++)
     {
      const string t=na[j]+(InpBoxPreis ? " "+DoubleToString(pr[j],_Digits) : j==0 ? " "+Zahl(g_posRR,4)+"R" : "");
      const color  fg=(!mitte ? bg[j] : j==1 && ec!=clrBlack && Hell(ec) ? C'20,23,39' : clrWhite);
      const int    im=Img(t,bg[j],fg,mitte ? 2 : 7,PtZahl(InpBoxPt,InpPosTxt),0);
      int          k=(mitte ? (l+r)/2 : r);
      if(l<=re && r>=v.iL)                              // reicht die Box über den Rand, bleibt die Schrift trotzdem im Bild
         k=(mitte ? (MathMax(l,v.iL)+MathMin(r,re))/2 : MathMin(r,re-(int)MathCeil(g_img[im].w/v.bw)-1));
      PutBmp(p+IntegerToString(j),0,BarTime(k-g_off),pr[j],im,mitte ? ANCHOR_CENTER : ANCHOR_LEFT,t);
      if(akt && l<=re && r>=v.iL)
         g_aktRand=MathMax(g_aktRand,(int)Xi(v,k)+(mitte ? g_img[im].w/2 : g_img[im].w));
     }
   g_pos[n].shown|=32;
  }

//--- neue Darstellungen: aktuelle Box, schmale Boxen oder Striche, dazu die angeklickten Boxen
void DrawNeu(const SView &v,const bool hell)
  {
   g_aktRand=0;
   const color ec=(hell && InpEntryCol==clrWhite ? clrBlack : InpEntryCol);
   const bool  nur=(InpBoxArt==BOX_HAKEN || InpBoxArt==BOX_AKTUELL);
   if(InpBoxArt!=BOX_LABELS)
      for(int n=(nur ? MathMax(0,g_posN-1) : MathMax(0,g_posN-g_posMax)); n<g_posN; n++)
         if(!g_pos[n].auf && !PosAus(n))
            DrawPos(v,n,n==g_posN-1,false,ec);
   for(int j=0; j<g_aufN; j++)
      DrawPos(v,g_auf[j],false,true,ec);
  }

void DrawBoxes(const SView &v)
  {
   g_lBox.Alloc(v.w,v.h);
   const color fgc=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   const bool  hell=((((uint)fgc&0xFF)*3+(((uint)fgc>>8)&0xFF)*6+(((uint)fgc>>16)&0xFF))/10>150);
   if(g_smcZeig && !Aus(KN_ZONE))
     {
      if(InpCalcMode==SMC_LIVE)
         DrawSmc(g_smcV,v,fgc);
      else
         DrawSmc(g_smc,v,fgc);
     }
   if(g_emaZeig && !Aus(0))
      DrawEma(v);
   if(g_boxNeu)
      DrawNeu(v,hell);
   if(g_boxNeu || !InpPosShow || InpRender!=REND_TV)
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
      if(!an || PosAus(n) || r<v.iL-1 || l>v.iL+v.vis+1)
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

//+------------------------------------------------------------------+
//| Knöpfe: Tabellen minimieren, Welle ausblenden                    |
//+------------------------------------------------------------------+
#define KN_DASH    1                  // Dashboard ist minimiert
#define KN_TAB     2                  // Backtest-Tabelle ist minimiert
#define KN_OFFEN   24                 // ab dieser Höhe (Pixel) gilt das Fenster der Welle als offen
CLayer  g_lKnopf,g_lLeiste;           // Knopf im Fenster der Welle, Leiste zum Zurückholen im Preis-Chart
int     g_wHoehe=0;                   // so hoch war die Welle vor dem Ausblenden
bool    g_wSetzen=false;              // Fenster der Welle nach dem Laden zusammenklappen
ulong   g_wZeit=0;                    // wann die Höhe zuletzt gesetzt wurde
int     g_klId=0,g_klX=0,g_klY=0;     // letzter Klick
ulong   g_klZeit=0;

int KnopfVorgabe(void) { return((InpMinDash ? KN_DASH : 0)|(InpMinTab ? KN_TAB : 0)|(InpMinWelle ? KN_WELLE : 0)); }

//--- Der Zustand steht je Chart in einer globalen Variable des Terminals: Bits 0-7 Zustand, Bits 8-15 die Vorgaben von damals, darüber die Höhe
string KnopfName(void) { return(StringSubstr(PRAEFIX,0,StringLen(PRAEFIX)-1)+".Fenster."+IntegerToString(ChartID())); }

void KnopfMerken(void)
  {
   const int v=KnopfVorgabe();
   if(g_klein!=v || g_wHoehe>0)
      GlobalVariableSet(KnopfName(),(double)(g_klein+256*v+65536*(long)g_wHoehe));
   else
      if(GlobalVariableCheck(KnopfName()))
         GlobalVariableDel(KnopfName());
  }

void KnopfLaden(void)
  {
   const int v=KnopfVorgabe();
   double x=0.0;
   g_klein=v;
   g_wHoehe=0;
   if((InpKnopf || InpMenue) && GlobalVariableGet(KnopfName(),x) && x>=0.0)
     {
      const long z=(long)x;
      const int  neu=(int)((z>>8)&255)^v;                    // hier wurde seitdem die Einstellung geändert: Sie gilt vor dem alten Zustand
      g_klein=((int)(z&255)&~neu)|(v&neu);
      g_wHoehe=(int)(z>>16);
     }
   const int k=(InpKnopf ? 7 : 0);                         // was keinen Knopf hat, bleibt sichtbar
   g_klein=(g_klein&(k|MenueBits()))|(v&~k);
   g_wSetzen=Aus(KN_WELLE);
   g_wZeit=GetTickCount64();
  }

//--- malt einen Knopf: Strich = minimieren, kleines Fenster = wieder öffnen
void KnopfMalen(CLayer &l,const int x,const int y,const int g,const bool auf)
  {
   const uint cb=Pm(COL_TABBG,0),c=Pm(COL_TXT,0);
   const int  d=MathMax(1,(int)MathRound(1.3*g_dpi)),r=MathMax(2,(int)MathRound(g*0.24)),mx=x+(g-1)/2,my=y+(g-1)/2;
   l.Rect(x,y,x+g-1,y+g-1,Over(cb,Pm(C'120,123,134',55)));
   l.Frame(x,y,x+g-1,y+g-1,Over(cb,Pm(C'120,123,134',10)));
   if(auf)
     {
      for(int j=0; j<d; j++)
         l.Frame(mx-r+j,my-r+j,mx+r-j,my+r-j,c);
      l.Rect(mx-r,my-r,mx+r,my-r+d,c);
     }
   else
      l.Rect(mx-r,my,mx+r,my+d-1,c);
  }
int KnopfGroesse(const int zeile) { return(MathMax((int)MathRound(12*g_dpi),zeile-2)); }

//--- minimierte Tabelle oder ausgeblendete Welle: nur Titel und Knopf, die ganze Leiste lässt sich anklicken
void LeisteShow(CLayer &l,const string titel,const ENUM_CB_SIZE size,const int win)
  {
   uint a=0,b=0;
   TextSetFont("Trebuchet MS",-Pt(size),0,0);
   TextGetSize(titel,a,b);
   const int rx=(int)MathRound(6*g_dpi),rh=(int)b+2*(int)MathRound(2*g_dpi),g=(InpKnopf ? KnopfGroesse(rh) : 0);
   const int H=MathMax(rh,g+2)+2,W=(int)a+2*rx+(g>0 ? g+rx/2 : 0)+2;
   const uint cb=Pm(COL_TABBG,0);
   l.Alloc(W,H,cb);
   l.Frame(0,0,W-1,H-1,Over(cb,Pm(C'120,123,134',30)));
   TextOut(titel,rx+1,H/2,TA_LEFT|TA_VCENTER,l.px,W,H,ColorToARGB(COL_TXT,255),COLOR_FORMAT_XRGB_NOALPHA);
   if(g>0)
      KnopfMalen(l,W-g-2,(H-g)/2,g,true);
   for(int j=W*H-1; j>=0; j--)
      l.px[j]|=0xFF000000;
   l.kx=0;
   l.ky=0;
   l.kb=(g>0 ? W : 0);
   l.kh=H;
   l.Show(win,false);
  }

void Tooltip(CLayer &l,const string t)
  {
   if(l.tip==t)
      return;
   l.tip=t;
   ObjectSetString(0,l.obj,OBJPROP_TOOLTIP,t=="" ? "\n" : t);
  }

//--- Tabelle als ein Bild: eine oder mehrere Titelzeilen über alle Spalten, Zellen mittig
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

// klein = minimiert: nur eine Leiste mit dem kurzen Titel
void TabShow(CLayer &l,const string titel,const ENUM_CB_SIZE size,const bool klein,const string kurz)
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
   const int kg=(InpKnopf ? KnopfGroesse(rh) : 0);                        // Knopf rechts in der Titelzeile
   string tz[];
   const int zn=StringSplit(titel,'\n',tz),kz=(zn-1)*rh;                  // kz = Platz für weitere Titelzeilen
   int tb=0;
   for(int z=0; z<zn; z++)
     {
      TextGetSize(tz[z],a,b);
      tb=MathMax(tb,(int)a+(z==0 && kg>0 ? 2*(kg+ry) : 0));
     }
   const int fehlt=tb+2*rx+2-W;
   if(fehlt>0)
      for(int c=0; c<g_tCols; c++)
        {
         const int z=(fehlt+c)/g_tCols;
         cw[c]+=z;
         W+=z;
        }
   const int H=(rh+1)*(g_tRows+1)+1+kz;
   if(klein)
     {
      LeisteShow(l,kurz,size,InpLblPrice ? 0 : g_win);
      Tooltip(l,InpKnopf ? "Klicken zum Öffnen" : "");
      return;
     }
   const uint cb=Pm(COL_TABBG,0),cl=Over(cb,Pm(C'120,123,134',60)),cr=Over(cb,Pm(C'120,123,134',30));
   l.Alloc(W,H,cb);
   for(int r=0; r<=g_tRows; r++)
      l.Rect(0,(r+1)*(rh+1)+kz,W-1,(r+1)*(rh+1)+kz,cl);
   int x=0;
   for(int c=0; c<g_tCols; c++)
     {
      for(int r=0; r<g_tRows; r++)
        {
         const int j=r*g_tCols+c;
         if(g_tb[j]>=0)
            l.Rect(x+1,(r+1)*(rh+1)+1+kz,x+cw[c],(r+2)*(rh+1)-1+kz,Pm((color)g_tb[j],0));
        }
      x+=cw[c]+1;
      if(c<g_tCols-1)
         l.Rect(x,rh+1+kz,x,H-1,cl);
     }
   l.Frame(0,0,W-1,H-1,cr);
   for(int z=0; z<zn; z++)
      TextOut(tz[z],W/2,1+rh/2+z*rh,TA_CENTER|TA_VCENTER,l.px,W,H,ColorToARGB(COL_TXT,255),COLOR_FORMAT_XRGB_NOALPHA);
   x=0;
   for(int c=0; c<g_tCols; c++)
     {
      for(int r=0; r<g_tRows; r++)
        {
         const int j=r*g_tCols+c;
         if(g_tx[j]!="")
            TextOut(g_tx[j],x+1+cw[c]/2,(r+1)*(rh+1)+1+rh/2+kz,TA_CENTER|TA_VCENTER,l.px,W,H,ColorToARGB(g_tc[j],255),COLOR_FORMAT_XRGB_NOALPHA);
        }
      x+=cw[c]+1;
     }
   l.kx=W-kg-2;
   l.ky=1+(rh-kg)/2;
   l.kb=kg;
   l.kh=kg;
   if(kg>0)
      KnopfMalen(l,l.kx,l.ky,kg,false);
   for(int j=W*H-1; j>=0; j--)
      l.px[j]|=0xFF000000;            // Tabelle ist undurchsichtig
   l.Show(InpLblPrice ? 0 : g_win,false);
   Tooltip(l,"");
  }

// nx = linker Rand in Pixeln, falls die Tabelle ausweichen muss (-1 = normaler Platz)
void TabPlace(CLayer &l,const ENUM_CB_POS pos,const int win,const int nx)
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
//--- linke obere Ecke merken, damit Klicks auf den Knopf gefunden werden
   l.fen=win;
   l.x0=(pos==POS_OR || pos==POS_MR || pos==POS_UR ? cw-x-l.w : pos==POS_OM || pos==POS_UM ? x-l.w/2 : x);
   l.y0=(pos==POS_ML || pos==POS_MR ? y-l.h/2 : pos==POS_UL || pos==POS_UM || pos==POS_UR ? ch-y-l.h : y);
  }

//--- Lage einer Tabelle in Pixeln (linke obere Ecke)
void TabXY(const CLayer &l,const ENUM_CB_POS pos,const int cw,const int ch,int &x,int &y)
  {
   const int m=(int)MathRound(8*g_dpi),o=(int)MathRound(20*g_dpi);
   x=(pos==POS_OL || pos==POS_ML || pos==POS_UL ? m : pos==POS_OM || pos==POS_UM ? (cw-l.w)/2 : cw-m-l.w);
   y=(pos==POS_OL ? o : pos==POS_OM || pos==POS_OR ? m : pos==POS_ML || pos==POS_MR ? (ch-l.h)/2 : ch-m-l.h);
  }

//--- Knopf oder Leiste neben eine Tabelle rücken, die dort schon liegt. schritt: -1 nach links, 1 nach rechts
void Ausweichen(const int win,const int w,const int h,int &x,const int y,const int schritt)
  {
   const int m=(int)MathRound(8*g_dpi);
   for(int q=0; q<2; q++)
     {
      if(InpDashShow && g_lDash.fen==win && x<g_lDash.x0+g_lDash.w && g_lDash.x0<x+w && y<g_lDash.y0+g_lDash.h && g_lDash.y0<y+h)
         x=(schritt<0 ? g_lDash.x0-w-m : g_lDash.x0+g_lDash.w+m);
      if(InpTabShow && g_lTab.fen==win && x<g_lTab.x0+g_lTab.w && g_lTab.x0<x+w && y<g_lTab.y0+g_lTab.h && g_lTab.y0<y+h)
         x=(schritt<0 ? g_lTab.x0-w-m : g_lTab.x0+g_lTab.w+m);
     }
  }

//--- kleine Fläche mit der linken oberen Ecke auf x,y setzen, verankert links unten (Leiste) oder rechts oben (Knopf)
void Setzen(CLayer &l,const int win,const int x,const int y,const bool unten)
  {
   const int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0),ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,win);
   ObjectSetInteger(0,l.obj,OBJPROP_CORNER,unten ? CORNER_LEFT_LOWER : CORNER_RIGHT_UPPER);
   ObjectSetInteger(0,l.obj,OBJPROP_ANCHOR,unten ? ANCHOR_LEFT_LOWER : ANCHOR_RIGHT_UPPER);
   ObjectSetInteger(0,l.obj,OBJPROP_XDISTANCE,unten ? x : cw-x-l.w);
   ObjectSetInteger(0,l.obj,OBJPROP_YDISTANCE,unten ? ch-y-l.h : y);
   l.fen=win;
   l.x0=x;
   l.y0=y;
  }

//--- Knopf im Fenster der Welle oder, wenn sie ausgeblendet ist, die Leiste links unten im Preis-Chart
void KnopfWelle(void)
  {
   if(g_win<1)
      return;
   const bool weg=Aus(KN_WELLE);
   const int  cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0),m=(int)MathRound(8*g_dpi);
   if(weg && InpKnopf && !Aus(0))
     {
      if(ObjectFind(0,g_lLeiste.obj)<0)
        {
         g_lLeiste.tip="VuManChu Cipher B wieder einblenden";
         LeisteShow(g_lLeiste,"VuManChu Cipher B",SZ_SMALL,0);
        }
      const int y=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0)-m-g_lLeiste.h;
      int x=m+(g_win-1)*(g_lLeiste.w+m);                   // je Fenster ein eigener Platz, falls mehrere ausgeblendet sind
      Ausweichen(0,g_lLeiste.w,g_lLeiste.h,x,y,1);
      Setzen(g_lLeiste,0,x,y,true);
     }
   else
      if(ObjectFind(0,g_lLeiste.obj)>=0)
         ObjectDelete(0,g_lLeiste.obj);
   if(!weg && InpKnopf)
     {
      if(ObjectFind(0,g_lKnopf.obj)!=g_win)
        {
         const int g=(int)MathRound(17*g_dpi);
         g_lKnopf.tip="VuManChu Cipher B ausblenden (zurück mit der Leiste links unten)";
         g_lKnopf.Alloc(g,g,Pm(COL_TABBG,0));
         KnopfMalen(g_lKnopf,0,0,g,false);
         for(int j=g*g-1; j>=0; j--)
            g_lKnopf.px[j]|=0xFF000000;
         g_lKnopf.kx=0;
         g_lKnopf.ky=0;
         g_lKnopf.kb=g;
         g_lKnopf.kh=g;
         g_lKnopf.Show(g_win,false);
        }
      const int y=(int)MathRound(4*g_dpi);
      int x=cw-y-g_lKnopf.w;
      Ausweichen(g_win,g_lKnopf.w,g_lKnopf.h,x,y,-1);
      Setzen(g_lKnopf,g_win,x,y,false);
     }
   else
      if(ObjectFind(0,g_lKnopf.obj)>=0)
         ObjectDelete(0,g_lKnopf.obj);
  }

//--- beide Tabellen platzieren; passen sie nicht übereinander, rückt die Backtest-Tabelle neben das Dashboard
void PlaceTabs(void)
  {
   const int win=(InpLblPrice ? 0 : g_win);
   if(InpDashShow)
      TabPlace(g_lDash,InpDashPos,win,-1);
   if(InpTabShow)
     {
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
   KnopfWelle();
   MenuePlatz();
  }

//--- Fenster der Welle zusammenklappen oder wieder öffnen
void WelleHoehe(void)
  {
   if(g_win<1)
      return;
   const int h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,g_win);
   if(Aus(KN_WELLE))
     {
      if(h>=KN_OFFEN)
         g_wHoehe=h;                  // so hoch wird sie beim Zurückholen wieder
      ChartSetInteger(0,CHART_HEIGHT_IN_PIXELS,g_win,0);
     }
   else
     {
      int ges=0;
      for(int w=(int)ChartGetInteger(0,CHART_WINDOWS_TOTAL)-1; w>=0; w--)
         ges+=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,w);
      ChartSetInteger(0,CHART_HEIGHT_IN_PIXELS,g_win,MathMax(KN_OFFEN,MathMin(g_wHoehe>=KN_OFFEN ? g_wHoehe : ges*3/10,ges*7/10)));
      g_wHoehe=0;
     }
   g_wZeit=GetTickCount64();
  }

//--- nach dem Laden zusammenklappen. Zieht der Nutzer das Fenster selbst auf oder ganz zu, oder kommt es zugeklappt
//    aus einer Vorlage, gilt es als offen oder ausgeblendet. h = Höhe jetzt
void WellePruefen(const int h)
  {
   const bool weg=Aus(KN_WELLE);
   if(g_wSetzen)
     {
      g_wSetzen=false;
      WelleHoehe();
      KnopfMerken();
      return;
     }
   if((weg ? h<KN_OFFEN : h>=10) || GetTickCount64()-g_wZeit<1500)
      return;
   if(weg)
     {
      const bool alles=Aus(0);
      g_klein&=~(KN_WELLE|KN_ALLES);  // von Hand aufgezogen: alles ist wieder da
      if(alles)
         AnzeigeNeu();
     }
   else
      g_klein|=KN_WELLE;
   g_wHoehe=0;
   KnopfMerken();
   KnopfWelle();
  }

//--- liegt der Klick auf dem Knopf dieser Fläche? x,y zählen ab der linken oberen Ecke des ganzen Charts
bool Getroffen(const CLayer &l,const int x,const int y)
  {
   if(l.kb<1 || (l.fen>0 && Aus(KN_WELLE)))
      return(false);
   const int r=(int)MathRound(3*g_dpi);                    // knapp daneben zählt auch
   const int kx=l.x0+l.kx,ky=l.y0+l.ky+(l.fen>0 ? (int)ChartGetInteger(0,CHART_WINDOW_YDISTANCE,l.fen) : 0);
   return(x>=kx-r && x<kx+l.kb+r && y>=ky-r && y<ky+l.kh+r);
  }

//+------------------------------------------------------------------+
//| Klick auf ein Signal öffnet seine Box                            |
//+------------------------------------------------------------------+
void BoxZu(const int n)
  {
   g_pos[n].auf=false;
   if((g_pos[n].shown&16)!=0)
      ObjectDelete(0,PosName(n)+"e");
   if((g_pos[n].shown&32)!=0)
      for(int j=0; j<3; j++)
         ObjectDelete(0,PosName(n)+IntegerToString(j));
   g_pos[n].shown&=~48;
  }

void AlleZu(void)
  {
   for(int j=0; j<g_aufN; j++)
      BoxZu(g_auf[j]);
   g_aufN=0;
  }

//--- liegt x,y auf einem Bild, das an der Kerze k hängt? lift = Abstand zur Kerze, der zum Bild gehört
bool AufBild(const SView &v,const int k,const double preis,const bool unten,const int im,const int lift,const int x,const int y)
  {
   if(im<0)
      return(false);
   const int    r=(int)MathRound(2*g_dpi),h=g_img[im].h-lift;
   const double xm=Xi(v,k+g_off),y0=Yv(v,preis),ya=(unten ? y0+lift : y0-lift-h);
   return(MathAbs(x-xm)<=g_img[im].w/2.0+r && y>=ya-r && y<=ya+h+r);
  }

//--- Nummer der Box zu dem Signal, auf das geklickt wurde (-1 = keines)
int SignalBei(const int x,const int y)
  {
   const int a=MathMax(0,g_posN-MAXLABELS),win=(InpLblPrice ? 0 : g_win);
   SView v;
   int yw=y;
   if(win>0)
      yw-=(int)ChartGetInteger(0,CHART_WINDOW_YDISTANCE,win);
   if(GetView(win,v) && yw>=0 && yw<v.h)
      for(int j=g_labN-1; j>=MathMax(0,g_labN-MAXLABELS); j--)
        {
         if(!g_lab[j].da || !AufBild(v,ArrayBsearch(gT,g_lab[j].t),g_lab[j].y,g_lab[j].buy,g_lab[j].im,g_lab[j].lift,x,yw))
            continue;
         for(int n=g_posN-1; n>=a && gT[g_pos[n].sig]>=g_lab[j].ts; n--)
            if(gT[g_pos[n].sig]==g_lab[j].ts && (g_pos[n].dir==1)==g_lab[j].buy)
               return(n);
        }
   if(!GetView(0,v) || y>=v.h)
      return(-1);
   for(int n=g_posN-1; n>=a; n--)
     {
      const int  k=g_pos[n].left-1;
      const bool u=(g_pos[n].dir==1);
      if((g_pos[n].shown&8)!=0 && AufBild(v,k,u ? gL[k] : gH[k],u,g_pos[n].hk,g_pos[n].hl,x,y))
         return(n);
     }
   return(-1);
  }

//--- true = eine Box wurde geöffnet oder geschlossen
bool BoxKlick(const int x,const int y)
  {
   if(InpKlick==KL_AUS || !g_boxNeu || Aus(0))
      return(false);
   const int n=SignalBei(x,y);
   if(n<0 || (!g_pos[n].auf && n==g_posN-1 && InpBoxArt!=BOX_LABELS && !Aus(KN_BOX)))
      return(false);                  // die aktuelle Box ist schon offen
   if(g_pos[n].auf)
     {
      BoxZu(n);
      int m=0;
      for(int j=0; j<g_aufN; j++)
         if(g_auf[j]!=n)
            g_auf[m++]=g_auf[j];
      g_aufN=m;
     }
   else
     {
      if(InpKlick==KL_EINE || g_aufN>=30)
         AlleZu();
      ArrayResize(g_auf,g_aufN+1,32);
      g_auf[g_aufN++]=n;
      g_pos[n].auf=true;
     }
   g_boxDirty=true;
   return(true);
  }

//+------------------------------------------------------------------+
//| Knopfleiste: Teile der Anzeige ein- und ausblenden               |
//+------------------------------------------------------------------+
CLayer g_lMenue;
string g_mnBild="";                   // was zuletzt gemalt wurde
int    g_mnX[8],g_mnB[8],g_mnN=0;     // rechter Rand und Bit je Knopf

//--- welche Teile haben einen Knopf? Alles andere darf nicht ausgeblendet bleiben
int MenueBits(void)
  {
   if(!InpMenue)
      return(0);
   return((InpMnSig ? KN_SIG : 0)|(InpMnBox && InpPosShow ? KN_BOX : 0)|(InpMnTm && InpTmShow ? KN_TM : 0)|(InpMnZone && g_smcZeig ? KN_ZONE : 0)|(InpMnAlles ? KN_ALLES : 0));
  }

void MenueMalen(void)
  {
   const int bits=MenueBits();
   if(bits==0 || g_win<0)
      return;
   const string bild=IntegerToString(g_klein&(KN_SIG|KN_BOX|KN_TM|KN_ZONE|KN_ALLES));
   if(bild==g_mnBild && ObjectFind(0,g_lMenue.obj)>=0)
      return;
   const int    b[5]={KN_SIG,KN_BOX,KN_TM,KN_ZONE,KN_ALLES};
   const string na[5]={"Signale","Box","Zeit","Zonen","Alles aus"};
   const bool   weg=Aus(0);
   string t[8];
   int    w[8];
   g_mnN=0;
   TextSetFont("Trebuchet MS",-Pt(InpMnSize),0,0);
   const int rx=(int)MathRound(6*g_dpi),pu=(int)MathRound(6*g_dpi);       // pu = Platz für den Punkt vor dem Namen
   uint x=0,y=0,hoch=0;
   int  W=1;
   for(int j=(weg ? 4 : 0); j<5; j++)
     {
      if((bits&b[j])==0)
         continue;
      t[g_mnN]=(weg ? "VMC + SMC Kombi einblenden" : na[j]);
      TextGetSize(t[g_mnN],x,y);
      hoch=MathMax(hoch,y);
      w[g_mnN]=(int)x+2*rx+(b[j]==KN_ALLES ? 0 : pu+rx/2);
      W+=w[g_mnN]+1;
      g_mnX[g_mnN]=W;
      g_mnB[g_mnN]=b[j];
      g_mnN++;
     }
   const int  H=(int)hoch+2*(int)MathRound(3*g_dpi)+2;
   const uint cb=Pm(COL_TABBG,0),cl=Over(cb,Pm(C'120,123,134',30));
   g_lMenue.tip=(weg ? "Klicken, um VMC + SMC Kombi wieder zu zeigen" : "Klicken zum Aus- und Einblenden (Alarme laufen weiter)");
   g_lMenue.Alloc(W,H,cb);
   g_lMenue.Frame(0,0,W-1,H-1,cl);
   for(int j=0; j<g_mnN; j++)
     {
      const int  l=g_mnX[j]-w[j]-1,an=((g_klein&g_mnB[j])==0);
      const bool pt=(g_mnB[j]!=KN_ALLES);
      if(j<g_mnN-1)
         g_lMenue.Rect(g_mnX[j]-1,0,g_mnX[j]-1,H-1,cl);
      if(pt)
        {
         g_lMenue.CovDisc(l+rx+pu/2.0,(H-1)/2.0,pu/2.0-0.5);
         g_lMenue.CovPaint(Pm(an ? COL_POS : C'90,94,106',0));
        }
      TextOut(t[j],l+rx+(pt ? pu+rx/2 : 0),H/2,TA_LEFT|TA_VCENTER,g_lMenue.px,W,H,ColorToARGB(an || weg ? COL_TXT : C'120,123,134',255),COLOR_FORMAT_XRGB_NOALPHA);
     }
   for(int j=W*H-1; j>=0; j--)
      g_lMenue.px[j]|=0xFF000000;
   g_lMenue.kx=0;
   g_lMenue.ky=0;
   g_lMenue.kb=W;
   g_lMenue.kh=H;
   ObjectSetString(0,g_lMenue.obj,OBJPROP_TOOLTIP,g_lMenue.tip);
   if(g_lMenue.Show(0,false))
      g_mnBild=bild;
  }

//--- Platz im Preis-Chart: an der gewählten Ecke, neben oder über einer Tabelle, die dort schon liegt
void MenuePlatz(void)
  {
   MenueMalen();
   if(g_mnN<1 || ObjectFind(0,g_lMenue.obj)<0)
      return;
   const int  cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0),ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0),m=(int)MathRound(8*g_dpi);
   const bool re=(InpMnPos==POS_OR || InpMnPos==POS_MR || InpMnPos==POS_UR),un=(InpMnPos==POS_UL || InpMnPos==POS_UM || InpMnPos==POS_UR);
   int x,y;
   TabXY(g_lMenue,InpMnPos,cw,ch,x,y);
   y+=(un ? -1 : 1)*(MathMax(1,g_win)-1)*(g_lMenue.h+m/2);                // je Fenster ein eigener Platz, falls mehrere geladen sind
   const int x0=x;
   if(InpMnPos==POS_UL && ObjectFind(0,g_lLeiste.obj)>=0)
      x=g_lLeiste.x0+g_lLeiste.w+m;
   if(!Aus(0))
      Ausweichen(0,g_lMenue.w,g_lMenue.h,x,y,re ? -1 : 1);
   if(x<0 || x+g_lMenue.w>cw)         // daneben ist kein Platz: über oder unter die Tabellen
     {
      x=MathMax(0,x0);
      for(int q=0; q<2; q++)
        {
         if(InpDashShow && g_lDash.fen==0 && x<g_lDash.x0+g_lDash.w && g_lDash.x0<x+g_lMenue.w && y<g_lDash.y0+g_lDash.h && g_lDash.y0<y+g_lMenue.h)
            y=(un ? g_lDash.y0-g_lMenue.h-m/2 : g_lDash.y0+g_lDash.h+m/2);
         if(InpTabShow && g_lTab.fen==0 && x<g_lTab.x0+g_lTab.w && g_lTab.x0<x+g_lMenue.w && y<g_lTab.y0+g_lTab.h && g_lTab.y0<y+g_lMenue.h)
            y=(un ? g_lTab.y0-g_lMenue.h-m/2 : g_lTab.y0+g_lTab.h+m/2);
        }
     }
   Setzen(g_lMenue,0,x,MathMax(0,MathMin(ch-g_lMenue.h,y)),true);
  }

//--- nach dem Ein- oder Ausblenden alles neu zeichnen lassen
void AnzeigeNeu(void)
  {
   AlleZu();
   for(int n=0; n<g_posN; n++)
      g_pos[n].fertig=false;
   g_posAb=0;
   g_objDirty=true;
   g_boxDirty=true;
   g_tabDirty=true;
   g_vBox.w=0;
   if(Aus(0))
     {
      ObjectDelete(0,g_lDash.obj);
      ObjectDelete(0,g_lTab.obj);
     }
  }

//--- welcher Knopf der Leiste wurde getroffen? (0 = keiner)
int MenueKlick(const int x,const int y)
  {
   if(MenueBits()==0 || g_mnN<1 || !Getroffen(g_lMenue,x,y))
      return(0);
   for(int j=0; j<g_mnN; j++)
      if(x-g_lMenue.x0<g_mnX[j])
         return(g_mnB[j]);
   return(g_mnB[g_mnN-1]);
  }

void Klick(const int id,const int x,const int y)
  {
//--- MT5 kann denselben Klick zweimal melden: einmal für den Chart und einmal für das Objekt
   const ulong jetzt=GetTickCount64();
   if(id!=g_klId && jetzt-g_klZeit<500 && x==g_klX && y==g_klY)
      return;
   g_klId=id;
   g_klX=x;
   g_klY=y;
   g_klZeit=jetzt;
   const int mb=MenueKlick(x,y);
   if(mb!=0)
     {
      const bool alt=Aus(KN_WELLE);
      g_klein^=mb;
      AnzeigeNeu();
      if(Aus(KN_WELLE)!=alt)
        {
         g_wSetzen=false;
         WelleHoehe();
        }
      if(Aus(KN_TM))
         TimerWeg();
      KnopfMerken();
      Paint(true);
      PlaceTabs();
      ChartRedraw(0);
      return;
     }
   if(Aus(0))
      return;
   int was=0;
   if(InpDashShow && Getroffen(g_lDash,x,y))
      was=KN_DASH;
   else
      if(InpTabShow && Getroffen(g_lTab,x,y))
         was=KN_TAB;
      else
         if((g_klein&KN_WELLE)!=0 ? Getroffen(g_lLeiste,x,y) : Getroffen(g_lKnopf,x,y))
            was=KN_WELLE;
   if(was==0)
     {
      if(BoxKlick(x,y))
        {
         Paint(true);
         ChartRedraw(0);
        }
      return;
     }
   g_klein^=was;
   if(was==KN_WELLE)
     {
      g_wSetzen=false;
      WelleHoehe();
      KnopfWelle();
     }
   else
      g_tabDirty=true;
   KnopfMerken();
   Paint(true);
   ChartRedraw(0);
  }

string Join(const string a,const string b) { return(a=="" ? b : a+", "+b); }

void DrawTables(void)
  {
   if(InpDashShow)
     {
      string l="",s="";
      if(g_sigBuySmall)
         l=Join(l,"Small");
      if(g_sigBuyBig)
         l=Join(l,"Big");
      if(g_sigBuyDiv)
         l=Join(l,"Div");
      if(g_sigGold)
         l=Join(l,"Gold");
      if(g_sigSomL)
         l=Join(l,"Sommi");
      if(g_sigSelSmall)
         s=Join(s,"Small");
      if(g_sigSelBig)
         s=Join(s,"Big");
      if(g_sigSelDiv)
         s=Join(s,"Div");
      if(g_sigSomS)
         s=Join(s,"Sommi");
      string sl;
      switch(g_slMode)
        {
         case SLM_SWING: sl="Swing "+IntegerToString(g_slLen)+(InpSlAtrBuf>0.0 ? " + "+Zahl(InpSlAtrBuf,4)+" ATR" : ""); break;
         case SLM_SIG:   sl=Zahl(g_slMult,4)+"x Hoch/Tief der Signalkerze"; break;
         case SLM_SLEN:  sl=Zahl(g_slMult,4)+"x Länge der Signalkerze"; break;
         case SLM_ELEN:  sl=Zahl(g_slMult,4)+"x Länge der Einstiegskerze"; break;
         default:        sl=Zahl(g_slMult,4)+"x ATR "+IntegerToString(g_slAtrLen)+" ("+TfName(g_slAtrTF)+")"; break;
        }
      if(g_regel==SMC_HTF && InpHzSl!=HZS_NORMAL)
         sl=(InpHzSl==HZS_ZONE ? "hinter der Zone" : "der weitere von "+sl+" und Zone");
      const string kopf="VMC + SMC – Long: "+(l=="" ? "aus" : l)+" | Short: "+(s=="" ? "aus" : s)
                        +(InpQqeUse ? " | QQE: "+(InpQqeMode==QQE_BALKEN ? "Balken" : "0-Linie") : "")+" | SMC: "+SmcRegel()+" | SL: "+sl
                        +(InpPreset==PS_AUS ? "" : " | Preset: "+PresetName())+(InpSlMinPct>0.0 ? " | min. "+Zahl(InpSlMinPct,4)+" %" : "")+(g_fAn ? "\n"+FilterText() : "")+(g_vsRech ? "\n"+SerieText() : "");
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
         TabSet(0,"Boxen 1:"+Zahl(g_posRR,4),COL_YELLOW);
         TabSet(1,IntegerToString(g_pN),COL_TXT);
         TabSet(2,IntegerToString(g_pWin),COL_TXT);
         TabSet(3,g_pN>0 ? DoubleToString((double)g_pWin/g_pN*100.0,1)+" %" : "–",COL_TXT);
         TabSet(4,Zahl(g_pSum,2),c);
         TabSet(5,g_pN>0 ? Zahl(r100,1) : "–",c);
         TabRow();
         TabSet(0,InpKosten==KO_SPREAD ? "nach Spread" : "nach Gebühren",COL_YELLOW);
         TabSet(1,InpKosten==KO_SPREAD ? Zahl(g_spread,_Digits) : Zahl(InpFeePct,4)+" %",COL_TXT);
         TabSet(4,Zahl(ns,2),c2);
         TabSet(5,g_pN>0 ? Zahl(n100,1) : "–",c2);
        }
      TabShow(g_lDash,kopf,InpDashSize,(g_klein&KN_DASH)!=0,"VMC + SMC – Dashboard");
     }
   if(InpTabShow)
     {
      const string nam[10]={"Buy klein","BUY","BUY Div","GOLD","Sommi Long","Sell klein","SELL","SELL Div","Sommi Short","Gesamt"};
      const bool   an[10]={g_sigBuySmall,g_sigBuyBig,g_sigBuyDiv,g_sigGold,g_sigSomL,g_sigSelSmall,g_sigSelBig,g_sigSelDiv,g_sigSomS,true};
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
      TabShow(g_lTab,"Backtest je Signal (ohne Gebühren, SL = -1R)",InpTabSize,(g_klein&KN_TAB)!=0,"Backtest je Signal");
     }
   PlaceTabs();
  }

//+------------------------------------------------------------------+
//| Steuerung der Anzeige                                            |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Kerzen-Countdown                                                 |
//+------------------------------------------------------------------+
struct STimer
  {
   ENUM_TIMEFRAMES   tf;
   int               sec;
   int               rot,orange,gruen;      // Ampel-Zeiten in Sekunden
  };
STimer  g_tm[];                       // Zeilen von oben nach unten: größte Zeitebene zuerst
CLayer  g_lTimer;
string  g_tmBild="";                  // was gerade gezeichnet ist
bool    g_tmVorn=false;               // neue Zeichnungen liegen darüber: wieder nach vorn holen
int     g_tmX=-1,g_tmY=-1;

bool LiesTf(string t,ENUM_TIMEFRAMES &tf)
  {
   const ENUM_TIMEFRAMES alle[21]={PERIOD_M1,PERIOD_M2,PERIOD_M3,PERIOD_M4,PERIOD_M5,PERIOD_M6,PERIOD_M10,PERIOD_M12,PERIOD_M15,PERIOD_M20,PERIOD_M30,
                                   PERIOD_H1,PERIOD_H2,PERIOD_H3,PERIOD_H4,PERIOD_H6,PERIOD_H8,PERIOD_H12,PERIOD_D1,PERIOD_W1,PERIOD_MN1};
   StringReplace(t," ","");
   StringToUpper(t);
   if(t=="MN")
      t="MN1";
   for(int j=0; j<21; j++)
      if(TfName(alle[j])==t)
        {
         tf=alle[j];
         return(true);
        }
   return(false);
  }

void TimerZeile(const ENUM_TIMEFRAMES tf)
  {
   const int n=ArraySize(g_tm),sec=PeriodSeconds(tf);
   int p=0;
   for(int j=0; j<n; j++)
     {
      if(g_tm[j].tf==tf)
         return;
      if(g_tm[j].sec>sec)
         p=j+1;
     }
   ArrayResize(g_tm,n+1);
   for(int j=n; j>p; j--)
      g_tm[j]=g_tm[j-1];
   g_tm[p].tf=tf;
   g_tm[p].sec=sec;
   g_tm[p].rot=InpTmRot;
   g_tm[p].orange=InpTmOrange;
   g_tm[p].gruen=InpTmGruen;
  }

void TimerInit(void)
  {
   ArrayResize(g_tm,0);
   g_tmBild="";
   if(!InpTmShow)
      return;
   TimerZeile(_Period);
   string t[],z[];
   ENUM_TIMEFRAMES tf=PERIOD_M1;
   const int n=StringSplit(InpTmListe,',',t);
   for(int j=0; j<n; j++)
     {
      if(LiesTf(t[j],tf))
         TimerZeile(tf);
      else
         if(t[j]!="")
            Print("Countdown: Zeitebene \"",t[j],"\" unbekannt, möglich sind M1 bis MN1");
     }
   const int m=StringSplit(InpTmEigene,';',t);
   for(int j=0; j<m; j++)
     {
      const int g=StringFind(t[j],"=");
      if(g<1 || !LiesTf(StringSubstr(t[j],0,g),tf))
         continue;
      const int a=StringSplit(StringSubstr(t[j],g+1),'/',z);
      for(int q=ArraySize(g_tm)-1; q>=0; q--)
         if(g_tm[q].tf==tf)
           {
            if(a>0)
               g_tm[q].rot=(int)StringToInteger(z[0]);
            if(a>1)
               g_tm[q].orange=(int)StringToInteger(z[1]);
            if(a>2)
               g_tm[q].gruen=(int)StringToInteger(z[2]);
           }
     }
  }

//--- Restzeit der laufenden Kerze in Sekunden. Zählt auch ohne neue Kurse weiter.
//    Kerzen bis D1 beginnen bei vollen Vielfachen der Serverzeit, Wochen am Sonntag, Monate am Ersten.
long TimerRest(const STimer &z,const datetime jetzt)
  {
   const long t=(long)jetzt;
   if(t<=0 || z.sec<=0)
      return(0);
   if(z.tf==PERIOD_MN1)
     {
      MqlDateTime d;
      TimeToStruct(jetzt,d);
      d.mon++;
      if(d.mon>12)
        {
         d.mon=1;
         d.year++;
        }
      d.day=1;
      d.hour=0;
      d.min=0;
      d.sec=0;
      return((long)StructToTime(d)-t);
     }
   return(z.sec-(z.tf==PERIOD_W1 ? t-3*86400 : t)%z.sec);
  }

string TimerText(const long r)
  {
   if(InpTmFmt==TMF_HMS || (InpTmFmt==TMF_AUTO && r>=3600))
      return(StringFormat("%02d:%02d:%02d",(int)(r/3600),(int)(r%3600/60),(int)(r%60)));
   return(StringFormat("%02d:%02d",(int)(r/60),(int)(r%60)));
  }

color TimerFarbe(const STimer &z,const long r,const bool chart)
  {
   if(InpTmAmpel && (chart || !InpTmAmpelNur))
     {
      if(r<=z.orange)
         return(InpTmColOr);
      if(r<=z.rot)
         return(InpTmColRot);
      long lang=z.sec;
      if(z.tf==PERIOD_MN1)            // Monate sind verschieden lang: Anfang über die Serverzeit bestimmen
        {
         MqlDateTime d;
         TimeToStruct(TimeTradeServer(),d);
         lang=r+(d.day-1)*86400+d.hour*3600+d.min*60+d.sec;
        }
      if(lang-r<z.gruen)
         return(InpTmColGr);
     }
   return(chart ? InpTmCol : InpTmCol2);
  }

void TimerWeg(void)
  {
   if(g_tmBild=="")
      return;
   ObjectDelete(0,g_lTimer.obj);
   g_tmBild="";
  }

//--- true = am Bild hat sich etwas geändert
bool TimerMalen(void)
  {
   const int n=ArraySize(g_tm);
   if(!InpTmShow || !g_draw || g_win<0 || g_n<10 || n<1)
      return(false);
   if(Aus(KN_TM))
     {
      const bool da=(g_tmBild!="");
      TimerWeg();
      return(da);
     }
   SView v;
   if(!GetView(0,v))
      return(false);
   const double xl=Xi(v,v.total-1);                        // laufende Kerze
   if(xl>v.w)
     {
      const bool da=(g_tmBild!="");
      TimerWeg();                     // zurückgescrollt: die laufende Kerze ist nicht im Bild
      return(da);
     }
//--- Texte
   const datetime jetzt=TimeTradeServer();
   string na[],ti[],bild="";
   color  fa[];
   int    nw[],c=0,mn=0,mt=0,th=0;
   ArrayResize(na,n);
   ArrayResize(ti,n);
   ArrayResize(fa,n);
   ArrayResize(nw,n);
   TextSetFont("Arial Bold",-10*MathMax(6,MathMin(40,InpTmPt)),0,0);
   uint a=0,b=0;
   const string tr=(InpTmName ? " - " : "");
   int  sw=0;
   if(tr!="")
     {
      TextGetSize(tr,a,b);
      sw=(int)a;
     }
   for(int j=0; j<n; j++)
     {
      const bool chart=(g_tm[j].tf==_Period);
      const long r=TimerRest(g_tm[j],jetzt);
      if(chart)
         c=j;
      na[j]=(chart ? InpTmPfeil : "")+(InpTmName ? TfName(g_tm[j].tf) : "");
      ti[j]=TimerText(r);
      fa[j]=TimerFarbe(g_tm[j],r,chart);
      bild+=na[j]+ti[j]+(string)(int)fa[j]+"|";
      a=0;
      if(na[j]!="")
         TextGetSize(na[j],a,b);
      nw[j]=(int)a;
      mn=MathMax(mn,nw[j]);
      TextGetSize(ti[j],a,b);
      mt=MathMax(mt,(int)a);
      th=MathMax(th,(int)b);
     }
//--- Maße
   const int  d=(int)MathRound(g_dpi),px=4*d,py=d,gap=(InpTmArt==TMA_EINE ? 0 : 2*d),ra=(InpTmArt==TMA_RAHMEN ? 3*d : 0);
   const int  zh=th+2*py+(InpTmArt==TMA_EINE ? 0 : 2*d),rd=(InpTmArt==TMA_EINE ? d : 0);
   const int  W=mn+sw+mt+2*px+2*d+2*ra,H=n*zh+(n-1)*gap+2*ra+2*rd,cy=ra+rd+c*(zh+gap)+zh/2;
   bool neu=false;
   if(bild!=g_tmBild || ObjectFind(0,g_lTimer.obj)<0)
     {
      const uint bg=Pm(InpTmBg,0);
      g_lTimer.tip="Restzeit bis zum Kerzenschluss (Serverzeit)";
      g_lTimer.Alloc(W,H,InpTmArt==TMA_BOXEN ? 0 : bg);
      if(InpTmArt!=TMA_BOXEN)
         TimerRahmen(0,0,W-1,H-1,d,InpTmArt==TMA_RAHMEN ? InpTmAussen : InpTmGold);
      for(int j=0; j<n; j++)
        {
         const int y=ra+rd+j*(zh+gap),x=ra+d+px+mn;
         if(InpTmArt!=TMA_EINE)
           {
            if(InpTmArt==TMA_BOXEN)
               for(int q=y; q<y+zh; q++)
                  ArrayFill(g_lTimer.px,q*W,W,bg);
            TimerRahmen(ra,y,W-1-ra,y+zh-1,d,j==c ? InpTmGold : InpTmGrau);
           }
         const uint cn=ColorToARGB(j==c ? InpTmCol : InpTmCol2,255);
         if(na[j]!="")
            TextOut(na[j],x-nw[j],y+zh/2,TA_LEFT|TA_VCENTER,g_lTimer.px,W,H,cn,COLOR_FORMAT_XRGB_NOALPHA);
         if(tr!="")
            TextOut(tr,x,y+zh/2,TA_LEFT|TA_VCENTER,g_lTimer.px,W,H,cn,COLOR_FORMAT_XRGB_NOALPHA);
         TextOut(ti[j],x+sw,y+zh/2,TA_LEFT|TA_VCENTER,g_lTimer.px,W,H,ColorToARGB(fa[j],255),COLOR_FORMAT_XRGB_NOALPHA);
         for(int q=y*W; q<(y+zh)*W; q++)
            g_lTimer.px[q]|=0xFF000000;
        }
      if(InpTmArt!=TMA_BOXEN)
         for(int q=W*H-1; q>=0; q--)
            g_lTimer.px[q]|=0xFF000000;
      if(ObjectFind(0,g_lTimer.obj)<0)
         g_tmX=-1;
      if(!g_lTimer.Show(0,false))
         return(false);
      g_tmBild=bild;
      neu=true;
     }
   if(g_tmVorn)
     {
      g_lTimer.Front(0);
      g_tmVorn=false;
      g_tmX=-1;
      neu=true;
     }
//--- Platz: neben der laufenden Kerze, auf Wunsch auch neben der aktuellen Box
   const int m=(int)MathRound(6*g_dpi);
   double xs=xl+v.bw/2.0+MathMax(0,InpTmAbst);
   if(InpTmPos==TMP_AUTO && g_aktRand>0)
      xs=MathMax(xs,g_aktRand+m);
   if(InpTmRand)
     {
      if(ChartGetInteger(0,CHART_SHIFT)==0)
         ChartSetInteger(0,CHART_SHIFT,true);
      //--- der Rand wird nur breiter, nie schmaler, und höchstens halb so breit wie der Chart
      const double pr=MathMin(50.0,MathCeil((xs-xl+W+m)*100.0/v.w));
      if(v.first<v.vis && pr>ChartGetDouble(0,CHART_SHIFT_SIZE)+0.5)
         ChartSetDouble(0,CHART_SHIFT_SIZE,pr);
     }
   const int x=MathMax(0,InpTmPos==TMP_RECHTS ? v.w-W-m : (int)MathMin(xs,v.w-W-m));
   int y=(int)MathRound(Yv(v,gC[g_n-1]))-cy;
   if(InpDashShow && g_lDash.fen==0)
      y=TimerFrei(g_lDash,x,y,W,H,v.h);
   if(InpTabShow && g_lTab.fen==0)
      y=TimerFrei(g_lTab,x,y,W,H,v.h);
   y=MathMax(0,MathMin(v.h-H,y));
   if(x!=g_tmX || y!=g_tmY)
     {
      ObjectSetInteger(0,g_lTimer.obj,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,g_lTimer.obj,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0,g_lTimer.obj,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(0,g_lTimer.obj,OBJPROP_YDISTANCE,y);
      g_tmX=x;
      g_tmY=y;
      neu=true;
     }
   return(neu);
  }

void TimerRahmen(const int x1,const int y1,const int x2,const int y2,const int dick,const color c)
  {
   const uint p=Pm(c,0);
   for(int j=0; j<dick; j++)
      g_lTimer.Frame(x1+j,y1+j,x2-j,y2-j,p);
  }

//--- liegt der Countdown über einer Tabelle, rückt er darunter oder darüber
int TimerFrei(const CLayer &l,const int x,const int y,const int w,const int h,const int hoch)
  {
   if(x>=l.x0+l.w || l.x0>=x+w || y>=l.y0+l.h || l.y0>=y+h)
      return(y);
   const int m=(int)MathRound(4*g_dpi),u=l.y0+l.h+m,o=l.y0-h-m;
   const bool gu=(u+h<=hoch),go=(o>=0);
   if(!gu && !go)
      return(y);
   return(gu && (!go || u-y<=y-o) ? u : o);
  }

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
   for(int j=0; j<g_wegN; j++)
      if(g_weg[j].da)
        {
         ObjectDelete(0,g_pre+"W"+IntegerToString(g_weg[j].id));
         g_weg[j].da=false;
         g_weg[j].id=g_labId++;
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
               PlotIndexSetInteger(28,PLOT_LINE_WIDTH,MathMax(1,(1<<v.scale)-1));
               neu=true;
              }
         g_vOsc=v;
         g_oscDirty=false;
         g_tOsc=jetzt;
        }
     }
   WellePruefen(v.h);
//--- Labels und Boxen
   if(g_objDirty)
     {
      g_objDirty=SyncLabels();
      neu=true;
     }
   if((InpPosShow || g_smcZeig || g_emaZeig) && GetView(0,v))
     {
      const bool gleich=SameView(v,g_vBox);
      const bool faellig=(g_boxDirty && (sofort || jetzt-g_tBox>=250));
      if(faellig)
        {
         g_boxDirty=SyncBoxes();
         neu=true;
        }
      if((InpRender==REND_TV || g_boxNeu || g_smcZeig || g_emaZeig) && (!gleich || faellig))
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
      if(Aus(0))
         PlaceTabs();
      else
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
      g_lMenue.Front(0);
      if(Aus(KN_WELLE))
         g_lLeiste.Front(0);
      else
         if(!InpLblPrice)
            g_lKnopf.Front(g_win);
      g_tmVorn=(g_tmBild!="");
      PlaceTabs();
      g_neuObj=0;
     }
   if(MenueBits()!=0 && ObjectFind(0,g_lMenue.obj)<0)
     {
      MenuePlatz();
      neu=true;
     }
   if(TimerMalen())
      neu=true;
   if(neu)
      ChartRedraw(0);
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(!g_draw)
      return;
   if((InpKnopf || InpMenue || InpKlick!=KL_AUS) && (id==CHARTEVENT_CLICK || id==CHARTEVENT_OBJECT_CLICK))
      Klick(id,(int)lparam,(int)dparam);
   if(id!=CHARTEVENT_CHART_CHANGE)
      return;
   Paint(true);
   PlaceTabs();
  }

void OnTimer(void)
  {
   if(g_n<10)
      return;
   if(!g_htfWait && g_nachN>0 && GetTickCount64()>=g_nachT)
     {
      //--- kurz nach dem Start liefert MT5 manchmal noch älteren Verlauf der höheren Zeitebenen nach
      g_nachN--;
      g_nachT=GetTickCount64()+3000;
      g_htfWait=!LoadHtf();
     }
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
   if(TimerMalen())
      ChartRedraw(0);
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
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,p<13 || (p>=21 && p<=24) ? 0.0 : EMPTY_VALUE);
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
   Plot(25,1,k1,k1);
   Plot(26,1,k2,k2);
   Plot(27,1,k3,k3);
   Plot(28,1,Mix(mUp,g_mcb ? 20 : 35,bg),Mix(mDn,g_mcb ? 20 : 35,bg));
   Plot(29,g_mcb ? 2 : 1,g_mcb ? COL_YELLOW : Mix(InpColVwap==clrWhite ? ws : InpColVwap,20,bg));
   Plot(30,1,Mix(mUp,g_mcb ? 30 : 60,bg),Mix(mDn,g_mcb ? 30 : 60,bg));
   Plot(31,2,InpColDivBear);
   Plot(32,2,InpColDivBull);
   Plot(33,2,InpColDivBear);
   Plot(34,2,InpColDivBull);
   Plot(35,2,g_mcb ? COL_GREEN : InpColRsiOs,g_mcb ? COL_RED : InpColRsiOb,g_mcb ? COL_PURPLE : InpColRsiNa);
   Plot(36,1,C'230,0,0');
   Plot(37,1,C'56,255,66');
   Plot(38,2,Mix(InpColStK,55,bg));
   Plot(39,1,Mix(InpColStD,60,bg));
   Plot(40,1,C'230,0,0');
   Plot(41,1,C'56,255,66');
   Plot(42,2,Mix(C'103,58,183',10,ws));
   Plot(43,2,Mix(COL_YELLOW,40,bg));
   const int code[10]={79,79,117,117,159,159,159,108,108,108};
   for(int j=0; j<10; j++)
      PlotIndexSetInteger(44+j,PLOT_ARROW,code[j]);
   Plot(44,1,COL_PINK);
   Plot(45,1,COL_BLUEL);
   Plot(46,1,COL_PINK);
   Plot(47,1,COL_BLUEL);
   Plot(48,3,InpColDotUp,InpColDotDn);
   Plot(49,2,Mix(COL_GREEN,40,bg));
   Plot(50,2,Mix(COL_RED,40,bg));
   Plot(51,1,COL_GREEN);
   Plot(52,1,COL_RED);
   Plot(53,2,COL_ORANGE);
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
   PresetSetup();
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
   g_boxNeu=(InpPosShow && InpBoxArt!=BOX_ALLE);
   g_boxAkt=MathMin(500,MathMax(0,InpBoxAkt));
   g_boxBreit=MathMin(500,MathMax(1,InpBoxBreit));
   g_entryDick=MathMin(5,MathMax(1,InpEntryDick));
   g_swing=MathMax(1,MathMin(50,InpSwingLength));
   g_zonen=MathMax(5,MathMin(SMC_ZONEN,InpHistory));
   g_hoehe=MathMax(1.0,MathMin(10.0,InpBoxWidth));
   g_kerzen=MathMax(1,InpSmcKerzen);
   g_tol=MathMax(0.0,InpSmcTol);
   g_erstMax=MathMax(0,InpErstMax);
   g_erstAb=MathMax(0,InpErstAb);
   g_smcZeig=(InpSmcShow || InpShowSwings || InpShowZigZag || InpHzZeig==HZZ_IMMER || (InpHzZeig==HZZ_PRESET && g_regel==SMC_HTF));
   FilterInit();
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
   SetIndexBuffer(b++,bFltL);
   SetIndexBuffer(b++,bFltS);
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
   g_lKnopf.Name(g_pre+"knopf");
   g_lLeiste.Name(g_pre+"leiste");
   g_lMenue.Name(g_pre+"menue");
   g_mnBild="";
   g_lTimer.Name(g_pre+"timer");
   TimerInit();
   KnopfLaden();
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
   if(reason==REASON_REMOVE && g_draw && g_win>0)
     {
      if(Aus(KN_WELLE) && ChartIndicatorsTotal(0,g_win)>1)
        {
         g_klein&=~(KN_WELLE|KN_ALLES);          // im selben Fenster liegt noch ein anderer Indikator: wieder aufklappen
         WelleHoehe();
        }
      if(GlobalVariableCheck(KnopfName()))
         GlobalVariableDel(KnopfName());
     }
   if(g_draw)
     {
      ClearObjects();
      g_lOsc.Kill();
      g_lBox.Kill();
      g_lDash.Kill();
      g_lTab.Kill();
      g_lKnopf.Kill();
      g_lLeiste.Kill();
      g_lMenue.Kill();
      g_lTimer.Kill();
      ObjectsDeleteAll(0,g_pre);
      for(int j=ArraySize(g_img)-1; j>=0; j--)
         ResourceFree(g_img[j].res);
      ArrayFree(g_img);
      ChartRedraw(0);
     }
  }
//+------------------------------------------------------------------+
