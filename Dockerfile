# Stage 1: Build and cache dependencies
# Deno version pinned on purpose: bump both stages together
FROM denoland/deno:2.9.8 AS builder

WORKDIR /app

# Copy only the server directory and shared directory
COPY server/ /app/server/
COPY shared/ /app/shared/

# Cache dependencies using the config file in the server directory
RUN deno cache --config server/deno.json server/main.ts

# Stage 2: Create the final small image
FROM denoland/deno:distroless-2.9.8

WORKDIR /app

# Copy cached dependencies and source code from the builder stage
COPY --from=builder /deno-dir/ /deno-dir/
COPY --from=builder /app/server/ /app/server/
COPY --from=builder /app/shared/ /app/shared/

EXPOSE 8080

# Run as an unprivileged user (uid 1993, the deno user in the official images). The archive folder
# bind-mounted at /app/game-archives must be owned by this uid on the VPS.
USER 1993

# Set the command to run the server; it may only write finished games into the archive folder
CMD ["run", "--allow-net", "--allow-write=./game-archives", "--config", "server/deno.json", "server/main.ts"]
