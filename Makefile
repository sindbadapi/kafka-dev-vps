COMPOSE ?= docker compose
TOPIC ?= dev.test

.PHONY: init up down restart ps logs test-topic topics

init:
	cp -n .env.example .env

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) up -d

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f

topics:
	$(COMPOSE) exec kafka kafka-topics --bootstrap-server localhost:19092 --list

test-topic:
	$(COMPOSE) exec kafka kafka-topics \
		--bootstrap-server localhost:19092 \
		--create \
		--if-not-exists \
		--topic $(TOPIC) \
		--partitions 1 \
		--replication-factor 1
