# Проект

Dev Kafka VPS: Docker-конфигурация single-node Kafka + Kafka UI для тестовой среды разработки.

# Команды

- Инициализация env: `make init`
- Запуск: `make up`
- Остановка: `make down`
- Статус: `make ps`
- Логи: `make logs`
- Проверка compose: `docker compose config`
- Создать тестовый топик: `make test-topic`
- Список топиков: `make topics`

# Стандарты

- Не коммитить `.env` и другие файлы с секретами.
- Все изменяемые параметры выносить в `.env.example`.
- Сохранять compose совместимым с обычным `docker compose`.
- Kafka предназначена для dev-среды, не для production-кластера.

# Архитектура

- `compose.yaml` поднимает два сервиса:
  - `kafka`: single-node Kafka в KRaft-режиме.
  - `kafka-ui`: веб-интерфейс для управления Kafka.
- Внутренний bootstrap для контейнеров: `kafka:19092`.
- Внешний bootstrap для локальных машин: `${KAFKA_ADVERTISED_HOST}:${KAFKA_PUBLIC_PORT}`.
- Доступ снаружи ограничивается firewall на VPS.
