#!/bin/bash

# Ollama Bridge Stop Script
# Simple script to stop the proxy service

set -e

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_info "Stopping Ollama Bridge..."

# Stop the service
if docker-compose down; then
    print_success "Bridge service stopped successfully!"
else
    print_info "No running containers to stop"
fi

# Clean up any orphaned containers
docker container prune -f >/dev/null 2>&1 || true

print_info "Bridge service is now stopped"