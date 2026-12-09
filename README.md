# RECCOON

![Security Tool](https://img.shields.io/badge/Purpose-Reconnaissance-red)
![Field](https://img.shields.io/badge/Field-Cybersecurity-black)
![Status](https://img.shields.io/badge/Status-In%20Progress-yellow)

**RECCOON** is a Bash reconnaissance script built to automate and accelerate the initial stages of a penetration test.

Designed to delete manual recon fragmentation, it chains together a comprehensive suite of open-source tools into a single automated pipeline-cutting down on manual tasks and outputting all gathered data into a clean, structured workspace.

![Subdomain Enumeration Preview](img/reccoon.png)

## 📌 Table of Contents

- [Key Features](#key-features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Output Workspace Structure](#output-workspace-structure)
- [Roadmap](#roadmap)
- [Author](#author)


## Key Features

- **Passive Enumeration:** Concurrent execution of `subfinder`, `findomain`, and `assetfinder`.
- **Up-to-Date DNS Resolvers:** Fetches the latest resolver list from *Trickest* and validates them in real time via `resolvalid`.
- **Active Enumeration:** Concurrent execution of `puredns` and `shuffledns` following DNS resolver verification and sanitization.
- **Port Scanning (Optional):** Scans discovered subdomains for open ports using `naabu`.
- **HTTP Probing & Tech Fingerprinting:** Probes targets with `httpx`/`httpx-toolkit` to extract status codes, content lengths, content types, page titles, IP addresses, favicon hashes, and underlying tech stacks.
- **Status Code Parsing & Categorization:** Isolates and sorts live hosts into dedicated subdirectories based on HTTP status (e.g., `/200`, `/301`, `/403`, `/404`).
- **Deduplication & Structured Workspace:** Strips duplicate records and organizes all output into a clean, timestamped, target-specific directory.


> [!NOTE]
> #### What is a DNS Resolver?
> A resolver is a recursive DNS server whose primary role is to translate human-readable domain names into IP addresses through the DNS resolution process.
>
> #### Why is a DNS Resolver List Required?
>
> The active enumeration tools integrated into the script (`puredns` and `shuffledns`) **strictly require a list of DNS resolvers** to run the brute-forcing phase. These tools generate and blast high-volume DNS queries to the IP addresses in the list, asking each server:
>
> > *"What is the IP address associated with `<wordlist-word>.<target-domain>.com`?"*
>
> The resolvers (public recursive DNS servers) receive these queries, query the target's authoritative nameservers, and determine whether the subdomain exists.
>
> **Why is distributing queries across multiple IPs essential?**  
> Flooding a single DNS server with thousands of queries would trigger immediate rate-limiting or IP bans. Using a curated resolver list balances the load across multiple IPs, preventing throttling and ensuring a smooth, uninterrupted scan.

## Prerequisites

To run this script, you need a Linux environment with the following dependencies installed:

### 1. System Environment & Utilities
- **Bash** (>= 4.2)
- `curl`

### 2. Reconnaissance Tools
- [subfinder](https://github.com/projectdiscovery/subfinder)
- [findomain](https://github.com/Findomain/Findomain)
- [assetfinder](https://github.com/tomnomnom/assetfinder)
- [resolvalid](https://github.com/vortexau/resolvalid)
- [puredns](https://github.com/d3mondev/puredns)
- [shuffledns](https://github.com/projectdiscovery/shuffledns)
- [naabu](https://github.com/projectdiscovery/naabu)
- [httpx](https://github.com/projectdiscovery/httpx)

### 3. Wordlist
If no wordlist is provided via CLI argument, the script automatically searches for `subdomains-top1million-110000.txt` (from [SecLists](https://github.com/danielmiessler/SecLists)) in the following standard paths:
- `/usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt`
- `/usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt`
- `$HOME/seclists/Discovery/DNS/subdomains-top1million-110000.txt`


### 4. One-Command Dependencies Check
Copy and run this command in your terminal to perform a full check of all tools, utilities, and other dependencies required by the script:

```bash
{ echo ""; [ "${BASH_VERSINFO[0]}" -ge 4 ] && printf "%-16s \033[0;32m[OK]\033[0m (v%s)\n" "bash (>= 4.2):" "${BASH_VERSION%%-*}" || printf "%-16s \033[0;31m[NOT FOUND]\033[0m\n" "bash (>= 4.2):"; for cmd in subfinder findomain assetfinder amass resolvalid massdns puredns shuffledns naabu curl; do command -v "$cmd" >/dev/null 2>&1 && printf "%-16s \033[0;32m[OK]\033[0m\n" "$cmd:" || printf "%-16s \033[0;31m[NOT INSTALLED]\033[0m\n" "$cmd:"; done; if command -v httpx-toolkit >/dev/null 2>&1; then printf "%-16s \033[0;32m[OK]\033[0m (httpx-toolkit)\n" "httpx:"; elif command -v httpx >/dev/null 2>&1; then printf "%-16s \033[0;32m[OK]\033[0m (httpx)\n" "httpx:"; else printf "%-16s \033[0;31m[NOT INSTALLED]\033[0m\n" "httpx:"; fi; { [ -f /usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt ] || [ -f /usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt ] || [ -f "$HOME/seclists/Discovery/DNS/subdomains-top1million-110000.txt" ]; } && printf "%-16s \033[0;32m[OK]\033[0m\n" "wordlist:" || printf "%-16s \033[0;31m[NOT FOUND]\033[0m\n" "wordlist:"; }
```

### EXTRA: One-Command Dependency Installation on Kali Linux
1. Update your Kali Linux environment:
```bash
sudo apt update && sudo apt upgrade -y
```
2. Install the dependencies by running the following command in your terminal:

```bash
{ sudo apt install -y git curl build-essential make gcc golang-go subfinder findomain assetfinder naabu httpx-toolkit && [ -d /usr/share/seclists ] || sudo git clone --depth 1 https://github.com/danielmiessler/SecLists.git /usr/share/seclists && [ -d /tmp/massdns ] || git clone https://github.com/blechschmidt/massdns.git /tmp/massdns && make -C /tmp/massdns && sudo cp /tmp/massdns/bin/massdns /usr/local/bin/ && rm -rf /tmp/massdns && export GOSUMDB=off && go install -v github.com/mmarting/resolvalid@latest && go install -v github.com/d3mondev/puredns/v2@latest && go install -v github.com/projectdiscovery/shuffledns/cmd/shuffledns@latest && go install -v github.com/owasp-amass/amass/v4/cmd/amass@latest && sudo cp ~/go/bin/* /usr/local/bin/; }
```

**NOTE:** Installing tools like `puredns` and `shuffledns` may occasionally fail, throwing an error and aborting the process. In most cases, simply re-running the command resolves the issue.

Once the installation succeeds, re-verify the dependencies using the command in Step 4.

## Installation

1. Clone the repository:
   ```bash
   git clone [https://github.com/your-username/reccoon.git](https://github.com/tuo-username/reccoon.git)
    ```
2. Make the script executable:
   ```bash
   chmod +x reccoon.sh
   ```
3. (Optional) Move the script to your system PATH to run it from any directory:
    ```bash
    sudo mv reccoon.sh /usr/local/bin/reccoon
    ```

## Usage

```bash
./reccoon.sh "<company-name>" <domain-target> [wordlist]
```

### Parameters

| Parameter | Required | Description |
| :--- | :---: | :--- |
| `<company-name>` | **Yes** | Target name. Automatically converted to lowercase and used to generate the output directory. |
| `<domain-target>` | **Yes** | Target domain to scan (e.g., `example.com`). |
| `[wordlist]` | No | Path to the custom wordlist for the active enumeration phase. |

### Usage Examples
Basic run with the default wordlist:
```bash
./reccoon.sh "example test" example.com
``` 
Run with a custom wordlist:
```bash
./reccoon.sh "example test" example.com /usr/share/wordlists/user-wordlist.txt
```

## Output Workspace Structure

The script creates a root directory formatted as `YYYYMMDD_<company-name>`, organizing all output as follows:

```bash
YYYYMMDD_<company-name>/
└── 📁 recon/
    ├── 📁 subdomains/
    │   ├── 📄 all-subdomains_<nome-target>.txt
    │   └── 📁 sources/
    │       ├── 📄 assetfinder-report.txt
    │       ├── 📄 findomain-report.txt
    │       ├── 📄 puredns-report.txt
    │       ├── 📄 resolvers.txt
    │       ├── 📄 shuffledns-report.txt
    │       └── 📄 subfinder-report.txt
    ├── 📁 port-scanning/
    │   └── 📄 open-ports_<nome-target>.txt
    └── 📁 http-probing/
        ├── 📄 http-probing_<nome-target>.txt
        ├── 📁 200/
        │   └── 📄 200_hosts.txt
        ├── 📁 301/
        │   └── 📄 301_hosts.txt
        ├── 📁 404/
        │   └── 📄 404_hosts.txt
        └── 📁 <status-code>/
            └── 📄 <status-code>_hosts.txt
```


### Example

The following demonstrates a sample run against [pentest-ground](https://pentest-ground.com/) (an environment purpose-built for authorized penetration testing):


![Reccoon example Preview](img/example-reccoon.png)

## Roadmap
- **Out-of-Scope Subdomains** `[IN PROGRESS]`: Allow users to define and exclude out-of-scope subdomains during a reconnaissance run.

## Author
- **GitHub:** [@0x003b0](https://github.com/0x003b0)

## Workflow

```text
                    +----------------------+
                    |        START         |
                    | ./reccoon.sh         |
                    | company domain       |
                    | [wordlist]           |
                    +----------+-----------+
                               |
                               v
                    +----------------------+
                    |    Workspace Setup   |
                    | YYYYMMDD_company     |
                    +----------+-----------+
                               |
                               v
                    +----------------------+
                    | Custom Wordlist      |
                    | Provided?            |
                    +----------+-----------+
                         /           \
                       YES            NO
                        |              |
                        v              v
                 +-------------+  +-------------+
                 | Load Custom |  |   Default   |
                 |  Wordlist   |  |  Wordlist   |
                 +------+------+  +------+------+
                        |                |
                        +--------+-------+
                                 |
                                 v
                    +----------------------+
                    | Passive & Active     |
                    | Subdomain Enumeration|
                    +----------+-----------+
                               |
                               v
                    +----------------------+
                    | Move Raw Tool Output |
                    | to /sources          |
                    +----------+-----------+
                               |
                               v
                    +----------------------+
                    | Run Naabu Scan?      |
                    +----------+-----------+
                         /           \
                       YES            NO
                        |              |
                        v              |
                 +-------------+       |
                 | Run Naabu   |       |
                 | Port Scan   |       |
                 +------+------+       |
                        |              |
                        v              |
                 +-------------+       |
                 | Open Ports? |       |
                 +------+------+       |
                    /       \          |
                  YES        NO        |
                   |          |        |
                   v          |        |
             +-----------+    |        |
             | Run httpx |    |        |
             | on Ports  |    |        |
             +-----+-----+    |        |
                   |          |        |
                   |          +--------+
                   |               |
                   |               v
                   |       +---------------+
                   |       | Run httpx on  |
                   |       | Subdomains    |
                   |       +-------+-------+
                   |               |
                   +-------+-------+
                           |
                           v
                +----------------------+
                | Organize Output by   |
                | HTTP Status Code     |
                +----------+-----------+
                           |
                           v
                +----------------------+
                | RECONNAISSANCE        |
                | COMPLETE              |
                +----------------------+ 
```

## Workflow

```mermaid
graph TD;
    A[Start] --> B[Workspace Setup];
    B --> C{Custom Wordlist};
    C -->|Yes| D[Load Custom Wordlist];
    C -->|No| E[Load Default Wordlist];
    D --> F[Subdomain Enumeration];
    E --> F;
    F --> G[Move Outputs to Sources];
    G --> H{Run Naabu};
    H -->|Yes| I[Run Port Scan];
    H -->|No| L[HTTP Probing];
    I --> J{Open Ports Found};
    J -->|Yes| K[HTTP Probing on Open Ports];
    J -->|No| L;
    K --> M[Organize by HTTP Status];
    L --> M;
    M --> N[Reconnaissance Complete];
```
