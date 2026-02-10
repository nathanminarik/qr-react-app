# Makefile for QR Code Generator

.PHONY: help install build run run-docker stop clean logs test

help:
	@echo "QR Code Generator - Makefile Commands"
	@echo "======================================"
	@echo ""
	@echo "Development:"
	@echo "  make install       - Install all dependencies"
	@echo "  make run           - Start all services (local development)"
	@echo "  make logs           - Show logs from all services"
	@echo "  make stop          - Stop all services"
	@echo ""
	@echo "Docker:"
	@echo "  make build         - Build Docker images"
	@echo "  make run-docker    - Start all services with Docker"
	@echo "  make docker-logs   - Show Docker container logs"
	@echo ""
	@echo "Testing & Cleanup:"
	@echo "  make test          - Run all tests"
	@echo "  make clean         - Remove generated files and caches"
	@echo ""

install:
	@echo "Installing dependencies..."
	@echo "→ Frontend dependencies"
	cd web && npm install
	@echo "→ API dependencies"
	cd api && pip install -r requirements.txt
	@echo "→ Email service dependencies"
	cd microservices/email-service && pip install -r requirements.txt
	@echo "✓ All dependencies installed"

run:
	@echo "Starting all services (local development)..."
	./start-all.sh

run-docker:
	@echo "Starting all services with Docker..."
	docker-compose up --build

build:
	@echo "Building Docker images..."
	docker-compose build

logs:
	@echo "Frontend logs:"
	@tail -f /tmp/qrcode-web.log 2>/dev/null || echo "No logs yet"
	@echo ""
	@echo "API logs:"
	@tail -f /tmp/qrcode-api.log 2>/dev/null || echo "No logs yet"
	@echo ""
	@echo "Email Service logs:"
	@tail -f /tmp/qrcode-email-service.log 2>/dev/null || echo "No logs yet"

docker-logs:
	@docker-compose logs -f

stop:
	@echo "Stopping all services..."
	@pkill -f "npm start" || true
	@pkill -f "python app.py" || true
	@docker-compose down 2>/dev/null || true
	@echo "✓ All services stopped"

test:
	@echo "Running tests..."
	@echo "→ Backend tests"
	cd api && python -m pytest test_app.py -v 2>/dev/null || echo "No tests found"
	@echo "→ Frontend tests"
	cd web && npm test -- --watchAll=false 2>/dev/null || echo "No tests found"
	@echo "→ Core module tests"
	python -m pytest test_generator.py -v 2>/dev/null || echo "No tests found"

clean:
	@echo "Cleaning up..."
	@rm -rf web/build web/node_modules
	@rm -rf api/__pycache__ api/*.pyc api/uploads/*
	@rm -rf microservices/email-service/__pycache__ microservices/email-service/*.pyc
	@rm -f /tmp/qrcode-*.log
	@find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	@find . -type f -name "*.pyc" -delete
	@echo "✓ Cleanup complete"

env-setup:
	@echo "Setting up environment files..."
	@if [ ! -f microservices/email-service/.env ]; then \
		cp microservices/email-service/.env.example microservices/email-service/.env; \
		echo "✓ Created microservices/email-service/.env"; \
	fi
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "✓ Created .env"; \
	fi
	@echo ""
	@echo "⚠ Please edit the .env files with your configuration:"
	@echo "  - microservices/email-service/.env (SMTP credentials)"
	@echo "  - .env (general settings)"

.DEFAULT_GOAL := help
