# Analisi delle Strategie di Compressione DeepSeek-V4

Questo documento riassume le strategie utilizzate nel repository **DwarfStar** per l'esecuzione efficiente di DeepSeek-V4 e propone direzioni per una compressione ancora più aggressiva.

## 1. Strategie Attualmente Implementate

L'approccio di DwarfStar è un mix di ottimizzazioni architettoniche native del modello e tecniche di quantizzazione specializzate.

### A. Ottimizzazioni Architetturali (Native)
*   **Compressed Sparse Attention (CSA & HCA):** Il modello riduce drasticamente l'impronta di memoria del KV Cache comprimendo la storia temporalmente.
    *   **Ratio-4:** 1 riga KV ogni 4 token, gestita da un indexer selettivo (top 512).
    *   **Ratio-128:** Compressione statica estrema per la storia remota.
*   **Mixture of Experts (MoE):** Solo una frazione dei parametri (13B su 284B per Flash) è attiva per ogni token, riducendo il carico computazionale.

### B. Strategie di Quantizzazione (DwarfStar)
*   **Quantizzazione Asimmetrica:**
    *   **Esperti Instradati:** Compressione spinta a 2-bit (`IQ2_XXS` per gate/up, `Q2_K` per down).
    *   **Componenti Critiche:** Gli esperti condivisi e le proiezioni di attenzione restano a 8-bit (`Q8_0`) per preservare la qualità.
*   **Imatrix (Importance Matrix) Tuning:** Uso di matrici di importanza durante la quantizzazione per minimizzare la perdita di precisione sui pesi fondamentali.
*   **Mixed Layer Splicing:** Tecnica sperimentale che combina strati a 2-bit con gli ultimi 6 strati del modello a 4-bit (`Q4_K`), ottenendo un equilibrio tra peso (~91GB) e precisione.
*   **KV Cache Persistente su Disco:** Trattamento del KV Cache come cittadino di prima classe sul disco SSD, permettendo di liberare RAM per sessioni inattive.

---

## 2. Strategie per Compressione Aggressiva (Future Direzioni)

Per far girare il modello su hardware ancora più limitato (es. <64GB di RAM), si possono considerare le seguenti strategie:

### 1. Quantizzazione Ibrida Sub-2-Bit (Ternaria)
Scendere sotto i 2 bit (verso 1.58 bit o pesi ternari -1, 0, 1) per gli esperti meno critici. Questo potrebbe ridurre il modello Flash di ulteriori 15-20 GB.

### 2. Pruning degli Esperti (Expert Pruning)
Identificare ed eliminare fisicamente dal GGUF gli esperti che non vengono mai attivati per i domini di interesse dell'utente (es. lingue non utilizzate o linguaggi di programmazione specifici).

### 3. Quantizzazione Selettiva delle Teste di Attenzione
Invece di tenere tutta l'attenzione a 8-bit, analizzare l'importanza di ogni singola testa (Attention Head) e quantizzare a 4-bit o 2-bit quelle marginali, proteggendo solo gli "Attention Sinks".

### 4. Evizione Dinamica del KV Cache (Cache Capping)
Implementare un limite invalicabile alla RAM per il KV Cache, scartando dinamicamente le righe Ratio-4 meno rilevanti durante l'inferenza su contesti lunghissimi (oltre 100k+ token).

### 5. Sparsità delle Attivazioni Indotta
Forzare a zero le attivazioni dei neuroni che scendono sotto una certa soglia di probabilità durante l'inferenza, permettendo di saltare calcoli e potenzialmente mantenere parti del modello compresse anche durante l'uso.
