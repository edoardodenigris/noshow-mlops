-- Controllo di freschezza della lista da chiamare.
-- Deploy: query pianificata in BigQuery "freshness-check-call-list" (regione us-central1),
--   schedule "every day 07:00" UTC (= 08:00 in Italia d'inverno, 09:00 d'estate),
--   destinazione noshow_ml.freshness_log (WRITE_APPEND), email in caso di errore.
--   Creata dalla console, orario corretto con:
--   bq update --transfer_config --schedule="every day 07:00" <nome transfer config>
-- Logica: se call_list non è stata aggiornata oggi (ora italiana), la query fallisce
--   con ERROR() e BigQuery manda l'email. Gira in BigQuery, indipendente da GitHub Actions.

SELECT
  CURRENT_TIMESTAMP() AS checked_at,
  IF(
    DATE(TIMESTAMP_MILLIS(last_modified_time), 'Europe/Rome') < CURRENT_DATE('Europe/Rome'),
    ERROR(CONCAT('call_list NON aggiornata oggi. Ultimo aggiornamento: ',
                 CAST(TIMESTAMP_MILLIS(last_modified_time) AS STRING))),
    'OK: call_list aggiornata oggi'
  ) AS esito
FROM `noshow-mlops.noshow_ml.__TABLES__`
WHERE table_id = 'call_list'