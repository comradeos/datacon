PROJECT=datacon
COMPOSE=docker compose
DATA_DIR=./data
BACKUP_DIR=./backups
BACKUP_NAME=data_backup_$(shell date +"%Y%m%d_%H%M%S").tar
SPLIT_SIZE=1G

.PHONY: help init start stop backup restore

help:
	@echo ""
	@echo "Available commands:"
	@echo "  make help     - Show this help"
	@echo "  make init     - Pull images, build containers, start project"
	@echo "  make start    - Start previously stopped containers"
	@echo "  make stop     - Stop containers (without removal)"
	@echo "  make backup   - Create split backup of ./data (1GB chunks)"
	@echo "  make restore  - Restore ./data from backup chunks"
	@echo ""

init:
	$(COMPOSE) pull
	$(COMPOSE) build
	$(COMPOSE) up -d

start:
	$(COMPOSE) start

stop:
	$(COMPOSE) stop

backup:
	@mkdir -p $(BACKUP_DIR)
	@echo "Creating backup archive..."
	@tar -cf $(BACKUP_DIR)/$(BACKUP_NAME) $(DATA_DIR)
	@echo "Splitting archive into 1GB chunks..."
	@split -b $(SPLIT_SIZE) $(BACKUP_DIR)/$(BACKUP_NAME) $(BACKUP_DIR)/$(BACKUP_NAME).part.
	@rm $(BACKUP_DIR)/$(BACKUP_NAME)
	@echo "Backup created:"
	@ls -lh $(BACKUP_DIR)

restore:
	@echo "Restoring backup..."
	@cd $(BACKUP_DIR) && cat data_backup_*.tar.part.* > restore.tar
	@rm -rf $(DATA_DIR)
	@mkdir -p $(DATA_DIR)
	@tar -xf $(BACKUP_DIR)/restore.tar -C .
	@rm $(BACKUP_DIR)/restore.tar
	@echo "Restore complete."
