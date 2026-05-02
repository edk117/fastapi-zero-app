# FastAPI Zero App

FastAPI-приложение с Docker-сборкой, версионными тегами и автообновлением через Watchtower.

## Возможности

- FastAPI API (`/`, `/health`, `/items`, `/getCurrentDate`)
- Docker и Docker Compose
- Multi-arch сборка (`linux/amd64`, `linux/arm64`)
- Публикация образов с тегами `VERSION` и `latest`
- Автообновление контейнера через Watchtower

## Структура проекта

```text
.
├── main.py              # Основной FastAPI-код и endpoints
├── requirements.txt     # Python-зависимости приложения
├── Dockerfile           # Инструкции сборки Docker-образа
├── docker-compose.yml   # Локальный запуск сервисов через Compose
├── deploy_config.yaml   # Параметры развертывания (шаблон)
├── Makefile             # Команды сборки, запуска и push образов
└── README.md            # Документация по проекту
```

## Быстрый старт

```bash
make help
make build
make run
```

Приложение будет доступно на `http://localhost:8000`.

## API endpoints

- `GET /`
- `GET /health`
- `GET /getCurrentDate`
- `GET /items`
- `GET /items/{id}`
- `POST /items`
- `PUT /items/{id}`
- `DELETE /items/{id}`

## Работа с образами

В `Makefile`:

- `IMAGE_NAME = fastapi-zero-app`
- `VERSION = 1.0.1`
- `REGISTRY ?= your-dockerhub-username`

Это значит:

- без параметров push пойдет в `your-dockerhub-username/...`
- для своего Docker Hub указывай логин явно:

```bash
make bp REGISTRY=your-real-dockerhub-username
```

## Makefile: описание и возможности

`Makefile` автоматизирует типовые Docker-операции для проекта.

- `make help`: показать список доступных команд.
- `make build`: собрать multi-arch образ и проставить два тега: `VERSION` и `latest`.
- `make run`: собрать и запустить контейнер локально на `8000`.
- `make bp`: выполнить login в Docker Hub и отправить оба тега (`VERSION`, `latest`) в registry.
- `make stop`: остановить контейнеры, запущенные из `$(IMAGE_NAME):latest`.
- `make logs`: смотреть логи контейнера приложения.
- `make clean`: остановить контейнер и удалить локальные образы `VERSION` и `latest`.
- `make compose-up`: поднять сервисы из `docker-compose.yml`.
- `make compose-down`: остановить сервисы из `docker-compose.yml`.
- `make check-secrets`: проверить наличие `.env`, `.env.local`, `.env.production`.
- `make scan`: заглушка под сканирование уязвимостей (Trivy).

Основные переменные:

- `IMAGE_NAME`: имя образа (сейчас `fastapi-zero-app`).
- `VERSION`: фиксированная версия релиза (сейчас `1.0.1`).
- `REGISTRY`: namespace/registry для push. По умолчанию `your-dockerhub-username`, обычно переопределяется:

```bash
make bp REGISTRY=your-real-dockerhub-username
```

## Локальный запуск через Docker Compose

```bash
docker-compose up --build
```

Остановка:

```bash
docker-compose down
```

## Деплой + Watchtower (проверка автообновления)

1. Собери и отправь новый образ:

```bash
make bp REGISTRY=your-real-dockerhub-username
```

2. На сервере контейнер приложения должен быть запущен с тегом `latest`, например:

```bash
docker run -d \
  --name fastapi-app \
  -l com.centurylinklabs.watchtower.enable=true \
  -p 8000:8000 \
  your-real-dockerhub-username/fastapi-zero-app:latest
```

3. Проверь, что Watchtower обновил контейнер:

```bash
docker logs -f watchtower
```

Ищи строки типа:

- `Found new ... image`
- `Stopping /fastapi-app`
- `Creating /fastapi-app`
- `Updated=1`

4. Проверь новый код через API:

```bash
curl http://localhost:8000/getCurrentDate
```

## Версионирование тегов

- Версионные теги (`1.0.1`, `1.0.2`) используй как фиксированные релизы.
- `latest` используй для автообновления через Watchtower.
- Не перезаписывай старые релизные теги новым содержимым.

## Лицензия

MIT
