FROM golang:1.25.3 AS builder

ARG ARCH=linux

# Set Environment Variables
SHELL ["/bin/bash", "-c"]
ENV HOME=/app
ENV CGO_ENABLED=0

# Install Packages
RUN apt-get update -q && apt-get -y install unzip

WORKDIR /app

# Build Application
COPY . .
RUN NO_DIRTY=true make build
RUN chmod +x /app/build/infracost

# Application
FROM alpine:3.22.2 AS app

WORKDIR /root/

# Create a non-root user to run Infracost
RUN addgroup -S infracost && adduser -S infracost -G infracost
USER infracost

COPY --from=builder /app/build/infracost /usr/bin/

ENTRYPOINT [ "infracost" ]
