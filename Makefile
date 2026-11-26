.PHONY: help install dev-install check lint typecheck test test-cov clean docs run docker-build

help:
	@echo "Warnetech TURN Server - Development Commands"
	@echo ""
	@echo "Setup:"
	@echo "  make install        Install production dependencies"
	@echo "  make dev-install    Install with development tools"
	@echo ""
	@echo "Development:"
	@echo "  make check          Run all checks (lint, typecheck, tests)"
	@echo "  make lint           Run code linter (ruff, black)"
	@echo "  make typecheck      Run type checker (mypy)"
	@echo "  make test           Run tests"
	@echo "  make test-cov       Run tests with coverage report"
	@echo ""
	@echo "Operations:"
	@echo "  make run            Run dev server locally"
	@echo "  make docker-build   Build Docker image"
	@echo ""
	@echo "Maintenance:"
	@echo "  make clean          Clean build artifacts"
	@echo "  make docs           Build documentation"

install:
	pip install -e .

dev-install:
	pip install -e ".[dev,docs,deploy]"

check: lint typecheck test
	@echo ""
	@echo "✅ All checks passed!"

lint:
	@echo "Running linter..."
	ruff check src/ tests/ --fix
	black src/ tests/ --line-length 100
	@echo "✅ Linting complete"

typecheck:
	@echo "Running type checker..."
	mypy src/
	@echo "✅ Type checking complete"

test:
	@echo "Running tests..."
	pytest tests/ -v
	@echo "✅ Tests passed"

test-cov:
	@echo "Running tests with coverage..."
	pytest tests/ -v --cov-report=html
	@echo "✅ Coverage report: htmlcov/index.html"

clean:
	rm -rf build/ dist/ *.egg-info .eggs/
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	rm -rf .pytest_cache .mypy_cache htmlcov .coverage

run:
	@echo "Starting TURN server on 0.0.0.0:3478..."
	python -m turnserver.server

docker-build:
	docker build -t warnetech/turnserver:latest .

docs:
	@echo "Building documentation..."
	mkdocs build
	@echo "✅ Docs built in site/"

.DEFAULT_GOAL := help
