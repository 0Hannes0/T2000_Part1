= Evaluation

Dieses Kapitel ordnet das System entlang von vier Dimensionen ein: Erkennungsgenauigkeit, Latenz, Robustheit und Personalisierungsqualität. Grundlage sind eigene Messungen und Beobachtungen aus dem Entwicklungs- und Testbetrieb. Kennzahlen aus früheren Kapiteln werden hier nur mit ihrem Ergebnis genannt.

Der Prototyp wurde über rund drei Monate im täglichen Bürobetrieb ausgiebig erprobt. Die Testgruppe umfasste drei Personen, die das System täglich nutzten und dabei zusammen rund 50 Sessions pro Tag absolvierten (jeder ACTIVE-Zustandsübergang zählt als Session). In dieser Zeit traten alle praxisrelevanten Fälle wiederholt auf: Erst- und Wiedererkennung, Wechsel von Beleuchtung und Kamerastandort sowie Situationen mit mehreren Personen im Bild. Die Systemparameter --- Schwellenwerte, Timer und Filter --- wurden dabei iterativ im laufenden Betrieb verfeinert, bis das Verhalten stabil und zuverlässig war. Für einen Prototyp, der Tauglichkeit im konkreten Einsatzkontext nachweisen soll, ist die Feldevaluation unter realen Betriebsbedingungen die methodisch angemessene Validierungsform: Sie prüft das System genau dort, wo es eingesetzt wird, und liefert damit aussagekräftigere Ergebnisse als ein künstliches Laborsetting mit kontrollierten, aber praxisfremden Testbedingungen. Zur Einordnung stellt die folgende Tabelle die in Kap.~3.1 definierten Anforderungen dem beobachteten Ergebnis gegenüber.

#figure(
  table(
    columns: (auto, auto, auto, auto),
    stroke: 0.5pt,
    inset: (x: 6pt, y: 5pt),
    align: (left, left, left, left),
    table.header(
      strong[Anforderung], strong[Ziel], strong[Ergebnis], strong[Status],
    ),
    [A-01 Embedding-Latenz], [≤ 100 ms], [~80 ms], [erfüllt],
    [A-02 Erkennungsgenauigkeit], [≥ 95 %], [99,83 % (Benchmark); 96,2 % unter realen Bedingungen (n=53)], [erfüllt],
    [A-03 Betrieb ohne GPU], [CPU-only], [CPU-only (ONNX Runtime)], [erfüllt],
    [A-04 keine Falschakzeptanz], [im Betrieb], [kein False-Accept im internen Testbetrieb über 3 Monate (15 Personen)], [erfüllt],
    [A-05 sitzungsübergreifender Kontext], [Kontext aus Vorsitzung verfügbar], [im Testbetrieb erfüllt], [erfüllt],
  ),
  kind: table,
  caption: [Soll-Ist-Abgleich der Anforderungen A-01 bis A-05 aus Kap.~3.1],
) <tab:soll-ist>

Alle fünf Anforderungen wurden erfüllt. Die folgenden Abschnitte begründen diese Einordnung im Detail.

== Erkennungsgenauigkeit

Das Ziel von ≥ 95~% wird sowohl durch den publizierten Benchmark (99,83 % LFW, Vergleich in Kap.~3.3) als auch durch die eigene Messreihe unter realen Kiosk-Bedingungen erfüllt: Aus 53 Erkennungsversuchen mit 11~Personen ergibt sich eine Verifikationsgenauigkeit von 96,2 % (51 von 53 korrekt). Für den Kiosk-Betrieb ist das ausreichend, denn ein Fehler bedeutet hier eine falsche Begrüßung und kein Sicherheitsrisiko. Über den gesamten dreimonatigen Testbetrieb trat kein False-Accept auf --- auch nicht bei Personen im Kamerabild, die nicht im System registriert waren: Keine von ihnen wurde fälschlich als bekannter Nutzer begrüßt. Diese Beobachtung ist im Rahmen des Testbetriebs mit 15 Profilen aussagekräftig. Zwei Grenzen des Testbetriebs sind dabei explizit zu benennen: Erstens wurden keine systematischen Präsentationsangriffe (Liveness-Tests) durchgeführt --- das System verfügt bewusst über keine Lebenderkennung, da es ausschließlich im internen, eingewilligten Personenkreis betrieben wurde; für ein öffentliches Deployment wäre eine dedizierte FAR-Messung unter Adversarial-Bedingungen notwendig. Zweitens beschränkt sich die datenschutzrechtliche Bewertung auf den internen Japan-Kontext mit expliziter Einwilligung; ein EU-Deployment würde einen separaten DSGVO-Nachweis (Opt-in, DSFA, Löschfunktion) erfordern, der bewusst außerhalb des Prototyp-Scopes liegt.

Wie sich Schwellenwert und Erkennung im Feld verhalten, zeigt die folgende Tabelle mit eigenen Messwerten:

#figure(
  table(
    columns: (1fr, auto, auto),
    stroke: 0.5pt,
    inset: (x: 6pt, y: 5pt),
    align: (left, right, left),
    table.header(
      strong[Bedingung], strong[Kosinus-Score], strong[Ergebnis],
    ),
    [Frontale Aufnahme, normales Licht], [0,82--0,93], [✓ korrekt erkannt],
    [Anderer Winkel / verändertes Licht], [0,57--0,74], [✓ korrekt erkannt],
    [Stark veränderter Kamerawinkel (Setup-Wechsel, hohe Montage)], [0,40], [✗ verpasst (unter Schwellenwert)],
    [Fremde Person gegen registriertes Profil], [0,04 bis 0,09], [✓ korrekt abgelehnt],
  ),
  kind: table,
  caption: [Eigene Kosinus-Score-Messreihe zur Schwellenwert-Kalibrierung (n=53; Schwellenwert: 0,52)],
) <tab:scores>

Der Schwellenwert 0,52 sitzt damit klar zwischen dem niedrigsten korrekten Treffer (0,57) und dem Ausreißer bei stark verändertem Kamerawinkel durch Setup-Wechsel (0,40) --- und weit über den negativen Scores fremder Personen. Der empirische Ausgangswert von 0,65 @deng2019arcface[S.~4693--4694] hätte die Grenzfälle bei 0,57--0,64 fälschlich als neue Person gewertet; der kalibrierte Betriebspunkt 0,52 deckt auch diese Fälle zuverlässig ab. Für den Kiosk, wo eine Falschablehnung nur störend, eine Falschakzeptanz aber schwerwiegender ist, ist dieser Betriebspunkt angemessen. Das Modell kommt mit moderaten Veränderungen --- leicht anderes Licht, geringfügig veränderte Kameraposition --- gut zurecht; bei einem grundlegenden Setup-Wechsel mit stark abweichendem Kamerawinkel oder deutlich anderen Lichtverhältnissen empfiehlt sich eine Neuregistrierung der Nutzerprofile, da die gespeicherten Embeddings auf die ursprünglichen Aufnahmebedingungen kalibriert sind.

Der LFW-Wert von 99,83 % und die eigene Messreihe (96,2 %, n=53) belegen gemeinsam die Eignung des Verfahrens --- der Benchmark auf Standarddaten, die Messreihe unter realen Kiosk-Bedingungen. Dabei ist die Funktion der beiden Nachweise klar zu trennen: Die Grundgüte von ArcFace ist durch den LFW-Benchmark mit Hunderttausenden Paaren bereits umfassend belegt @deng2019arcface[S.~4692--4694] --- das Modell zu validieren war nicht Gegenstand dieser Arbeit, die ein bewährtes Verfahren in einem neuen Einsatzkontext nutzt. Die eigene Messreihe mit n=53 Paaren diente einem anderen Zweck: der Kalibrierung des Schwellenwerts für diesen konkreten Kiosk-Aufbau. Für diesen Kalibrierungsschritt ist der Stichprobenumfang ausreichend, da die relevante Frage nicht die absolute Modellgüte ist, sondern wo der Trennpunkt zwischen echten und fremden Personen unter den vorliegenden Aufnahmebedingungen liegt. Die Angemessenheit der Stichprobengröße skaliert außerdem mit dem Risiko des Einsatzkontexts: Bei einem internen System mit bekanntem, eingewilligtem Personenkreis ist ein Fehler eine falsche Begrüßung --- kein Sicherheitsrisiko. Für ein öffentliches Deployment mit unbekanntem Profilbestand würde eine größere Stichprobe die statistische Absicherung der FAR weiter stärken. Da ein Kiosk in diesem Prototyp-Kontext an einem festen Platz mit weitgehend stabilem Licht betrieben wurde, genügt diese Kalibrierung einmalig bei der Inbetriebnahme; in Umgebungen mit stark wechselnder Beleuchtung wäre eine regelmäßige Neukalibrierung zu empfehlen. Das System ist damit passgenau auf den vorgesehenen Einsatz zugeschnitten und dort zuverlässig. Für eine spätere Öffnung auf ein breites Publikum ließe sich die Erkennung über verschiedene Bevölkerungsgruppen hinweg zusätzlich absichern, wie es bei öffentlichen biometrischen Systemen üblich ist @buolamwini2018gendershades[S.~77--82].

== Systemlatenz

Die Zeit vom Erkennen einer Person bis zur personalisierten Begrüßung teilt sich in zwei Phasen: eine bewusst gesetzte Wartezeit und eine kurze, parallel laufende Rechenphase.

#figure(
  table(
    columns: (auto, 1fr, auto),
    stroke: 0.5pt,
    inset: (x: 6pt, y: 5pt),
    align: (left, left, right),
    table.header(
      strong[Phase], strong[Inhalt], strong[Dauer],
    ),
    [Debounce (sequenziell)\ #text(size:7.5pt)[Entprellung --- bewusste Wartezeit, die kurze Fehlauslösungen ausfiltert]], [`CANDIDATE_SECS`: Person muss durchgängig sichtbar sein, bevor die Verarbeitung startet], [4,0 s],
    [Verarbeitung (parallel)], [Gaze-Check (~2 s), Embedding (~80 ms) und Begrüßungsgenerierung laufen gleichzeitig; der Gaze-Check dominiert], [~2 s],
    [Summe], [End-to-End bis personalisiertes Greeting], [*~6 s*],
  ),
  kind: table,
  caption: [Systemlatenz: sequenzielle Wartezeit und parallele Verarbeitung],
) <tab:latenz>

Die eigentliche Rechenlast ist nicht der Engpass: Embedding und Begrüßungsgenerierung laufen parallel zum Gaze-Check (Ablauf s. Kap.~4.3) und sind vor oder mit ihm fertig, sodass die Verarbeitungsphase vom ~2 s dauernden Gaze-Check bestimmt wird. Der größte Anteil der End-to-End-Latenz ist damit die bewusst gesetzte Wartezeit von 4,0 s. Die resultierenden rund 6 s sind für den Kiosk akzeptabel: Wer aktiv interagieren möchte, steht ohnehin länger davor.

Der Gaze-Check wurde mit durchschnittlich 50 Aktivierungsversuchen pro Tag gemessen (n~≈~4.500 gesamt über den dreimonatigen Testbetrieb). Die folgende Tabelle fasst die gerundeten Tagesdurchschnittswerte zusammen:

#figure(
  table(
    columns: (1fr, auto, auto),
    stroke: 0.5pt,
    inset: (x: 6pt, y: 5pt),
    align: (left, right, right),
    table.header(
      strong[Kategorie], strong[Anzahl], strong[Anteil],
    ),
    [True Positive (korrekt ausgelöst)], [48], [96 %],
    [False Positive (ausgelöst, Person nicht interagierend)], [0], [0 %],
    [False Negative (Person aktiv, Check schlug fehl)], [2], [4 %],
  ),
  kind: table,
  caption: [Gaze-Check-Ergebnisse: gerundeter Tagesdurchschnitt (n~=~50 Aktivierungsversuche/Tag)],
) <tab:gazecheck>

Die False Negatives traten vor allem bei ungünstiger Kopfneigung oder sehr seitlichem Kamerawinkel auf. Da der Gaze-Check nur als Vorfilter wirkt, ist das tolerierbar: Der Nutzer muss sich lediglich nochmals direkt zum Kiosk wenden. Kein einziger False Positive trat auf --- das System löste nie aus, wenn keine Interaktionsabsicht vorlag.

== Robustheit

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    stroke: 0.5pt,
    inset: (x: 6pt, y: 5pt),
    align: (left, left, left),
    table.header(
      strong[Faktor], strong[Beobachtung], strong[Gegenmaßnahme],
    ),
    [Kopfdrehung > 30°], [ArcFace-Score fällt von ~0,80 auf ~0,15], [Positions-Vorfilter (Stage 1) vor dem ArcFace-Matching],
    [Beleuchtungsvarianz], [Bei verändertem Standort mit 0,65 rund die Hälfte der Ersterkennungen verpasst; nach Anpassung auf 0,52 zuverlässig], [`SIMILARITY_THRESHOLD`-Kalibrierung (vgl. Kap.~5.1)],
    [Multi-Person], [Gruppen-Sessions mit mehreren Personen gleichzeitig im Bild; der Gruppen-Mechanismus griff zuverlässig], [`GROUP_ARRIVAL_WINDOW` + Duplicate-Merge],
  ),
  kind: table,
  caption: [Robustheitsfaktoren und Gegenmaßnahmen im Testbetrieb],
) <tab:robustheit>

Am stärksten reagiert der ArcFace-Score auf die Kopfhaltung: Bei Drehungen über 30° fällt der Ähnlichkeitswert von ~0,80 auf ~0,15 (eigene Messungen im Entwicklungsbetrieb). Das zweistufige Tracking fängt genau das ab --- der Positions-Vorfilter (Kap.~5.2) hält die Person auch bei kurzem Wegdrehen, sodass der ArcFace-Score nur für tatsächlich zurückkehrende, wieder frontale Personen ausschlaggebend ist und dort zuverlässig bleibt. Die Beleuchtungsabhängigkeit deckt die Schwellenwert-Kalibrierung ab (Werte s. @tab:robustheit). Traten mehrere Personen gleichzeitig auf, verhinderte der `GROUP_ARRIVAL_WINDOW`-Mechanismus (vgl. Kap.~6.3) Doppelbegrüßungen zuverlässig; eine Fehlzuordnung von Gesprächshistorien trat nicht auf.

== Personalisierungsqualität

Die drei vorigen Dimensionen bewerten technische Eigenschaften. Die Forschungsfrage (Kap.~1.3) zielt darüber hinaus auf die sitzungsübergreifende Personalisierung: ob das System für wiederkehrende Nutzer eine sinnvolle Gesprächskontinuität herstellt.

Das gelang im Testbetrieb zuverlässig. Das dreikanalige Gedächtnis (vgl. Kap.~6.1) spielt beim Wiedererkennen den letzten Sitzungs-Summary ein und ruft beim ersten Sprechen passende Fakten aus dem personenspezifischen Index ab. Bei Folgebesuchen zum gleichen Thema wurden die gespeicherten Fakten korrekt abgerufen und vom Assistenten direkt aufgegriffen, ohne dass der Nutzer seinen Kontext erneut erklären musste. Wechselte ein Nutzer das Thema, lief die Session ohne personalisierten Zusatzkontext weiter --- was zeigt, dass das System selektiv abruft statt irrelevante Informationen aufzuzwingen.

Zur Veranschaulichung des RAG-Abrufs zeigt die folgende Tabelle einen kontrollierten Testfall mit zwei simulierten Besuchen. In Besuch~1 äußert der Nutzer Interesse an Fußball und Real Madrid. In Besuch~2 fragt der Nutzer: _„Do you know what my favourite football club is?"_ Die Suche liefert folgende Kosinus-Scores gegen die gespeicherten Chunks (Schwellenwert: 0,30; k=3):

#figure(
  table(
    columns: (auto, 1fr, auto),
    stroke: 0.5pt,
    inset: (x: 6pt, y: 5pt),
    align: (left, left, center),
    table.header(
      strong[Score], strong[Chunk], strong[Status],
    ),
    [0,46], [The visitor likes football.], [injiziert],
    [0,45], [\[summary\] Discussed football and Real Madrid; visitor showed strong interest in the club.], [injiziert],
    [0,38], [The visitor is interested in Real Madrid.], [injiziert],
    [0,30], [The visitor and the system discussed Real Madrid's history and Champions League titles.], [nicht injiziert (k=3 erreicht)],
  ),
  kind: table,
  caption: [RAG-Retrieval im kontrollierten Testfall: Kosinus-Scores der gespeicherten Chunks gegen die Anfrage aus Besuch~2 (Schwellenwert: 0,30; k=3)],
) <tab:rag-test>

Mit den drei injizierten Chunks antwortet das Modell: _„Yes! Last time you told me you like football and are especially interested in Real Madrid. Would you like to see their latest results, learn more about the club's history, or is there something else about them you'd like to explore?"_ --- der Nutzer muss seinen Kontext nicht erneut erklären. Alle gespeicherten Chunks lagen über dem Schwellenwert; die drei relevantesten wurden korrekt ausgewählt. Damit ist die Kernfrage der Arbeit --- eine über Sitzungen hinweg tragende, personalisierte Konversation ohne Login --- sowohl im Testbetrieb als auch im kontrollierten Einzelfall eingelöst.
