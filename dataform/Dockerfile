# Ricetta del container che esegue la pipeline Dataform.

# 1. Partiamo da una "scatola base" Linux con Node.js 20 gia' installato
FROM node:20-slim

# 2. Installiamo Dataform, sempre alla stessa versione
RUN npm install -g @dataform/cli@3.1.4

# 3. Dentro la scatola lavoriamo nella cartella /app
WORKDIR /app

# 4. Copiamo dentro il progetto Dataform: definitions, workflow_settings.yaml, run.sh
COPY . .

# 5. Quando la scatola viene avviata, esegue lo script di avvio
ENTRYPOINT ["sh", "run.sh"]