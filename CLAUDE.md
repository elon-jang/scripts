# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

A collection of automation scripts. Currently contains a Tencent Cloud instance scheduler.

## Structure

```
tencent/
├── tc-instance-scheduler.sh  # Main scheduler script for Tencent Cloud CVM
├── install.sh                # Install script (auto-generates plist with current path)
├── uninstall.sh              # Uninstall script
├── .last-run                 # State tracking (auto-generated)
└── README.md                 # Korean documentation
```

## Commands

### Installation

```bash
cd tencent
./install.sh    # Generates plist files with current script path
./uninstall.sh  # Removes LaunchAgent schedules
```

### Manual Instance Control

```bash
./tencent/tc-instance-scheduler.sh start
./tencent/tc-instance-scheduler.sh stop
```

### Logs

```bash
cat /tmp/tc-scheduler.log     # Main log
launchctl list | grep tc-     # Check schedule status
```

## Key Implementation Details

- `install.sh` auto-detects script path and generates plist files accordingly (path-independent installation)
- Scripts use `tccli` (Tencent Cloud CLI) which requires `pyenv` path in PATH
- LaunchAgents don't inherit user shell environment - PATH must be explicitly set in scripts
- State tracking via `.last-run` file prevents duplicate executions per day
- Weekend detection uses `date +%u` (1-5 = weekdays)
- Stop mode: `STOP_CHARGING` halts CPU/memory billing (disk only)
