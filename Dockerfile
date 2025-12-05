# Build stage
FROM debian:bookworm-slim AS builder

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    libcrypt-dev \
    libgdbm-dev \
    libpcre3-dev \
    git \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /build

# Copy source code
COPY . .

# Build TinyMUSH with install prefix set to /home/tinymush/game
RUN cmake -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/home/tinymush/game && \
    cmake --build build && \
    cmake --install build

# Runtime stage
FROM debian:bookworm-slim

# Install runtime dependencies only
RUN apt-get update && apt-get install -y \
    libcrypt1 \
    libgdbm6 \
    libpcre3 \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user for running the server
RUN useradd -m -u 1000 tinymush

# Set working directory
WORKDIR /home/tinymush/game

# Copy built game from builder
COPY --from=builder --chown=tinymush:tinymush /home/tinymush/game /home/tinymush/game

# Switch to non-root user
USER tinymush

# Expose default TinyMUSH port
EXPOSE 6250

# Create an entrypoint script
COPY --chown=tinymush:tinymush <<EOF /home/tinymush/game/docker-entrypoint.sh
#!/bin/sh
echo "Starting TinyMUSH server on port 6250..."
echo "Default God password: potrzebie"
exec ./netmush -d configs/netmush.conf
EOF

RUN chmod +x docker-entrypoint.sh

# Start TinyMUSH
ENTRYPOINT ["./docker-entrypoint.sh"]
