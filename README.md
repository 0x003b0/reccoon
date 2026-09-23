# RECCOON

[![Bash](https://img.shields.io/badge/Language-Bash-blue.svg)](https://www.gnu.org/software/bash/)
[![Reconnaissance Tool](https://img.shields.io/badge/Topic-Reconnaissance-red.svg)](https://github.com/topics/reconnaissance-tool)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Uno script Bash automatizzato !!!!!<<per l'enumerazione passiva e attiva dei sottodomini. Esegue molteplici tool in parallelo, gestisce il recupero e la validazione dei resolver DNS in tempo reale e organizza l'output in un workspace dedicato per ciascun target<<<<<.

![Subdomain Enumeration Preview](img/subdomain-enum.JPG)

## 📌 Indice

- [Caratteristiche principali](#caratteristiche-principali)
- [Prerequisiti](#prerequisiti)
- [Installazione](#installazione)
- [Usage](#️usage)
- [Struttura del Workspace Generato](#struttura-del-workspace-generato)
- [Autore](#autore)

## Caratteristiche principali
- **Enumerazione Passiva Multithreaded:** Esecuzione parallela di `subfinder`, `findomain` e `assetfinder`.
- **Resolver DNS Aggiornati:** Download automatico della lista resolver da *Trickest* e validazione in tempo reale tramite `resolvalid`.
- **Enumerazione Attiva (Bruteforce):** Esecuzione parallela di `puredns` e `shuffledns` previa verifica e sanificazione dei resolver DNS.
- **Deduplicazione e Workspace Organizzato:** Aggregazione dei risultati finali, pulizia dei duplicati e archiviazione ordinata dei report intermedi all'interno di una directory generata con data e nome del target.
- **Scansione porte**
- **Probing HTTP dei sottodomini**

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
- [naabu]
- [httpx] 

### 3. Wordlist
Se non viene fornita una wordlist tramite argomento, lo script ricerca automaticamente il file `subdomains-top1million-110000.txt` (dalla suite [SecLists](https://github.com/danielmiessler/SecLists)) nei seguenti percorsi standard:
- `/usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt`
- `/usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt`
- `$HOME/seclists/Discovery/DNS/subdomains-top1million-110000.txt`


### 4. Verifica le dipendenze con un solo comando
Copia ed esegui questo comando nel terminale per effetturare un controllo completo su tutti i tool e utility richieste dallo script:

```bash
{ echo ""; [ "${BASH_VERSINFO[0]}" -ge 4 ] && printf "%-16s \033[0;32m[OK]\033[0m (v%s)\n" "bash (>= 4.2):" "${BASH_VERSION%%-*}" || printf "%-16s \033[0;31m[NOT FOUND]\033[0m\n" "bash (>= 4.2):"; for cmd in subfinder findomain assetfinder resolvalid puredns shuffledns curl; do command -v "$cmd" >/dev/null 2>&1 && printf "%-16s \033[0;32m[OK]\033[0m\n" "$cmd:" || printf "%-16s \033[0;31m[NOT INSTALLED]\033[0m\n" "$cmd:"; done; { [ -f /usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt ] || [ -f /usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt ] || [ -f "$HOME/seclists/Discovery/DNS/subdomains-top1million-110000.txt" ]; } && printf "%-16s \033[0;32m[OK]\033[0m\n" "wordlist:" || printf "%-16s \033[0;31m[NOT FOUND]\033[0m\n" "wordlist:"; }


DA INSERIRE ANCHE CONTROLLO DI NAABU e HTTPX
```

## Installazione

1. Clona il repository o scarica lo script sul tuo sistema:
   ```bash
   git clone [https://github.com/tuo-username/subdomain-enum.git](https://github.com/tuo-username/subdomain-enum.git)
   cd subdomain-enum
    ```
2. Rendi lo script eseguibile
   ```bash
   chmod +x subdomain-enum.sh
   ```
3. (Opzionale) Sposta lo script nel PATH di sistema per invocarlo da qualsiasi directory
    ```bash
    sudo mv subdomain-enum.sh /usr/local/bin/subdomain-enum
    ```

## Usage

```bash
./subdomain-enum.sh "<company-name>" <domain-target> [wordlist]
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
./subdomain-enum.sh "example test" example.com
``` 
Esecuzione con wordlist personalizzata:
```bash
./subdomain-enum.sh "example test" example.com /usr/share/wordlists/user-wordlist.txt
```

## Struttura del Workspace Generato

Lo script crea una root directory con formato `AAAAMMGG_<company-name>`. All'interno vengono organizzati sia il file finale deduplicato che tutti i singoli report generati dai vari tool:

```bash
YYYYMMDD_<company-name>/
└── recon/
    └── subdomains/
        ├── all-subdomains_<nome-target>.txt   <-- Output finale unico e deduplicato
        └── sources/                           <-- Report singoli e file di supporto
            ├── assetfinder-report.txt
            ├── findomain-report.txt
            ├── puredns-report.txt
            ├── resolvers.txt
            ├── shuffledns-report.txt
            └── subfinder-report.txt



            QUI DOVREBBE GENERARE ANCHE CARTELLA "ports", "probing" allo stesso livello di "subdomains" e poi nella cartella /recon genera l'output finale 
```

### Esempio:
Di seguito viene mostrata un'esecuzione dello script sul target [pentest-ground](https://pentest-ground.com/) (ambiente creato appositamente per svolgere attività di penetration testing autorizzate):


![Subdomain Enumeration Preview](img/subdomain-enum-example.jpg)

## Autore
- **GitHub:** [@0x003b0](https://github.com/0x003b0)
