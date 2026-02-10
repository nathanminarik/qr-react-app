#!/bin/bash

# Docker build configuration
# Optimizes Docker builds for faster iteration

# Set BuildKit for better caching and performance
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Supported commands
case "${1:-help}" in
  build)
    echo "Building Docker images with BuildKit..."
    docker-compose build --progress=plain
    ;;
  
  rebuild)
    echo "Force rebuilding Docker images..."
    docker-compose build --no-cache --progress=plain
    ;;
  
  up)
    echo "Starting containers..."
    docker-compose up
    ;;
  
  down)
    echo "Stopping containers..."
    docker-compose down
    ;;
  
  logs)
    echo "Showing container logs..."
    docker-compose logs -f "${2:-}"
    ;;
  
  clean)
    echo "Cleaning Docker resources..."
    docker-compose down -v
    docker system prune -f
    ;;
  
  *)
    echo "Docker helper script"
    echo ""
    echo "Usage: ./docker.sh <command>"
    echo ""
    echo "Commands:"
    echo "  build      - Build Docker images"
    echo "  rebuild    - Force rebuild Docker images (no cache)"
    echo "  up         - Start all containers"
    echo "  down       - Stop all containers"
    echo "  logs [svc] - Show logs (optional service: frontend, api, email-service)"
    echo "  clean      - Clean up containers and images"
    ;;
esac
