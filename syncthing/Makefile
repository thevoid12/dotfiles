# Syncthing: one-way Pixel -> T7 Touch backup (receive only, ignore delete)
# Usage: make help

DRIVE   := /run/media/void/T7 Touch
BACKUP  := $(DRIVE)/PhoneBackup
UI      := http://127.0.0.1:8384

.DEFAULT_GOAL := help
.PHONY: help setup install enable start stop restart status logs ui id \
        check-drive check-backup disk-usage up down

help:
	@echo "make setup       install + enable + verify backup dir + open UI"
	@echo "make install     dnf install syncthing"
	@echo "make enable      enable and start user service (starts at login)"
	@echo "make up          start syncthing now + at every login (use before a backup)"
	@echo "make down        stop syncthing now + stop it starting at login (use after a backup)"
	@echo "make start|stop|restart"
	@echo "make status      service status + drive check"
	@echo "make logs        follow syncthing logs"
	@echo "make ui          open web UI ($(UI))"
	@echo "make id          print this PC's device ID"
	@echo "make check-drive verify T7 is mounted"
	@echo "make check-backup verify $(BACKUP) exists"
	@echo "make disk-usage  size of backup on T7"

setup: install enable check-backup ui
	@echo "Done. Next: pair phone, share phone root (/storage/emulated/0) to $(BACKUP) as Receive Only + Ignore Delete + Ignore Permissions."

install:
	@command -v syncthing >/dev/null 2>&1 && echo "syncthing already installed" \
		|| sudo dnf install -y syncthing

enable:
	systemctl --user enable --now syncthing.service

up: enable check-backup ui

down:
	systemctl --user disable --now syncthing.service

start:
	systemctl --user start syncthing.service

stop:
	systemctl --user stop syncthing.service

restart:
	systemctl --user restart syncthing.service

status: check-drive
	@systemctl --user status syncthing.service --no-pager || true

logs:
	journalctl --user -u syncthing.service -f

ui:
	@xdg-open "$(UI)" >/dev/null 2>&1 || echo "Open $(UI) in a browser"

id:
	@syncthing --device-id 2>/dev/null || syncthing device-id

check-drive:
	@mountpoint -q "$(DRIVE)" \
		&& echo "OK: T7 mounted at $(DRIVE)" \
		|| { echo "ERROR: T7 not mounted at $(DRIVE)"; exit 1; }

check-backup: check-drive
	@test -d "$(BACKUP)" \
		&& echo "OK: $(BACKUP) exists" \
		|| { echo "ERROR: $(BACKUP) missing (create it manually)"; exit 1; }

disk-usage: check-backup
	@du -sh "$(BACKUP)" 2>/dev/null
