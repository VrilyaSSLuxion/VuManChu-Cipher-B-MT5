# VuManChu Cipher B – MetaTrader 5

**VuManChu Cipher B** als Indikator für MetaTrader 5, dazu eine **Kombi mit SMC Lite** (Supply- und Demand-Zonen). Signale, Divergenzen, Positions-Boxen, Dashboard und Backtest-Tabelle stehen direkt im Chart.

[![VuManChu Cipher B V16](bilder/infokarte-cipher-b-v16.png)](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-MT5/releases/tag/v16)

[![VuManChu + SMC Kombi v4](bilder/infokarte-smc-kombi-v4.png)](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-MT5/releases/tag/kombi-v4)

> Keine Anlageberatung. Alle Ergebnisse sind Rückrechnungen und sagen nichts über die Zukunft aus. Die Chart-Ausschnitte auf den Karten sind ausgesuchte Beispiele.

## Welche Datei brauche ich?

| Indikator | Wofür | Download |
|---|---|---|
| **VuManChu Cipher B V16** | alle Signale von VuManChu, auf Wunsch gefiltert | [EX5](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-MT5/releases/download/v16/VuManChu-Cipher-B-V16.ex5) · [Quellcode MQ5](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-MT5/releases/download/v16/VuManChu-Cipher-B-V16.mq5) |
| **VuManChu + SMC Kombi v4** | Signal nur, wenn SMC Lite zustimmt, zum Beispiel an einer Zone | [EX5](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-MT5/releases/download/kombi-v4/VuManChu-SMC-Kombi-v4.ex5) · [Quellcode MQ5](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-MT5/releases/download/kombi-v4/VuManChu-SMC-Kombi-v4.mq5) |

Einrichten:

1. In MT5 auf **Datei → Dateiordner öffnen** klicken und die EX5-Datei nach `MQL5\Indicators` legen.
2. Im **Navigator** mit der rechten Maustaste auf „Indikatoren“ klicken und **Aktualisieren** wählen.
3. Den Indikator in den Chart ziehen. Alle Einstellungen stehen im Reiter „Eingaben“.

## Kombi: Wann gibt es ein Signal?

VuManChu löst aus, SMC Lite muss zustimmen. Wie, steht ganz oben in den Einstellungen unter **Preset**:

![Einstellungen der Kombi](bilder/kombi-v2-einstellungen.png)

- **Standard** (rechnet wie v1): Long nur, wenn in den letzten 5 Kerzen eine Demand-Zone berührt wurde, Short nur an einer Supply-Zone.
- **Erst Zone, dann Signal** (seit v2):
  1. SMC Lite zeichnet eine Supply- oder Demand-Zone.
  2. Der Kurs war von der Zone weg und läuft sie an.
  3. Sie hält: Keine Kerze schließt jenseits der Zone, und die Signalkerze schließt wieder außerhalb.
  4. Erst danach zählt das VuManChu-Signal, bis 20 Kerzen nach der letzten Berührung. Auf Wunsch nur beim ersten Anlaufen einer Zone.
- **Zone vom großen Chart** (neu in v4):
  1. Auf H4 gibt es eine Supply- oder Demand-Zone. Wählbar sind M5 bis W1, bis zu drei Zeitebenen zugleich.
  2. Der Kurs berührt die Zone und schließt wieder außerhalb. Wählbar ist, ob dafür die große Kerze oder eine Kerze auf dem Chart zählt.
  3. Danach zählt das VuManChu-Signal auf dem kleinen Chart, voreingestellt bis 3 Kerzen der großen Zeitebene lang.
  4. Der Stop bleibt wie eingestellt oder kommt hinter die Zone.
- Dazu **BOS**, **Struktur** (HH + HL oder LH + LL), Mischungen daraus und **Aus**.

![Erst die Zone, dann das Signal](bilder/kombi-v2-erst-zone-dann-signal.png)

Zonen von H1 und H4, Einstieg im 15-Minuten-Chart (ausgesuchtes Beispiel):

![Zone vom großen Chart](bilder/kombi-v4-zone-vom-grossen-chart.png)

## Boxen und Kerzen-Countdown (V16 und Kombi v4)

![Boxen und Countdown](bilder/cipher-b-v16-countdown.png)

- **Boxen:** Nur das aktuelle Signal hat eine Box mit Entry, SL und TP. Alte Signale bekommen einen grünen Haken oder ein rotes X. Andere Darstellungen sind wählbar, auch die alte mit allen Boxen.
- **Countdown:** zeigt neben der laufenden Kerze, wie lange sie noch läuft, auf Wunsch auch für andere Zeitebenen bis zum Monat. Er ist am Anfang aus und wird unter „Kerzen-Countdown“ eingeschaltet.

## Filter (seit V14 und Kombi v2)

Jeder Filter ist einzeln schaltbar und am Anfang aus. Ohne Filter rechnen Cipher B und Kombi in der Standard-Einstellung genau wie V13 und Kombi v1.

| Filter | Was er tut |
|---|---|
| 1 Trend-EMA | EMA einer höheren Zeitebene, voreingestellt EMA 200 vom 4h-Chart: Kurs-Seite, Richtung, beides oder EMA 50 über EMA 200 |
| 2 Zweite EMA | dasselbe noch einmal, voreingestellt EMA 200 auf dem Chart selbst |
| 3 Volumen-Spitze | Signale nach einer Volumen-Spitze meiden oder verlangen |
| 4 Absorption | Näherung aus Kerzenform und Volumen: langer Docht oder kleine Kerze bei viel Volumen |
| 5 ADX | nur unter oder nur über einer Grenze |
| 6 Stop-Abstand | lässt Signale weg, deren Stop-Loss zu nah liegt |

- **Punkte-Modus:** Statt „alle müssen passen“ geht auch „mindestens X von 5“.
- **Graues ✕:** zeigt auf Wunsch, welche Signale aussortiert wurden. Der Grund steht im Tooltip.
- Von höheren Zeitebenen zählen nur fertige Kerzen. Ein Signal verschwindet also nicht nachträglich.
- MT5 baut 4h-Kerzen nach der Serverzeit des Brokers. Die EMA kann deshalb etwas anders liegen als bei TradingView.

![EMA-Filter auf BTC, 15 Minuten](bilder/cipher-b-v14-ema-filter.png)

**15-Minuten-Chart mit EMA 200 vom 4h-Chart:** In den Einstellungen bei „Filter 1“ die Auswahl „Kurs über EMA: nur Long, darunter: nur Short“ nehmen. Zeitebene 4 Stunden und Länge 200 sind schon eingestellt. Für beide EMAs dasselbe bei „Filter 2“ wählen.

## Knöpfe wie bei Windows-Fenstern (seit V14 und Kombi v2)

Dashboard und Backtest-Tabelle haben rechts in der Titelzeile einen Knopf zum Minimieren, die Welle unten ebenfalls. Der Zustand bleibt beim Wechsel der Zeitebene und nach einem Neustart erhalten.

| Alles offen | Minimiert, Welle ausgeblendet |
|---|---|
| ![offen](bilder/kombi-v2-fenster-offen.png) | ![minimiert](bilder/kombi-v2-erst-zone-dann-signal.png) |

## Ehrliches Ergebnis

Ein verlässlicher Vorteil ist **nicht nachgewiesen**. BTC, 15 Minuten, 22.12.2025 bis 22.12.2026, Stop am Swing, Ziel 1:2 (Gewinnschwelle ohne Gebühren: 33,3 % Treffer):

| Einstellung | Trades | Treffer | Summe ohne Gebühren | mit 0,05 % je Seite |
|---|---|---|---|---|
| V14 ohne Filter (wie V13) | 2.370 | 34,1 % | +54 R | −2.221 R |
| + EMA 200 vom 4h-Chart | 873 | 36,0 % | +69 R | −1.567 R |
| + EMA 200 vom 4h-Chart und vom Chart | 313 | 37,7 % | +41 R | −91 R |
| Kombi Standard | 458 | 32,3 % | −14 R | −195 R |
| Kombi „Erst Zone, dann Signal“ | 457 | 31,3 % | −28 R | −188 R |
| Kombi Standard + beide EMAs | 59 | 33,9 % | +1 R | −21 R |
| Kombi „Erst Zone, dann Signal“ + beide EMAs | 57 | 35,1 % | +3 R | −18 R |

Über acht Märkte (BTC und Gold, 5 Minuten bis 1 Stunde, 2019 bis 2026, 86.241 Signale), Ergebnis in R je 100 Trades **ohne Gebühren**:

| Einstellung | bis Dezember 2024 | danach |
|---|---|---|
| ohne Filter | −4,2 | +0,7 |
| EMA 200 vom 4h-Chart | −0,1 | +4,1 |
| beide EMAs | +3,7 | +11,0 |
| Standard-Zone | −8,9 | −3,1 |
| Erst Zone, dann Signal | −7,3 | −3,3 |
| Zone vom großen Chart: H1 | −4,1 | −8,6 |
| Zone vom großen Chart: H4 | −13,6 | −1,0 |
| Zone vom großen Chart: D1 | −3,3 | −0,1 |
| Standard-Zone + beide EMAs | +3,4 | +8,5 |
| Erst Zone, dann Signal + beide EMAs | +5,9 | +8,0 |

Was man daraus lesen kann: Die beiden EMA-Filter haben am meisten geholfen, die Zonen allein nicht, auch nicht die vom großen Chart. Auf kleinen Zeiteinheiten fressen Gebühren und Spread den Rest schnell auf, weil der Stop nah liegt. Es wurden viele Regeln verglichen, im echten Handel ist deshalb eher mit schwächeren Werten zu rechnen.

## Für eigene EAs

Alle Signale lassen sich mit `iCustom` und `CopyBuffer` auslesen (ab Kerze 1). Die Puffer-Liste steht im Kopf jeder MQ5-Datei.

```mql5
int h=iCustom(_Symbol,_Period,"VuManChu-Cipher-B-V16",true);         // true = nur rechnen, nichts zeichnen
int h=iCustom(_Symbol,_Period,"VuManChu-Cipher-B-V16",true,"",1);    // dazu Filter 1: Kurs über/unter EMA 200 vom 4h-Chart
int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v4",true,"",9);    // Kombi mit Preset "Erst Zone, dann Signal"
int h=iCustom(_Symbol,_Period,"VuManChu-SMC-Kombi-v4",true,"",10);   // Kombi mit Preset "Zone vom großen Chart"
```

Puffer 0 = Long-Signal, Puffer 1 = Short-Signal.

## Versionen

Jede Version ist ein eigener Commit mit Tag und eigenem [Release](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-MT5/releases).

| Version | Datum | Änderung |
|---|---|---|
| Cipher B **V13** (`v13`) | 29.12.2026 | Übertragung der [TradingView-Fassung V13](https://github.com/VrilyaSSLuxion/VuManChu-Cipher-B-TradingView) nach MT5: Welle, Divergenzen, Labels, Boxen, Dashboard, Backtest-Tabelle, Alarme |
| Kombi **v1** (`kombi-v1`) | 29.12.2026 | Signal nur, wenn VuManChu und SMC Lite übereinstimmen: Zone, BOS oder Struktur |
| Cipher B **V14** (`v14`) | 30.12.2026 | sechs Filter mit Punkte-Modus, Knöpfe zum Minimieren und zum Ausblenden der Welle |
| Kombi **v2** (`kombi-v2`) | 30.12.2026 | Preset „Erst Zone, dann Signal“, dazu Filter und Knöpfe aus V14 |
| Cipher B **V16** (`v16`) | 31.12.2026 | Boxen übersichtlicher mit Haken und X, Beschriftung mit Preis, Kerzen-Countdown |
| Kombi **v4** (`kombi-v4`) | 31.12.2026 | Preset „Zone vom großen Chart“, dazu Boxen und Countdown aus V16 |

V15 und Kombi v3 waren Zwischenstände und sind in V16 und v4 enthalten.

Geprüft: In der Standard-Einstellung liefert jede Version dieselben Werte wie ihr Vorgänger. Filter und Presets wurden in 148 Einstellungen mit einer unabhängigen Nachrechnung in Python verglichen, dazu kamen Live-Läufe mit nachgestellten Kursen. Nicht geprüft: der Strategietester von MT5.

## Herkunft und Lizenz

- VuManChu: [VuManChu Cipher B + Divergences](https://www.tradingview.com/script/Msm4SjwI-VuManChu-Cipher-B-Divergences/) von VuManChu, mit Dank des Autors an dynausmaux, falconCoin, LazyBear, RicardoSantos, LucemAnb und andreholanda73
- SMC Lite: „FluidTrades - SMC Lite“ (TradingView) von Pmgjiv
- QQE-Filter: Berechnung aus dem Indikator „QQE MOD“ von Mihkel00
- Lizenz: [Mozilla Public License 2.0](LICENSE), wie die Vorlagen. Dieses Projekt gehört nicht zu Market Cipher und enthält keinen Code davon.

Meine Webseite: [Trading Tools](https://vrilyassluxion.github.io/tools/?bereich=metatrader) · [Indikatoren](https://vrilyassluxion.github.io/indikatoren/)
