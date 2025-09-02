#!/bin/bash

# Ollama Bridge Startup Script
# Simple script to start the proxy service

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_info "Starting Ollama Bridge..."

# Check if .env exists
if [ ! -f .env ]; then
    print_warning ".env file not found. Creating from template..."
    if [ -f .env.example ]; then
        cp .env.example .env
        print_info "Created .env from .env.example"
        print_warning "Please review and edit .env file with your settings"
    else
        print_error "No .env.example found. Please create a .env file manually."
        exit 1
    fi
fi

# Check if Docker is running
if ! docker info >/dev/null 2>&1; then
    print_error "Docker is not running or not accessible"
    print_error "Please start Docker and try again"
    exit 1
fi

# Load environment variables
print_info "Loading configuration from .env..."
export $(cat .env | grep -v '^#' | xargs) >/dev/null 2>&1

# Display configuration
print_info "Configuration:"
echo "  Bridge Target: ${BRIDGE_TARGET_URL:-http://host.docker.internal:11434/v1}"
echo "  Debug Mode: ${BRIDGE_DEBUG:-false}"
echo "  Port: 8443"

# Check if port 8443 is available
if netstat -tuln 2>/dev/null | grep -q ":8443 "; then
    print_warning "Port 8443 is already in use"
    print_info "Stopping any existing containers..."
    docker-compose down >/dev/null 2>&1 || true
fi

# Start the service
print_info "Starting bridge service..."

if docker-compose up -d; then
    print_success "Bridge service started successfully!"
    echo
    print_info "Bridge is now running at: http://localhost:8443"
    print_info "Health check: curl http://localhost:8443/health"
    echo
    print_info "To view logs: docker-compose logs -f"
    print_info "To stop: docker-compose down"
else
    print_error "Failed to start bridge service"
    exit 1
fi

# Wait a moment and check if container is running
sleep 2
if docker-compose ps | grep -q "Up"; then
    print_success "Bridge is healthy and ready to use!"
else
    print_error "Bridge failed to start properly. Check logs with: docker-compose logs"
    exit 1
fi