<<<<<<< HEAD
# Linux System Administration & Automation Toolkit

## Project Overview
The Linux System Administration & Automation Toolkit is a menu-driven Bash project designed to simplify common Linux system administration tasks.

It provides a centralized dashboard to perform file backup and restoration, system monitoring, log analysis, process monitoring, disk utilization analysis, and automated maintenance.

## Objectives
- Automate file backup and restoration.
- Monitor CPU, memory, and disk utilization.
- Analyze system log files.
- Monitor running processes and services.
- Identify disk usage and large files.
- Perform safe temporary-file cleanup.
- Archive older log files.
- Generate system and maintenance reports.

## Technologies Used
- Operating System: Ubuntu Linux
- Shell: Bash Scripting
- Editor: Visual Studio Code
- Tools: tar, find, df, free, ps, systemctl, awk, grep

## Project Structure
```text
Linux_Admin_Toolkit/
├── dashboard.sh
├── backup.sh
├── monitor.sh
├── log_analyzer.sh
├── process_monitor.sh
├── maintenance.sh
├── scheduled_report.sh
├── sample_Data/
├── backups/
├── restored/
├── reports/
├── logs/
└── README.md
```

## Modules

### 1. File Backup and Restoration
Creates compressed backup archives, restores files, and maintains activity logs.

### 2. System Monitoring
Displays CPU usage, memory usage, disk utilization, hostname, kernel information, and uptime.

### 3. Log File Analysis
Counts ERROR and WARNING entries and generates analysis reports.

### 4. Process, Service and Disk Analysis
Displays running processes, checks service status, and analyzes disk utilization.

### 5. Automated Maintenance
Scans temporary files, performs user-confirmed cleanup, archives old log files, and generates maintenance reports.

### 6. Integrated Dashboard
Provides a centralized menu to access all project modules.

## How to Run

1. Open the project directory in Ubuntu terminal.
2. Make the scripts executable:

```bash
chmod +x *.sh
```

3. Run the main dashboard:

```bash
./dashboard.sh
```

## Testing and Validation
- Backup and restoration verification.
- Invalid archive handling.
- Empty log file testing.
- Process and service monitoring.
- Temporary-file cleanup confirmation.
- Old log archive verification.
- Invalid menu option handling.
- Shell script syntax validation.

## Conclusion
This project demonstrates the practical use of Bash scripting for Linux system administration and automation. It combines multiple administrative operations into a single menu-driven toolkit and generates reports to support system monitoring and maintenance.
=======
# Linux_Admin_Toolkit
>>>>>>> 96d7429022d331b7f60af402610623aca3ad4bbe
