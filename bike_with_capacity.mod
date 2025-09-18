set nodes ordered;
param c{nodes} >= 0;             # bici presenti
param s{nodes} >= 0;             # bici richieste
param t{nodes, nodes};           # tempi di percorrenza
param K >= 0;                    # capacità del furgone

# Controllo fattibilità locale: ogni nodo non può richiedere più bici di quelle totali presenti
check{i in nodes}: s[i] <= sum{j in nodes} c[j];

# Bilancio netto per nodo (positivo = surplus da raccogliere, negativo = deficit da servire)
param balance{i in nodes} := c[i] - s[i];

# Controllo fattibilità globale: bilancio totale deve essere zero
check: sum{i in nodes} balance[i] = 0;

# Nodi che richiedono servizio (depot + nodi sbilanciati)
set active_nodes := {first(nodes)} union {i in nodes: balance[i] != 0};
set arcs := active_nodes cross active_nodes;

# Numero di nodi
param n := card(active_nodes);

# Variabili (solo per nodi attivi)
var x{arcs} binary;
var u{active_nodes} >= 0, <= n-1, integer;   # per eliminazione sottocicli
var load{active_nodes} integer >= 0, <= K;   # carico del furgone al nodo x

# Obiettivo
minimize Total_Time: sum{(i,j) in arcs} t[i,j] * x[i,j];

# VINCOLI TSP (solo per nodi attivi)
subject to ingresso{i in active_nodes}:
    sum{(j,i) in arcs} x[j,i] = 1;

subject to uscita{i in active_nodes}:
    sum{(i,j) in arcs} x[i,j] = 1;

# ELIMINAZIONE SOTTOCICLI (MTZ)
subject to sequenza{(i,j) in arcs: j != first(nodes)}:
    u[j] - u[i] >= n * x[i,j] + 1 - n

subject to nodo_partenza:
    u[first(nodes)] = 0;

subject to capacity_balance_lower{(i,j) in arcs: i != j}:
    load[j] >= load[i] + balance[j] - K * (1 - x[i,j]);

subject to capacity_balance_upper{(i,j) in arcs: i != j}:
    load[j] <= load[i] + balance[j] + K * (1 - x[i,j]);

# Carico iniziale al deposito
subject to depot_start_load:
    load[first(nodes)] = if(balance[first(nodes)] > 0) then balance[first(nodes)] else 0;

subject to No_Self_Loop{i in active_nodes}:
    x[i,i] = 0;
