# Bike Sharing con Vincoli di Capacità
Modello di Ottimizzazione per la Gestione delle Biciclette
## 1. Introduzione
Il problema del bike sharing urbano richiede la redistribuzione ottimale delle biciclette tra le stazioni per mantenere un equilibrio tra domanda e offerta. Questo documento presenta un modello di ottimizzazione basato sul Traveling Salesman Problem (TSP) con vincoli di capacità per risolvere il problema di riequilibrio delle biciclette.

  

### 1.1 Obiettivi del Modello


- Minimizzare il tempo totale di percorrenza per il riequilibrio

- Garantire il soddisfacimento della domanda di ogni stazione

- Rispettare i vincoli di capacità del veicolo

- Ottimizzare il percorso eliminando visite non necessarie

  

---

  

## 2. Definizione del Problema

  

### 2.1 Contesto

  

Il sistema di bike sharing è composto da:

- Un **depot** centrale per il parcheggio e la gestione dei veicoli, che nel modello sarà sempre il primo nodo dei vari stalli

-  **Stazioni** distribuite nella città con biciclette disponibili

- Un **veicolo di servizio** con capacità limitata per il trasporto

  

### 2.2 Tipologie di Stazioni

  

-  **Surplus**: Stazioni con eccesso di biciclette (da raccogliere)

-  **Deficit**: Stazioni con carenza di biciclette (da rifornire)

-  **Bilanciate**: Stazioni con domanda e offerta equilibrate

  

### 2.3 Ipotesi del Modello

  

-  **Capacità elevata**: Si assume che la capacità del veicolo sia sufficientemente grande da non causare problemi di infeasibility, altrimenti il modello non riesce a trovare la soluzione

-  **Circuito hamiltoniano ottimizzato**: I nodi bilanciati vengono automaticamente esclusi dal percorso

-  **Viaggio singolo**: Il riequilibrio avviene in un unico giro partendo e tornando al depot

  

---

  

## 3. Formulazione Matematica

  

### 3.1 Insiemi

  

-  `nodes`: Insieme di tutti i nodi 

-  `active_nodes`: Nodi che richiedono servizio

-  `arcs`: Archi tra i nodi attivi

  

### 3.2 Parametri

  

-  `c[i]`: Numero di biciclette presenti al nodo i

-  `s[i]`: Numero di biciclette richieste al nodo i

-  `t[i,j]`: Tempo di percorrenza dall'arco (i,j)

-  `K`: Capacità del veicolo

-  `balance[i]`: Bilancio netto = c[i] - s[i]

- Se `balance[i] > 0`: surplus (da raccogliere)

- Se `balance[i] < 0`: deficit (da consegnare)

  

### 3.3 Variabili Decisionali

  

-  `x[i,j]`: Variabile binaria = 1 se l'arco (i,j) è percorso

-  `u[i]`: Variabile per l'eliminazione dei sottocicli (MTZ)

-  `load[i]`: Carico del veicolo al nodo i

  

### 3.4 Funzione Obiettivo

  

```

minimize Total_Time: sum{(i,j) in arcs} t[i,j] * x[i,j]

```



  

### 3.5 Vincoli Principali

  

#### Vincoli TSP

```

# Vincolo di ingresso

sum{(j,i) in arcs} x[j,i] = 1 ∀i ∈ active_nodes

  

# Vincolo di uscita

sum{(i,j) in arcs} x[i,j] = 1 ∀i ∈ active_nodes

```

  

#### Eliminazione Sottocicli (Miller-Tucker-Zemlin)

```

u[j] - u[i] >= n * x[i,j] + 1 - n ∀(i,j) ∈ arcs: j ≠ depot

u[depot] = 0

```

  

#### Vincoli di Capacità

```

# Limite inferiore

load[j] >= load[i] + balance[j] - K * (1 - x[i,j])

  

# Limite superiore

load[j] <= load[i] + balance[j] + K * (1 - x[i,j])

```

  

#### Carico Iniziale

```

load[depot] = max(0, balance[depot])

```

  

### 3.6 Controlli di Fattibilità

  

```

# Controllo locale: nessun nodo può richiedere più bici del totale

check{i in nodes}: s[i] <= sum{j in nodes} c[j]

  

# Controllo globale: bilancio totale deve essere zero

check: sum{i in nodes} balance[i] = 0

```

  

---

  

## 4. Implementazione AMPL

  

### 4.1 Struttura del Modello

  

Il modello è implementato nei seguenti file:

  

-  **bike_with_capacity.mod**: Formulazione matematica completa

-  **test_data.dat**: File dati per diversi scenari di test

-  **test_runner.run**: Script di esecuzione e visualizzazione risultati

  

### 4.2 Caratteristiche Implementative

  

```ampl

# Definizione nodi attivi (ottimizzazione chiave)

set active_nodes := {first(nodes)} union {i in nodes: balance[i] != 0};

  

# Vincoli applicati solo ai nodi attivi

subject to ingresso{i in active_nodes}:

sum{(j,i) in arcs} x[j,i] = 1;

```

  

### 4.3 Solver Utilizzato

  

-  **CPLEX**


---

  

## 5. Ottimizzazioni Implementate

  

### 5.1 Eliminazione dei Nodi Bilanciati

  

**Innovazione principale**: I nodi con `balance[i] = 0` vengono automaticamente esclusi dal percorso.

  

#### Vantaggi:

-  **Riduzione complessità**: Da n nodi a solo nodi attivi

-  **Performance migliorata**: Meno variabili e vincoli da considerare

-  **Soluzione più realistica**: Evita visite inutili

  

#### Implementazione:

```ampl

set active_nodes := {first(nodes)} union {i in nodes: balance[i] != 0};

```

  

Il depot viene sempre incluso anche se bilanciato per garantire il punto di partenza/arrivo.

  

### 5.2 Ipotesi di Capacità Elevata

  

**Assunzione**: La capacità K è sufficientemente grande da permettere sempre una soluzione feasible.

  

#### Motivazioni:

-  **Semplificazione del modello**

  

## 6. Casi di Test e Risultati

  

### 6.1 Scenari di Test Implementati

  

#### Test Data 1: Caso Base

- 6 nodi (1 depot + 5 stazioni)

- Mix bilanciato di surplus/deficit

- Capacità standard K=8

  

#### Test Data 2: Depot Sbilanciato

- Depot con deficit, stazioni con surplus/deficit

- Test robustezza con depot non neutrale

  

#### Test Data 3: Solo Surplus

- Depot vuoto raccoglie da tutte le stazioni

- Test percorso di raccolta pura

  

#### Test Data 4: Solo Deficit

- Depot pieno distribuisce a tutte le stazioni

- Test percorso di distribuzione pura

  

#### Test Data 5: Caso Complesso

- 8 nodi con nodi bilanciati automaticamente saltati

- Test ottimizzazione active_nodes

  

### 6.2 Limiti del Modello

  

-  **Single-trip**: Non considera viaggi multipli

-  **Capacità**: Assume capacità sufficiente (non multi-trip)