FROM node:22-alpine

# Install only curl for health checks
RUN apk add --no-cache curl

# Create app directory
WORKDIR /app

# Copy package files first for better caching
COPY package*.json ./

# Install only production dependencies
RUN npm ci --only=production && npm cache clean --force

# Copy application code
COPY bridge.js ./

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S bridge -u 1001 -G nodejs

# Change to non-root user
USER bridge

# Expose the proxy port
EXPOSE 8443

# Add health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD curl -f http://localhost:8443/health || exit 1

# Run the bridge
CMD ["node", "bridge.js"]