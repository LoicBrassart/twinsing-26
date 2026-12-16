include .env

DUMP_DIR := database/dumps
DATE := $(shell date +%Y-%m-%d_%H%M%S)
OPTS := --clean --if-exists --no-owner --no-privileges

.PHONY: db-schema db-dump db-restore

db-schema:
	@mkdir -p database
	@pg_dump --schema-only $(OPTS) -f database/schema.sql "$(DB_URL)"

db-dump:
	@mkdir -p $(DUMP_DIR)
	@pg_dump $(OPTS) -f $(DUMP_DIR)/$(DATE).sql "$(DB_URL)"

db-restore:
	@test -n "$(file)" || { echo "Usage: make db-restore file=chemin/du/dump.sql"; exit 1; }
	@psql "$(DB_URL)" -v ON_ERROR_STOP=1 --single-transaction -f "$(file)"
