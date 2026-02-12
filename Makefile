# Cross-platform Makefile for media server management

up:
	@echo "Starting containers and opening dashboard..."
	@if [ "$(OS)" = "Windows_NT" ]; then \
		powershell -ExecutionPolicy Bypass -File compose-up-and-open.ps1; \
	else \
		bash -c 'docker compose up -d && xdg-open index.html || open index.html'; \
	fi

down:
	docker compose down

restart:
	docker compose restart

logs:
	docker compose logs --tail=100 -f

status:
	docker compose ps
