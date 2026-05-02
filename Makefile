.PHONY: help build run bp clean stop logs compose-up compose-down check-secrets scan

# Переменные
IMAGE_NAME = fastapi-zero-app
VERSION = 1.0.1
REGISTRY ?= your-dockerhub-username
FULL_IMAGE_VERSION = $(REGISTRY)/$(IMAGE_NAME):$(VERSION)
FULL_IMAGE_LATEST = $(REGISTRY)/$(IMAGE_NAME):latest

help:
	@echo "📋 Доступные команды:"
	@echo ""
	@echo "  make build        - Собрать Docker образ (оба тега: VERSION и latest)"
	@echo "  make run          - Запустить контейнер локально"
	@echo "  make bp           - Build & Push (сборка и отправка обоих тегов в registry)"
	@echo "  make stop         - Остановить контейнер"
	@echo "  make logs         - Показать логи контейнера"
	@echo "  make clean        - Удалить образ и контейнер"
	@echo "  make compose-up   - Запустить docker-compose"
	@echo "  make compose-down - Остановить docker-compose"
	@echo "  make check-secrets - Проверить наличие .env файлов"
	@echo "  make scan         - Проверить образ на уязвимости (требует Trivy)"
	@echo ""

build:
	@echo "🔨 Сборка Docker образа..."
	@echo "🔍 Проверка Dockerfile на наличие секретов..."
	@if grep -qE '(password|secret|key|token)\s*=' Dockerfile 2>/dev/null; then \
		echo "⚠️  ВНИМАНИЕ: В Dockerfile найдены потенциальные секреты!"; \
	else \
		echo "✅ Dockerfile не содержит явных секретов"; \
	fi
	@echo "📦 Сборка под платформы: linux/amd64, linux/arm64"
	@docker buildx build \
		--platform linux/amd64,linux/arm64 \
		-t $(IMAGE_NAME):$(VERSION) \
		-t $(IMAGE_NAME):latest \
		--load .
	@echo "✅ Образ собран с тегами: $(IMAGE_NAME):$(VERSION) и $(IMAGE_NAME):latest"

run: build
	@echo "🚀 Запуск контейнера..."
	docker run -p 8000:8000 $(IMAGE_NAME):latest

check-secrets:
	@echo "🔍 Проверка наличия конфиденциальных файлов..."
	@if [ -f .env ]; then \
		echo "⚠️  ВНИМАНИЕ: Найден файл .env!"; \
		echo "   Убедитесь, что он не содержит секретов для продакшена"; \
	else \
		echo "✅ Файл .env не найден"; \
	fi
	@if [ -f .env.local ]; then \
		echo "⚠️  ВНИМАНИЕ: Найден файл .env.local!"; \
	else \
		echo "✅ Файл .env.local не найден"; \
	fi
	@if [ -f .env.production ]; then \
		echo "⚠️  ВНИМАНИЕ: Найден файл .env.production!"; \
	else \
		echo "✅ Файл .env.production не найден"; \
	fi

bp: check-secrets
	@echo "📤 Отправка образов в registry..."
	@docker login docker.io
	@docker buildx build \
		--platform linux/amd64,linux/arm64 \
		-t $(FULL_IMAGE_VERSION) \
		-t $(FULL_IMAGE_LATEST) \
		--push .
	@echo "✅ Образы успешно загружены (multi-arch):"
	@echo "   - $(FULL_IMAGE_VERSION) [amd64, arm64]"
	@echo "   - $(FULL_IMAGE_LATEST) [amd64, arm64]"

stop:
	@echo "⛔ Остановка контейнера..."
	docker stop $$(docker ps -q --filter "ancestor=$(IMAGE_NAME):latest") || echo "Нет запущенных контейнеров"
	@echo "✅ Контейнер остановлен"

logs:
	@echo "📋 Логи контейнера:"
	docker logs -f $$(docker ps -q --filter "ancestor=$(IMAGE_NAME):latest") || echo "Контейнер не запущен"

clean: stop
	@echo "🧹 Удаление образов и контейнеров..."
	docker rmi $(IMAGE_NAME):$(VERSION) $(IMAGE_NAME):latest || echo "Образы не найдены"
	@echo "✅ Очистка завершена"

compose-up:
	@echo "🐳 Запуск docker-compose..."
	docker-compose up -d
	@echo "✅ Сервисы запущены"

compose-down:
	@echo "⛔ Остановка docker-compose..."
	docker-compose down
	@echo "✅ Сервисы остановлены"

.DEFAULT_GOAL := help
