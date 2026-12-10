# Variables
COMPOSE_FILE = docker/docker-compose.yml
CONTAINER_NAME = data_launchpad_postgres
DB_USER = postgres
DB_NAME = dev
BASE_REF ?= master

export DBT_PROJECT_DIR = dbt_project
export DBT_PROFILES_DIR = dbt_project
DBT = uv run dbt

# Database controls
.PHONY: help up down restart reset logs psql query pgcli

# dbt operations
.PHONY: dbt-debug dbt-run dbt-test dbt-build dbt-slim dbt-clean dbt-parse dbt-docs

# Quality & DuckDB inspection
.PHONY: lint format sql-lint sql-fix pre-commit-install pre-commit-run duckdb-tables duckdb-query

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

up: ## Start the database container and wait until healthy
	docker compose -f $(COMPOSE_FILE) up -d --wait

down: ## Stop the database container
	docker compose -f $(COMPOSE_FILE) down

restart: down up ## Restart the database

reset: ## Destroy database volume and re-run all init/seed scripts from scratch
	docker compose -f $(COMPOSE_FILE) down -v
	docker compose -f $(COMPOSE_FILE) up -d --wait

logs: ## Tail database container logs
	docker compose -f $(COMPOSE_FILE) logs -f

psql: ## Open an interactive psql shell inside the container
	docker exec -it $(CONTAINER_NAME) psql -U $(DB_USER) -d $(DB_NAME)

query: ## Run a one-off query: make query q="SELECT * FROM raw.customers;"
	@docker exec -i $(CONTAINER_NAME) psql -U $(DB_USER) -d $(DB_NAME) -c "$(q)"

pgcli: ## Open rich interactive shell with autocompletion via uv
	uv run pgcli postgresql://postgres:postgrespassword@localhost:5432/dev

dbt-debug: ## Test dbt connection to DuckDB and Postgres
	$(DBT) debug

dbt-run: ## Run dbt models
	$(DBT) run

dbt-test: ## Run dbt tests
	$(DBT) test

dbt-build: ## Build models and run tests together in DAG order
	$(DBT) build

dbt-slim: ## Run Slim CI locally (+state:modified+) against BASE_REF (default: master)
	@rm -rf prod_state /tmp/data-launchpad-base
	git worktree add --detach /tmp/data-launchpad-base $(BASE_REF)
	$(DBT) parse --project-dir /tmp/data-launchpad-base/dbt_project --profiles-dir /tmp/data-launchpad-base/dbt_project --target-path "$(CURDIR)/prod_state"
	git worktree remove --force /tmp/data-launchpad-base
	$(DBT) build --select "+state:modified+" --state "$(CURDIR)/prod_state"

dbt-clean: ## Clean dbt artifacts and local DuckDB files
	$(DBT) clean

dbt-parse: ## Parse the dbt files
	$(DBT) parse

dbt-docs: ## genereate and serve docs
	$(DBT) docs generate
	$(DBT) docs serve

# linting & formatting
lint: ## Check Python (ruff) and dbt SQL (sqlfluff)
	uv run ruff check .
	uv run sqlfluff lint dbt_project/models dbt_project/tests

format: ## Format Python (ruff) and fix dbt SQL (sqlfluff)
	uv run ruff format .
	uv run sqlfluff fix dbt_project/models dbt_project/tests

sql-lint: ## Lint dbt SQL files with sqlfluff
	uv run sqlfluff lint dbt_project/models dbt_project/tests

sql-fix: ## Auto-fix dbt SQL formatting with sqlfluff
	uv run sqlfluff fix dbt_project/models dbt_project/tests

pre-commit-install: ## Install git pre-commit hooks
	uv run pre-commit install

pre-commit-run: ## Run all pre-commit hooks across the repository
	uv run pre-commit run --all-files

# duckdb
duckdb-tables: ## List all tables and views in DuckDB
	@uv run python -c "import duckdb; con = duckdb.connect('warehouse.duckdb'); print(con.sql('SHOW TABLES;'))"

duckdb-query: ## Query DuckDB: make duckdb-query q="SELECT * FROM dim_customers;"
	@uv run python -c "import duckdb; con = duckdb.connect('warehouse.duckdb'); print(con.sql('$(q)'))"
