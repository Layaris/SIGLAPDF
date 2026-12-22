# Novità di Sigla (per la prossima pubblicazione)

Qui si scrivono, in parole semplici, le novità **visibili** per chi usa l'app.
Quando si lancia *Pubblica*, la sezione "Prossima versione" va in automatico nelle note della release e
nel CHANGELOG di Layaris/DMReleases, e qui diventa "build-N".

<!-- novita:next -->

## Prossima versione

- Compilazione automatica più precisa sui moduli italiani: "Cognome e nome" nell'ordine giusto, luogo e provincia di nascita, "Luogo, data", date con le barre (__/__/____), "Cod. Fisc.", domicilio, recapito telefonico, viale/corso/piazza senza ripetere "Via"
- I campi di altre persone ("Nome del padre", "dell'alunno") e le date diverse da oggi ("Data di scadenza") non ricevono più i tuoi dati
- Riconosce i consensi privacy (Acconsento / Non acconsento) e i tuoi dati personalizzati del profilo (es. "Cittadinanza", "Patente")
- Nuovo dato nel profilo: provincia di nascita
- Moduli compilabili: provincia e sesso anche nei menu a tendina, indirizzo completo nei campi su più righe, nomi dei campi comprensibili
- Riconoscimento AI: se una pagina non riesce le altre restano, avviso oltre le 10 pagine, caselle M/F e Sì/No, messaggio chiaro se il credito è finito
- Riconoscimento AI anche con Google Gemini e NanoGPT, oltre a Claude: in automatico prova prima Gemini, poi NanoGPT, poi Claude, e se uno non risponde passa da solo al successivo. In Impostazioni la chiave e il modello di ognuno e "Prova la connessione"
- Con l'AI la compilazione è più completa: prima cerca i campi sul dispositivo (posizioni precise), poi l'AI aggiunge quelli che mancano; se l'AI non risponde restano i campi trovati
- Web app installata sul telefono o sul computer: si apre subito anche senza internet, con i tuoi dati, e apre i PDF
- Grafica più leggibile: bordi dei campi e interruttori ben visibili (anche nel tema scuro), spunta dei profili visibile, linea sotto la barra in alto quando scorri
- Disegno della firma: chiede conferma prima di uscire senza salvare
- Editor sul telefono: si vede il nome del file, i comandi dello zoom non coprono più il documento e gli avvisi non coprono gli strumenti
- Impostazioni AI: link diretto per creare la chiave di ogni servizio; spessore della penna con la virgola ("3,0")
- Firme sul computer: pagina centrata, senza il pulsante "Nuova firma" doppio
- Firme da immagini in bianco e nero (PNG in scala di grigi): ora restano grigie e non diventano rosse; una foto senza firma dà un avviso invece di un rettangolo pieno
- Firma scritta e firma da immagine: chiedono conferma prima di uscire senza salvare
- Moduli compilabili: "Annulla" torna indietro di una casella alla volta
- Editor sul telefono: nome del file più leggibile ("Ripeti" è nel menu ⋮), maniglie attaccate agli angoli degli elementi più grandi
- "Campi trovati": in cima i campi già pronti da inserire
- "Campi trovati": la scelta Sì/No o M/F che tocchi ora resta (prima, con altri campi nell'elenco, si perdeva)
- La tua firma non viene più proposta negli spazi di altri ("Firma del medico", "Timbro e firma dell'operatore")
- Moduli compilabili: "Dal profilo" non scrive più i tuoi dati nei campi dell'azienda o del referente; "data_firma" riceve la data
- PDF con margini insoliti: firme e testi ora finiscono esattamente dove li metti
- Campi su più righe: gli a capo restano; i campi a caselle non traboccano
- "Sesso (M/F): ____" si compila scrivendo M o F sulla linea
- "Sigla tutte" non deforma la sigla sulle pagine orizzontali; i tratti di penna sottili non si allargano
- Backup e "Da immagini" non bloccano più l'app mentre lavorano (telefono)
- Tastiera nell'editor: Backspace elimina l'elemento scelto, Esc toglie la selezione
- Spegnendo "Ricorda i PDF esportati" l'app chiede conferma prima di cancellarli
- Grafica rinnovata: sfondo color carta calda, pagine del PDF con un'ombra leggera, pulsanti arrotondati, colori più leggibili anche nel tema scuro
- Editor: "Compila" (e "Campi" nei moduli compilabili) in testa alla barra; strumenti divisi in gruppi; "Fatto" sempre visibile in modalità penna e con un elemento scelto; colore e spessore scelti evidenziati
- Foglio "Pagine" con titolo e pagina attuale evidenziata
- Sul computer: barra laterale con il marchio "Sigla" in corsivo e titoli allineati al contenuto
- Impostazioni più ordinate (ogni voce con la sua icona); "Come importare?" con il pulsante consigliato in alto e "Sostituisci" in rosso
- Documenti: chi ha dei PDF recenti li vede subito, senza la spiegazione iniziale
- Il profilo predefinito si chiama "Me" in inglese; "Nuovo profilo" al posto di "+ Profilo"
- Eliminare un modello chiede conferma; i nomi dei campi dei moduli sono più leggibili
- Privacy: le foto dello scanner e i PDF ricevuti con "Apri con" non restano più nella memoria dell'app
- Se l'archivio del telefono non si apre, l'app parte lo stesso con un avviso (prima restava bianca)
- Disegno della firma: "Annulla" annulla anche "Cancella"
- Il simbolo € diventa "EUR" nel PDF (prima spariva), anche nell'anteprima
- Sul computer compare "PDF salvato" / "Backup salvato"; la rotellina non sposta più il documento sotto i fogli aperti
- Inglese: "Undo", "Signature", "Initials" nell'editor, plurali corretti, date dei recenti in inglese
- Schermi piccoli: i pulsanti delle impostazioni non spezzano più le parole

## build-5 · 8 novembre 2026

- Compilazione automatica: riconosce anche le caselle scritte dopo l'opzione, come "Sì [ ] No [ ]" e "M [ ] F [ ]"
- PDF esportato: firme e testi restano sopra i campi colorati del modulo (prima potevano finire coperti)
- I campi compilabili delle pagine ruotate si vedono e si toccano nell'editor
- Pagine più nitide sul computer (prima potevano restare sfocate dopo le miniature) e file più leggeri
  quando la stessa sigla è su molte pagine
- Backup: con il blocco firme attivo, esportare o sostituire chiede l'impronta o il PIN; un backup rovinato
  non cancella più i dati a metà; il blocco firme resta quello del telefono
- Firma importata da foto: funzionano anche le immagini a 16 bit; dopo un errore non si salva la foto precedente
- Modelli: se la firma predefinita è cambiata, non viene deformata
- Profilo aggiornato subito dopo un import; "Controlla ora" dice se il controllo non è riuscito
- Lingua "Sistema": l'app segue subito la lingua del telefono
