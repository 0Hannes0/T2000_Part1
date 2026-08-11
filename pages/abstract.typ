#let abstract-page() = {
  heading(level: 1, numbering: none, outlined: false)[Kurzfassung]

  [
    Öffentliche KI-Assistenten an Kiosk-Systemen kommen bewusst ohne Login aus --- sie sollen von jedem Besucher sofort genutzt werden können. Diese Offenheit verhindert bisher, dass das System eine Person beim nächsten Besuch wiedererkennt und an frühere Gespräche anknüpft.

    Diese Arbeit entwickelt und evaluiert einen Prototypen, der beide Probleme kombiniert löst: kamerabasierte Gesichtserkennung identifiziert Besucher passiv ohne Anmeldung; ein dreikanaliges Gesprächsgedächtnis mit Retrieval-Augmented Generation (RAG) stellt beim Wiedererkennen relevanten Kontext aus früheren Sitzungen bereit. Das System basiert auf vier lose gekoppelten Microservices und läuft vollständig auf Standard-CPU ohne GPU-Server.

    Im dreimonatigen Feldbetrieb wurden alle fünf definierten Anforderungen erfüllt: Embedding-Latenz von ~80~ms (Ziel: ≤ 100~ms), Erkennungsgenauigkeit von 96,2~% unter realen Bedingungen (Ziel: ≥ 95~%), CPU-only-Betrieb, kein False-Accept sowie nachgewiesene sitzungsübergreifende Personalisierung. Der kontrollierte RAG-Testfall zeigt, dass gespeicherte Fakten mit hoher Präzision abgerufen und korrekt in die laufende Sitzung injiziert werden.

    Die Arbeit zeigt, dass sich biometrische Identifikation und sitzungsübergreifendes Gesprächsgedächtnis in einem öffentlichen Kiosk-Kontext ohne Login und ohne Cloud-Abhängigkeit für die Biometrie realisieren lassen. Grenzen des Prototyps --- fehlende Lebenderkennung, nicht abgeschlossene Datenschutzprüfung für EU-Märkte und begrenzte Stichprobengröße --- werden explizit benannt und als Ansatzpunkte für Weiterentwicklungen ausgewiesen.
  ]

  pagebreak()
}
