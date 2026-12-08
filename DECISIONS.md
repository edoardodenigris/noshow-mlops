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
| 2026-12-06 | Dataform CLI installata in `~/tools/dataform` con PATH in `~/.bashrc` | Cloud Shell conserva solo la home: l'installazione globale spariva dopo ogni pausa | `npm install -g` a ogni sessione; script `~/.customize_environment` |
| 2026-12-06 | Policy di recall: chiamare ogni giorno il top 10% degli appuntamenti per probabilità di no-show | Backtest: 30-38% di telefonate utili al giorno contro 17-20% del caso (lift ~1,7-2); la soglia deriva dalla capacità del call center | Soglia fissa 0,5; top % sull'intero periodo invece che per giorno |
| 2026-12-06 | Capacità come variabile Dataform (`call_capacity` in `workflow_settings.yaml`) | Separare configurazione e codice: si cambia la capacità senza toccare la logica | Valore scritto nel SQL |
| 2026-12-06 | Tabella `noshow_ml.call_list` nella catena Dataform; operation del modello con `hasOutput: true` | La lista dipende da modello e feature via `ref`: sempre aggiornata e nell'ordine giusto | Lista generata a mano in console |
| 2026-12-06 | `is_no_show_effettivo` nella lista solo per backtest | In produzione il dato non esiste al momento della chiamata, e dopo è "sporcato" dalla chiamata stessa (feedback loop) | Usarlo come metrica di produzione |
| 2026-12-06 | Efficacia della telefonata non nota: in produzione serve un gruppo di controllo casuale tra i pazienti a rischio | Unico modo per misurare i no-show evitati e monitorare il modello su dati non influenzati dall'intervento | Stimare l'impatto con un'ipotesi fissa |
| 2026-12-06 | Data di taglio train/test come variabile (`train_cutoff_date`) | Usata da training, lista e metriche: i file non possono andare fuori sincrono (rischio di valutare su dati già visti) | Data scritta a mano in ogni file |
| 2026-12-06 | Tabella `noshow_ml.model_metrics` di tipo `incremental`: una riga per ogni training | Storico delle performance per confrontare i modelli nel tempo; base per champion/challenger | Metriche guardate solo in console; tabella ricreata a ogni run |
| 2026-12-06 | Tag `daily` (clean, feature, lista) e `training` (modello, metriche) | Scoring ogni giorno, training periodico: ritmi e costi diversi. Le assertions ereditano il tag della tabella | Riaddestrare a ogni run |
| 2026-12-06 | Automazione con GitHub Actions: `dataform-daily.yml` (ogni giorno) e `dataform-training.yml` (ogni lunedì: daily + training) | Serve comunque per il CI/CD, gratis, trasferibile tra cloud. Il training rilancia prima il daily: ordine garantito anche con ritardi della sveglia | Scheduling nativo Dataform o Cloud Scheduler + Workflows (scelta preferibile in un'azienda tutta su GCP) |
| 2026-12-06 | Autenticazione senza chiavi con Workload Identity Federation (pool `github-pool`, provider limitato al repo `edoardodenigris/noshow-mlops`) | Nessun segreto salvato su GitHub; pass temporanei; la condizione sul repo impedisce l'uso da altri repo | Chiave JSON di service account come secret di GitHub |
| 2026-12-06 | Service account dedicato `dataform-runner` con soli `bigquery.jobUser` e `bigquery.dataEditor` | Minimo privilegio: danno massimo limitato a BigQuery | Usare il proprio account o il service account di default (ruolo editor) |
| 2026-12-07 | Controllo di freschezza su `call_list` come query pianificata BigQuery (ogni giorno 07:00 UTC, email in caso di errore, log in `noshow_ml.freshness_log`) | Il primo run schedulato di GitHub è stato saltato senza nessun avviso: l'assenza di un run non fa scattare allarmi. Il controllo gira su un sistema indipendente da quello che sorveglia | Nessun monitoraggio; controllo dentro GitHub Actions (fallirebbe insieme alla sveglia) |
| 2026-12-07 | Query pianificata creata da console, ricetta versionata in `monitoring/freshness_check.sql` con le impostazioni di deploy nei commenti | Eccezione alla regola "tutto da codice": un solo oggetto piccolo; la ricetta nel repo permette di ricrearlo | Creazione via `bq mk` o Terraform (più robusto, rimandato) |
| 2026-12-08 | `main` protetto con ruleset `protect-main`: pull request obbligatoria, controllo CI `check` obbligatorio, nessun bypass, 0 approvazioni | `main` è il codice eseguito in produzione: il CI sulla PR fa da cancello (prima del merge), non solo da allarme (dopo il push) | Push diretto su `main` con CI solo come allarme |
| 2026-12-08 | Collaudo CI con PR volutamente rotta (virgola mancante): compile OK, dry run fallito, merge bloccato; dopo la correzione CI verde e merge sbloccato. PR chiusa senza merge | Un controllo mai visto fallire non è verificato | Fidarsi del CI solo verde |
| 2026-12-08 | Lo scheduling verrà spostato da GitHub Actions allo scheduling nativo di Dataform in GCP | In 2 giorni la sveglia GitHub ha ritardato di 12 ore e saltato 2 mattine; il guardiano lo ha rilevato e notificato via email | Tenere la sveglia su GitHub |
| 2026-12-08 | Email del guardiano da rendere visibili (filtro/etichetta in Gmail) | L'email di allarme è arrivata ma non è stata notata: un allarme non visto non serve | Lasciare le email nella posta normale |
```


