# Kafka Dev VPS

Docker-конфигурация для тестовой Kafka-среды на VPS.

Состав:

- Kafka в single-node KRaft-режиме, без ZooKeeper.
- Kafka UI для просмотра топиков, сообщений и consumer groups.
- Внешний доступ к Kafka по домену/IP без SSH-туннеля.
- Настройки через `.env`, без секретов в репозитории.

## Быстрый старт

```bash
cp .env.example .env
```

Отредактируй `.env`:

```dotenv
KAFKA_ADVERTISED_HOST=kafka.example.com
KAFKA_UI_USER=admin
KAFKA_UI_PASS=strong_password_here
```

Сгенерируй постоянный `KAFKA_CLUSTER_ID`:

```bash
docker run --rm confluentinc/cp-kafka:7.6.1 kafka-storage random-uuid
```

Вставь результат в `.env`:

```dotenv
KAFKA_CLUSTER_ID=<generated_value>
```

Запусти:

```bash
docker compose up -d
docker compose ps
```

То же через `make`:

```bash
make init
make up
make ps
```

## Подключение

Kafka bootstrap server:

```text
kafka.example.com:9092
```

Kafka UI:

```text
http://kafka.example.com:8080
```

Логин и пароль берутся из `.env`:

```dotenv
KAFKA_UI_USER=admin
KAFKA_UI_PASS=strong_password_here
```

## Firewall

Kafka в этой конфигурации использует `PLAINTEXT`, поэтому порт `9092` нельзя открывать всему интернету.

Разрешить доступ только с твоего текущего IP:

```bash
sudo ufw allow from 203.0.113.10 to any port 9092 proto tcp
sudo ufw allow from 203.0.113.10 to any port 8080 proto tcp
sudo ufw status numbered
```

Если работаешь с другой машины или сменился IP, добавь новый IP теми же командами.

Закрыть публичный доступ для всех:

```bash
sudo ufw delete allow 9092/tcp
sudo ufw delete allow 8080/tcp
```

## Проверка Kafka

Создать топик:

```bash
docker compose exec kafka kafka-topics \
  --bootstrap-server localhost:19092 \
  --create \
  --if-not-exists \
  --topic dev.test \
  --partitions 1 \
  --replication-factor 1
```

Посмотреть топики:

```bash
docker compose exec kafka kafka-topics \
  --bootstrap-server localhost:19092 \
  --list
```

Или:

```bash
make test-topic
make topics
```

Отправить сообщение:

```bash
docker compose exec kafka kafka-console-producer \
  --bootstrap-server localhost:19092 \
  --topic dev.test
```

Прочитать сообщения:

```bash
docker compose exec kafka kafka-console-consumer \
  --bootstrap-server localhost:19092 \
  --topic dev.test \
  --from-beginning
```

## Развертывание на VPS

На сервере:

```bash
mkdir -p ~/kafka
cd ~/kafka
```

После появления репозитория:

```bash
git clone <repo_url> .
cp .env.example .env
```

Заполни `.env`, затем:

```bash
docker compose pull
docker compose up -d
docker compose logs -f kafka
```

Обновление:

```bash
git pull
docker compose pull
docker compose up -d
```

## Настройка клиентов

Для локальных приложений указывай:

```dotenv
KAFKA_BROKERS=kafka.example.com:9092
```

Пример для Symfony Messenger с `enqueue/rdkafka`:

```dotenv
MESSENGER_TRANSPORT_DSN=enqueue://kafka
KAFKA_BROKERS=kafka.example.com:9092
```

## Важные замечания

- Это dev-среда, не production-кластер.
- Данные Kafka лежат в Docker volume `kafka-dev_kafka-data`.
- Не меняй `KAFKA_CLUSTER_ID` после первого запуска с сохраненным volume.
- Если меняешь `KAFKA_ADVERTISED_HOST`, перезапусти Kafka: `docker compose up -d`.
- Для доступа "с любой машины" нужно либо добавлять IP этой машины в firewall, либо отдельно внедрять защищенный доступ через VPN/SASL/SSL.
