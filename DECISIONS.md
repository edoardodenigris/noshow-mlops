```markdown
| Data | Decisione | Perché | Alternative scartate |
|---|---|---|---|
| 2026-10-06 | Regione us-central1 | Free tier, dati pubblici | europe-west1 (free tier ridotto) |
| 2026-10-06 | Budget alert 10 € | Nessun credito trial | — |
| 2026-10-06 | Cloud Shell per lo sviluppo iniziale | Zero setup locale | VS Code locale (più avanti) |
| 2026-11-07 | Dataform via CLI in Cloud Shell, codice in `dataform/` nel repo | Un solo repo versionato; in futuro eseguibile da GitHub Actions | Dataform gestito in console (token in Secret Manager, UI non necessaria ora) |
| 2026-11-07 | Sorgente raw dichiarata (declaration) e letta con `ref()` | Lineage completo, un solo punto da cambiare, errori scoperti al compile | Indirizzo della tabella scritto a mano nella query |
| 2026-11-07 | Tabelle in `noshow_clean`, test in `noshow_assertions` | Separazione raw/clean leggibile in BigQuery | Dataset di default `dataform` |
| 2026-11-07 | ID (paziente, appuntamento) come STRING | Sono identificativi, non numeri; il FLOAT perde precisione | Lasciarli numerici |
| 2026-11-07 | AppointmentDay → DATE; nuova colonna `lead_time_days` | L'orario era sempre 00:00 (finto); il lead time è la feature candidata principale | Tenere il timestamp |
| 2026-11-07 | Escluse Age < 0 (1 riga) e lead time negativo (5 righe) → 110.521 righe | Dati impossibili; perdita verificata con i conteggi | Correggere o imputare i valori |
| 2026-11-07 | Age > 100 mantenuti | Rari ma plausibili | Cap o esclusione |
| 2026-11-07 | Handcap → `handicap_level` intero (0-4) | È un livello, non un flag; trasformazione rimandata al feature engineering | Convertirlo in booleano |
| 2026-11-07 | SMS_received mantenuto nella tabella clean | Pulire ≠ scegliere le feature; si decide dopo l'analisi del leakage | Escluderlo subito |
| 2026-11-07 | Credenziali Dataform via ADC, file in `.gitignore` | Nessuna chiave da gestire, repo pubblico | Chiave JSON di service account |
| 2026-11-07 | Push con token GitHub classico (scope `repo`, 90 gg) | Nel token fine-grained non era disponibile il permesso Contents | Token fine-grained limitato al repo |
| 2026-11-25 | `sms_received` escluso dalle feature del modello | SMS solo con lead time ≥ 3 gg (0% sotto); effetto grezzo +11 pt no-show, ma a parità di lead time -3/-7 pt (paradosso di Simpson). Non noto al momento dello score; è un'azione, non una caratteristica | Usarlo come feature |
| 2026-11-25 | Assertions Dataform sulla tabella clean: `appointment_id` univoco, chiavi non nulle, `age >= 0`, `lead_time_days >= 0` | Il WHERE fa la pulizia, l'assertion garantisce che resti fatta; blocca dati rotti prima del modello | Controlli manuali dei conteggi |
| 2026-11-28 | Tabella feature in `noshow_features`, solo informazioni note alla prenotazione | Evitare leakage; dataset separato raw → clean → features | Includere sms_received; storico no-show del paziente (rimandato: PatientId ha perso precisione) |
| 2026-11-28 | Split temporale: train < 2016-05-30 (~68%), test ≥ 2016-05-30 (~32%) | Simula la produzione: si addestra sul passato e si prevede il futuro | Split casuale (sovrastima le performance) |
| 2026-11-28 | Baseline BQML regressione logistica con `auto_class_weights`, addestrata da Dataform (`operations`, tag `training`) | Training versionato e riproducibile nella stessa catena dei dati; classi 80/20 | CREATE MODEL lanciato a mano in console |
| 2026-11-28 | `dependOnDependencyAssertions: true` sulla tabella feature | Di default Dataform non aspetta le assertions: senza, feature e training partirebbero anche con dati rotti | Lasciare il comportamento di default |
| 2026-11-28 | Metriche baseline sul test: AUC 0,714, precision 0,288, recall 0,732 (soglia 0,5). Accuracy non usata | Con classi 80/20 l'accuracy è fuorviante (il modello "sempre presente" fa 81,5%) | Ottimizzare l'accuracy |
| 2026-11-28 | La soglia di decisione si sceglie in base alla capacità del call center, non 0,5 | Con 0,5 il modello segnala ~metà dei pazienti: inutilizzabile operativamente | Soglia di default 0,5 |
```


