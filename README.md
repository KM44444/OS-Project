# Linux Administration Toolkit

## Operating Systems Course Project

### Project Overview

The Linux Administration Toolkit is a command-line project designed to demonstrate practical Linux system administration, Bash automation, programming environments, and Git version control.

## Development Environment

| Component | Version |
|---|---|
| Operating System | Ubuntu 24.04.4 LTS |
| Virtualization Environment | WSL2 |
| Bash | 5.2.21 |
| Python | 3.12.3 |
| GCC | 13.3.0 |
| G++ | 13.3.0 |
| OpenJDK | 21 |
| Git | 2.43.0 |
| GNU Make | 4.3 |
| Tree | 2.1.1 |

## Subproject 1: Linux Administration and Automation

| Script | Description |
|---|---|
| file_management.sh | Directory creation, file management, copying, moving, renaming, and deletion |
| search_text.sh | File searching, text processing, input validation, and report generation |
| permissions.sh | File and directory permissions, user information, and permission testing |
| system_info.sh | System, memory, storage, and process information reporting |
| backup.sh | Automated backup creation, archive listing, and restoration |
| main_menu.sh | Interactive interface integrating the administration scripts |

## Subproject 2: Programming Environment

The Student Grade Calculator is implemented in five programming languages:

- Python
- C
- C++
- Java
- Bash

Each implementation calculates the average of three grades and determines the student's result.

## Installation

Clone the repository:

```bash
git clone https://github.com/KM44444/OS-Project.git
cd OS-Project
```

Install the required dependencies:

```bash
sudo apt update
sudo apt install -y build-essential openjdk-21-jdk-headless python3 git tree
```

## Running the Administration Toolkit

```bash
bash scripts/main_menu.sh
```

### Available Operations

1. File and Directory Management
2. Search and Text Processing
3. Permissions and User Management
4. System Information Report
5. Create Backup
6. List Available Backups
7. Restore Backup
0. Exit

## Running Individual Scripts

```bash
bash scripts/file_management.sh
bash scripts/search_text.sh
bash scripts/permissions.sh
bash scripts/system_info.sh
bash scripts/backup.sh backup
bash scripts/backup.sh list
```

To restore a selected trusted backup:

```bash
bash scripts/backup.sh restore PATH_TO_ARCHIVE
```

## Running the Programming Examples

### Python

```bash
python3 programs/python/main.py
```

### C

```bash
mkdir -p build
gcc -Wall -Wextra -std=c17 programs/c/main.c -o build/grade_c
./build/grade_c
```

### C++

```bash
mkdir -p build
g++ -Wall -Wextra -std=c++17 programs/cpp/main.cpp -o build/grade_cpp
./build/grade_cpp
```

### Java

```bash
mkdir -p build/java
javac -d build/java programs/java/Main.java
java -cp build/java Main
```

### Bash

```bash
bash programs/bash/main.sh
```

## Git and GitHub

The project demonstrates:

- Local repository initialization
- Git configuration
- Staging and committing changes
- Commit history
- Reviewing modifications using Git diff
- Remote repository configuration
- Push, pull, and clone operations
- Branch creation
- Branch merging
- Merge conflict resolution

## Testing

Testing activities include:

- Bash syntax checking
- Repeated script execution
- Invalid input handling
- File permission verification
- Backup and restoration comparison
- Missing and corrupted archive handling
- Main menu integration testing
- Programming language execution
- Execution from a fresh repository clone

Actual testing evidence is maintained separately.

## Safety and Portability

- Scripts use designated test directories.
- Backup restoration uses separate directories.
- Backup names are unique to prevent overwriting.
- Dynamic project paths improve portability.
- Generated files are excluded from Git tracking.
- Administrative user and group modification commands are displayed for demonstration and are not automatically executed.

## Known Limitations

- The development environment uses Ubuntu under WSL2.
- Actual system account administration is subject to instructor permission.
- Backup restoration is intended for trusted project-generated archives.
- The Bash grade calculator requires AWK.
- Generated reports reflect the current execution environment.

## AI Assistance Disclosure

ChatGPT was used extensively during development to explain concepts, propose designs, generate and improve source code, provide testing instructions, and assist with troubleshooting.

The team is responsible for reviewing, understanding, testing, and explaining all submitted material. A detailed AI-use declaration must accompany the final submission.

## Project Repository

https://github.com/KM44444/OS-Project

## Project Status

Core implementation completed. Final documentation, verification, and academic submission preparation are in progress.
