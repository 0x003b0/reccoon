# RECCOON
**RECCOON** è uno script di **Reconnaissance** sviluppato in Bash, progettato per automatizzare e velocizzare le fasi iniziali di un'attività di Penetration Testing. 

L'obiettivo dello script è eliminare la frammentazione tipica della fase di ricognizione: orchestra un'intera suite di tool open source in un'unica pipeline esecutiva, riducendo gli interventi manuali e organizzando la raccolta delle informazioni in uno workspace pulito e ordinato.

![Reccoon Preview](img/reccoon.png)


## 📌 Indice

- [Caratteristiche principali](#caratteristiche-principali)
- [Prerequisiti](#prerequisiti)
- [Installazione](#installazione)
- [Usage](#️usage)
- [Struttura del Workspace Generato](#struttura-del-workspace-generato)
- [Autore](#autore)

## Caratteristiche principali

- **Enumerazione Passiva:** Esecuzione parallela di `subfinder`, `findomain` e `assetfinder`.
- **Resolver DNS Aggiornati:** Download della lista resolver da *Trickest* e validazione in tempo reale tramite `resolvalid`.
- **Enumerazione Attiva:** Esecuzione parallela di `puredns` e `shuffledns` previa verifica e sanificazione dei resolver DNS.
- **Port Scanning (Opzionale):** Scansione delle porte sui sottodomini trovati mediante `naabu`.
- **HTTP Probing & Tech Fingerprinting:** Interrogazione con `httpx`/`httpx-toolkit` per l'estrazione di Status Code, Content-Length, Content-Type, Page Title, indirizzi IP, Favicon hash e rilevamento dello stack tecnologico.
- **Parsing e Categorizzazione degli Status Code:** Isolamento e smistamento degli host in sotto-directory dedicate (es. `/200`, `/301`, `/403`, `/404`).
- **Deduplicazione e Workspace Organizzato:** Eliminazione dei record duplicati e archiviazione strutturata all'interno di una directory dedicata con data e nome del target.

> [!NOTE]
> #### Cos'è un Resolver DNS?
> Un resolver è un server DNS ricorsivo, la cui funzione principale è tradurre nomi di dominio in indirizzi IP attraverso il processo di risoluzione DNS. 
>
> #### Perché la lista dei Resolver DNS è necessaria?
>
> I tool di enumerazione attiva integrati nello script (`puredns` e `shuffledns`) **richiedono obbligatoriamente una lista di resolver DNS** per eseguire la fase di bruteforce. Tali strumenti generano e inviano massivamente query DNS agli indirizzi IP presenti in lista, chiedendo a ciascun server:
>
> > *"Qual è l'indirizzo IP associato a `<wordlist-word>.<dominio-target>.com`?"*
>
> I Resolver (DNS Recursive Server pubblici) ricevono le query, interrogano i server autoritativi del target e indicano se il sottodominio esiste o no.
>
> **Perché è indispensabile distribuire la lista su più IP?**  
> Inviare migliaia di query a un solo server DNS ne causerebbe il blocco immediato per rate-limiting. Usare una lista di resolver distribuisce il carico su più IP, evitando blocchi e garantendo una scansione fluida.

## Prerequisiti

Per utilizzare questo script è necessario disporre di un ambiente Linux con i seguenti componenti installati:

### 1. Ambiente di sistema & Utility
- **Bash** (>= 4.2)
- `curl`

### 2. Tool di Reconnaissance
- [subfinder](https://github.com/projectdiscovery/subfinder)
- [findomain](https://github.com/Findomain/Findomain)
- [assetfinder](https://github.com/tomnomnom/assetfinder)
- [resolvalid](https://github.com/vortexau/resolvalid)
- [puredns](https://github.com/d3mondev/puredns)
- [shuffledns](https://github.com/projectdiscovery/shuffledns)
- [naabu](https://github.com/projectdiscovery/naabu)
- [httpx](https://github.com/projectdiscovery/httpx)

### 3. Wordlist
Se non viene fornita una wordlist tramite argomento, lo script ricerca automaticamente il file `subdomains-top1million-110000.txt` (dalla suite [SecLists](https://github.com/danielmiessler/SecLists)) nei seguenti percorsi standard:
- `/usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt`
- `/usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt`
- `$HOME/seclists/Discovery/DNS/subdomains-top1million-110000.txt`


### 4. Verifica le dipendenze con un solo comando
Copia ed esegui questo comando nel terminale per effetturare un controllo completo su tutti i tool e utility richieste dallo script:

```bash
{ echo ""; [ "${BASH_VERSINFO[0]}" -ge 4 ] && printf "%-16s \033[0;32m[OK]\033[0m (v%s)\n" "bash (>= 4.2):" "${BASH_VERSION%%-*}" || printf "%-16s \033[0;31m[NOT FOUND]\033[0m\n" "bash (>= 4.2):"; for cmd in subfinder findomain assetfinder resolvalid puredns shuffledns naabu curl; do command -v "$cmd" >/dev/null 2>&1 && printf "%-16s \033[0;32m[OK]\033[0m\n" "$cmd:" || printf "%-16s \033[0;31m[NOT INSTALLED]\033[0m\n" "$cmd:"; done; if command -v httpx-toolkit >/dev/null 2>&1; then printf "%-16s \033[0;32m[OK]\033[0m (httpx-toolkit)\n" "httpx:"; elif command -v httpx >/dev/null 2>&1; then printf "%-16s \033[0;32m[OK]\033[0m (httpx)\n" "httpx:"; else printf "%-16s \033[0;31m[NOT INSTALLED]\033[0m\n" "httpx:"; fi; { [ -f /usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt ] || [ -f /usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt ] || [ -f "$HOME/seclists/Discovery/DNS/subdomains-top1million-110000.txt" ]; } && printf "%-16s \033[0;32m[OK]\033[0m\n" "wordlist:" || printf "%-16s \033[0;31m[NOT FOUND]\033[0m\n" "wordlist:"; }
```

## Installazione

1. Clona il repository o scarica lo script sul tuo sistema:
   ```bash
   git clone [https://github.com/tuo-username/subdomain-enum.git](https://github.com/tuo-username/reccoon.git)
   cd reccoon
    ```
2. Rendi lo script eseguibile
   ```bash
   chmod +x reccoon.sh
   ```
3. (Opzionale) Sposta lo script nel PATH di sistema per invocarlo da qualsiasi directory
    ```bash
    sudo mv reccoon.sh /usr/local/bin/reccoon
    ```

## Usage

```bash
./reccoon.sh "<company-name>" <domain-target> [wordlist]
```

### Parametri

| Parametro | Obbligatorio | Descrizione |
| :--- | :---: | :--- |
| `<company-name>` | **Sì** | Nome del target. Verrà convertito in minuscolo ed utilizzato per la creazione della cartella. |
| `<domain-target>` | **Sì** | Dominio da analizzare (es: `example.com`). |
| `[wordlist]` | No | Percorso della wordlist per la fase di enumerazione attiva. |

### Esempi d'uso:
Esecuzione base con wordlist di default:
```bash
./reccoon.sh "example test" example.com
``` 
Esecuzione con wordlist personalizzata:
```bash
./reccoon.sh "example test" example.com /usr/share/wordlists/user-wordlist.txt
```

## Struttura del Workspace Generato

Lo script crea una root directory con formato `AAAAMMGG_<company-name>`. All'interno vengono organizzati gli output come segue:

```bash
YYYYMMDD_<company-name>/
└── recon/
    ├── subdomains/
    |   ├── all-subdomains_<nome-target>.txt   
    |   └── sources/                           
    |       ├── assetfinder-report.txt
    |       ├── findomain-report.txt
    |       ├── puredns-report.txt
    |       ├── resolvers.txt
    |       ├── shuffledns-report.txt
    |       └── subfinder-report.txt
    ├── port-scanning/
    |   └── open-ports_<nome-target>.txt   
    └── http-probing/
        ├── http-probing_<nome-target>.txt 
        └── status-codes/                          
            ├── <status-code>_hosts.txt
            ├── <status-code>_hosts.txt
            ├── .
            ├── .
            ├── .
            └── <status-code>_hosts.txt
```

### Esempio:
Di seguito viene mostrata un'esecuzione dello script sul target [pentest-ground](https://pentest-ground.com/) (ambiente creato appositamente per svolgere attività di penetration testing autorizzate):


![Subdomain Enumeration Preview](img/subdomain-enum-example.jpg)

## Autore
- **GitHub:** [@0x003b0](https://github.com/0x003b0)
