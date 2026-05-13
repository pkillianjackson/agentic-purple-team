.PHONY: help up down reset logs status attacker dc-shell ws01-shell ws02-shell clean-state

COMPOSE := docker compose -f lab/docker-compose.yml --project-directory lab

help:
	@echo "Agentic Purple Team — make targets"
	@echo ""
	@echo "  make up           Build and start the lab"
	@echo "  make down         Stop the lab"
	@echo "  make reset        Tear down + rebuild + restart (clean state)"
	@echo "  make logs         Tail logs from all containers"
	@echo "  make status       Show container status"
	@echo "  make attacker     Drop into a shell on the attacker workstation"
	@echo "  make dc-shell     Drop into a shell on the LDAP/AD DC"
	@echo "  make ws01-shell   Drop into a shell on ws01.lab.local"
	@echo "  make ws02-shell   Drop into a shell on ws02.lab.local"
	@echo "  make clean-state  Wipe the engagement state files (keep schemas)"

up:
	$(COMPOSE) up -d --build
	@echo ""
	@echo "Lab is up. Drop into the attacker workstation with: make attacker"

down:
	$(COMPOSE) down

reset: clean-state
	$(COMPOSE) down -v
	$(COMPOSE) up -d --build

logs:
	$(COMPOSE) logs -f --tail=50

status:
	$(COMPOSE) ps

attacker:
	$(COMPOSE) exec attacker /bin/bash

dc-shell:
	$(COMPOSE) exec dc /bin/bash

ws01-shell:
	$(COMPOSE) exec ws01 /bin/bash

ws02-shell:
	$(COMPOSE) exec ws02 /bin/bash

clean-state:
	@./scripts/reset-state.sh
