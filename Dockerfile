# Use the official Rust image as the build environment
FROM rust:1 AS builder

WORKDIR /app

# Copy Cargo.toml and Cargo.lock first to cache dependencies
COPY Cargo.toml Cargo.lock ./
RUN mkdir src
RUN echo "fn main() {}" > src/main.rs
RUN cargo fetch --locked

# Copy the source code
COPY . .

# Build the release binary using exactly the versions in Cargo.lock
RUN cargo build --release --locked

# Use a minimal base image
FROM debian:12-slim

WORKDIR /app

# Run as an unprivileged user
RUN useradd --system --no-create-home --shell /usr/sbin/nologin kvdb

# Copy the compiled binary from the builder
COPY --from=builder /app/target/release/kvdb_rs /app/kvdb_rs

USER kvdb

# Set the startup command
CMD ["./kvdb_rs"]
