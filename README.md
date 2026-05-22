
# Recon Framework

A Bash-based reconnaissance automation framework for web security assessments and bug bounty workflows.

---

## Features

- Subdomain enumeration
- Live host detection
- Screenshot automation
- Technology fingerprinting
- Port scanning
- Vulnerability scanning
- Logging
- Localhost/lab support

---

## Tools Used

- Subfinder
- Assetfinder
- HTTPX
- GoWitness
- WhatWeb
- Nmap
- Nuclei
- Nikto

---

## Installation

```bash
sudo apt install -y \
nmap \
whatweb \
nikto

sudo apt install golang-go nmap whatweb nikto -y

go install github.com/projectdiscovery/httpx/cmd/httpx@latest
go install github.com/sensepost/gowitness@latest
go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install github.com/tomnomnom/assetfinder@latest
go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
```
### Add Go Binaries to PATH

```bash
echo 'export PATH=$PATH:~/go/bin' >> ~/.zshrc
source ~/.zshrc
```

If using bash:

```bash
echo 'export PATH=$PATH:~/go/bin' >> ~/.bashrc
source ~/.bashrc
```
---

## Usage

```bash
./recon.sh example.com
```

### Local Testing

```bash
./recon.sh localhost
```

---

## Screenshots

![Recon Output](screenshots/output.png)

---

## Sample Output

Sample scan results are available inside:

```text
sample-output/
```

---

## Disclaimer

This tool is intended for authorized security testing and educational purposes only.

Do not scan systems without permission.
