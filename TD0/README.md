# TD0 - Make Docker Work

## Objective
Verify the Docker installation and learn basic container operations.

## 1. Docker Installation

Verified Docker Client and Docker Engine using:

docker version

Docker Engine version: 29.8.0

## 2. Hello World

Command:

docker run --rm hello-world

Result: "Hello from Docker!"

## 3. Alpine Container

Commands:

docker run -d --name td0-alpine alpine sleep 300
docker ps --filter name=td0-alpine
docker stop td0-alpine
docker rm td0-alpine

Result: Alpine container successfully started, stopped and removed.

## Status

TD0 completed successfully.
