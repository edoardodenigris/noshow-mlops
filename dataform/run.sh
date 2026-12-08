#!/bin/sh
# Script di avvio del container Dataform.
#   MODE=daily    -> dati, controlli, feature, lista da chiamare (default)
#   MODE=training -> come daily, poi riaddestra il modello e salva le metriche
set -e

MODE="${MODE:-daily}"
echo "Avvio Dataform in modalita: $MODE"

# Credenziali Dataform: nessuna chiave, solo progetto e regione.
# L'identita' e' quella del service account del Cloud Run Job.
echo '{"projectId":"noshow-mlops","location":"us-central1"}' > .df-credentials.json

dataform compile
dataform run --tags daily

if [ "$MODE" = "training" ]; then
  dataform run --tags training
fi

echo "Fatto."