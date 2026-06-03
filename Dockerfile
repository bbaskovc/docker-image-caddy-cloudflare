###############################################
# Build Caddy with Cloudflare DNS Plugin
###############################################

FROM caddy:builder AS builder

# Specify a Caddy version (helps with reproducibility)
ARG CADDY_VERSION=v2.11.4

# Build Caddy with Cloudflare DNS plugin
RUN xcaddy build \
    --with github.com/caddy-dns/cloudflare \
    --version ${CADDY_VERSION}

###############################################
# Runtime Image
###############################################

FROM caddy:latest

# Copy the custom-built Caddy binary from builder
COPY --from=builder /usr/bin/caddy /usr/bin/caddy

# Add metadata
LABEL maintainer="Blaž Baškovč <blaz.baskovc@gmail.com>" \
      description="Caddy with Cloudflare DNS plugin" \
      org.opencontainers.image.source="https://github.com/bbaskovc/docker-image-caddy-cloudflare"

# Optional: Expose ports (Caddy defaults)
# EXPOSE 80
# EXPOSE 443
# EXPOSE 2019

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD /usr/bin/caddy version || exit 1

# Optional: Copy your Caddyfile into the image (uncomment to use)
# COPY Caddyfile /etc/caddy/Caddyfile

# Default command (inherited from base image)
# CMD ["caddy", "run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
