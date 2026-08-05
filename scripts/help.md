# Guida all'uso di ds4 su MacBook 64 GB RAM

Questa guida riassume le impostazioni ottimali e i comandi per configurare ed eseguire **DwarfStar (ds4)** su un MacBook equipaggiato con **64 GB di RAM unificata**.

---

## 1. Compilazione
Assicurati di compilare l'eseguibile con il supporto nativo per **macOS Metal** (la GPU unificata del Mac):

```sh
make clean
make -j
```

---

## 2. Download dei Modelli Consigliati
Con 64 GB di RAM, la configurazione per il MacBook richiede l'uso di **SSD Streaming** dato che il modello completo pesa ~81 GB:

```sh
# Modello base (quantizzazione 2-bit con imatrix, ~81 GB)
./download_model.sh q2-imatrix
```
Questo imposterà il link simbolico di default `./ds4flash.gguf` per puntare a `q2-imatrix`.

---

## 3. Parametri Chiave per 64 GB di RAM

Per ottenere le massime prestazioni ed evitare saturazione della RAM (OOM) o paging di sistema:

*   `--ssd-streaming`: Abilita il caricamento dinamico dal disco SSD dei pesi degli esperti instradati (routed experts), mantenendo l'auto-budget dinamico di Metal per la RAM.
*   `--ctx 32768`: Imposta la dimensione della finestra di contesto (es. 32k). Se hai bisogno di liberare ulteriore RAM, puoi ridurla (es. `16384`).
*   `--nothink`: Disabilita la modalità di ragionamento ("thinking") per velocizzare al massimo la generazione. Se desideri il ragionamento attivo, usa invece `--think --tokens 1500`.
*   `--power 70`: Riduce il surriscaldamento del MacBook e il rumore delle ventole limitando l'uso della GPU al 70%.

---

## 4. Comandi di Esecuzione Completi

### A. Modalità CLI Chat Interattiva
Consigliato per la chat interattiva da terminale su Mac 64 GB RAM:

```sh
./ds4 \
  -m ./ds4flash.gguf \
  --ssd-streaming \
  --ctx 32768 \
  --nothink \
  --power 70
```

### B. Modalità Server (API compatibile OpenAI / Anthropic)
Avvia un server HTTP locale ad alte prestazioni per integrare ds4 con IDE, harness o agenti:

```sh
./ds4-server \
  -m ./ds4flash.gguf \
  --ssd-streaming \
  --ctx 32768 \
  --kv-disk-dir /tmp/ds4-kv \
  --kv-disk-space-mb 8192 \
  --power 70
```

*   Il server si avvia di default su `http://127.0.0.1:8000`.
*   Aggiungi `--host 0.0.0.0` se vuoi che il server sia raggiungibile da altri dispositivi in rete locale.
*   Aggiungi `--cors` per consentire chiamate da client web basati su browser.

Verifica l'avvio del server con:
```sh
curl http://127.0.0.1:8000/v1/models
```

---

## 5. Monitoraggio all'Avvio
All'avvio del programma, controlla i log di avvio:
*   Verifica che la cache dinamica degli esperti venga allocata automaticamente per Metal (circa ~29-33 GB) e bloccata in memoria (`mlock`).
*   Se riscontri rallentamenti, chiudi applicazioni ad alto consumo di RAM (browser con molte schede, Docker, ecc.).
