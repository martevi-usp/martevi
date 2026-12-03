.PHONY: up down build logs backend-shell frontend-shell test coverage test-docker lint clean submodules-update

up: ## start backend + frontend (dev, with reload/HMR)
	docker compose up --build

down: ## stop and remove containers
	docker compose down

build: ## rebuild images without starting
	docker compose build

logs: ## tail logs from both services
	docker compose logs -f

backend-shell: ## shell into the running backend container
	docker compose exec backend sh

frontend-shell: ## shell into the running frontend container
	docker compose exec frontend sh

test: ## run backend + frontend test/lint suites locally (no docker)
	cd backend/src && pytest -q
	cd frontend && npm run lint && npx tsc -b --noEmit

coverage: ## run backend + frontend tests and generate coverage reports
	cd backend/src && pytest --cov=martevi --cov-report=term-missing --cov-report=html:htmlcov --cov-report=xml:coverage.xml && rm -f htmlcov/.gitignore
	cd frontend && npm run coverage

submodules-update: ## pull backend/ and frontend/ each to their latest main
	git submodule update --init --remote --merge

test-docker: ## run backend + frontend test/lint suites inside the running containers (requires `make up` first)
	docker compose exec backend pytest -q
	docker compose exec frontend npm run lint
	docker compose exec frontend npx tsc -b --noEmit

clean: ## remove containers, volumes, and dangling images for this project
	docker compose down -v --remove-orphans
