# TinyMUSH Docker Guide

This guide explains how to run TinyMUSH in a Docker container.

## Quick Start

### Using Docker Compose (Recommended)

1. Build and start the container:
   ```bash
   docker-compose up -d
   ```

2. View logs:
   ```bash
   docker-compose logs -f
   ```

3. Stop the container:
   ```bash
   docker-compose down
   ```

### Using Docker directly

1. Build the image:
   ```bash
   docker build -t tinymush:latest .
   ```

2. Run the container:
   ```bash
   docker run -d \
     --name tinymush \
     -p 6250:6250 \
     -v $(pwd)/data/db:/home/tinymush/game/db \
     -v $(pwd)/data/logs:/home/tinymush/game/logs \
     -v $(pwd)/data/backups:/home/tinymush/game/backups \
     tinymush:latest
   ```

3. View logs:
   ```bash
   docker logs -f tinymush
   ```

4. Stop the container:
   ```bash
   docker stop tinymush
   docker rm tinymush
   ```

## Configuration

### Port Mapping

The default TinyMUSH port is 6250. You can change the host port by modifying the port mapping:

```yaml
ports:
  - "7000:6250"  # Access on host port 7000
```

### Data Persistence

The following directories are mounted as volumes to persist data:

- `./data/db` - Database files
- `./data/logs` - Log files
- `./data/backups` - Backup files

### Custom Configuration

To use a custom configuration file, uncomment the config volume mount in `docker-compose.yml`:

```yaml
volumes:
  - ./configs/netmush.conf:/home/tinymush/game/configs/netmush.conf:ro
```

Then copy the example config and modify it:

```bash
cp game/configs/netmush.conf.example configs/netmush.conf
# Edit configs/netmush.conf as needed
```

## Connecting to the MUSH

Once running, connect to the MUSH using a telnet client:

```bash
telnet localhost 6250
```

Default credentials:
- Username: `#1`
- Password: `potrzebie`

## Container Shell Access

To access a shell inside the running container:

```bash
docker exec -it tinymush /bin/bash
```

## Troubleshooting

### Check if the container is running

```bash
docker ps
```

### View container logs

```bash
docker logs tinymush
```

### Rebuild after code changes

```bash
docker-compose build --no-cache
docker-compose up -d
```

## Security Notes

- The container runs as a non-root user (tinymush) for security
- Change the default God password after first login
- Consider using a firewall or reverse proxy for production deployments
