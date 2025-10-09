# Netdata Monitoring Project

This project demonstrates how to set up a **basic monitoring dashboard** using [Netdata](https://www.netdata.cloud/).  
It includes scripts to install Netdata, generate test load, and clean up the system.

---

## Features
- Install Netdata on a Linux system
- Monitor system metrics: CPU, memory, disk I/O
- Access dashboard at `http://<server-ip>:19999`
- Custom chart via **StatsD**
- Simple CPU usage **alert rule** (>80%)
- Shell scripts to automate setup, testing, and cleanup

---

## Project Structure
- `setup.sh` → Installs & configures Netdata (with alerts + StatsD enabled)
- `test_dashboard.sh` → Generates synthetic load & sends demo metrics
- `cleanup.sh` → Removes Netdata and cleans up configs/logs

---

## Usage

### 1. Clone the repo
```bash
git clone https://github.com/<your-username>/netdata-monitoring.git
cd netdata-monitoring
chmod +x setup.sh test_dashboard.sh cleanup.sh
```

### 2. Setup Netdata
```bash
./setup.sh
```
Dashboard available at:
```
http://<your-server-ip>:19999
```

### 3. Test the dashboard
```
./test_dashboard.sh
```
Check charts:
- CPU (System → CPU)
- Disk I/O
- Custom chart `demo.requests` (StatsD section)

### 4. Cleanup
```bash
./cleanup.sh
```

--- 

### Requirements
- Linux server (Ubuntu, Debian, CentOS, Rocky, Fedora, Amazon Linux)
- Internet access to fetch packages
- curl, nc (netcat), and optionally stress or stress-ng

https://roadmap.sh/projects/simple-monitoring-dashboard
