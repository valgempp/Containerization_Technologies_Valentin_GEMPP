# TD01 - Observations

## Docker image

I used the pinned Nginx image provided by the course:

nginxinc/nginx-unprivileged:1.29-alpine@sha256:8059701048a6cc7d64e8ab2812a44be70161bfa9ecfc01d69e95b8ff2a648705

The container was exposed only on the local machine with:

127.0.0.1:8080 -> 8080/tcp

## Running container

The first container ID was:

6902de522996f4ea67b8040bdfa4cdc6d0fe8e940c6e2e643e356b392dc5bdd1

`docker ps` showed that the container was running.

`docker top td01-web` showed the Nginx master process and worker processes.

`docker port td01-web` showed:

8080/tcp -> 127.0.0.1:8080

A request with curl returned:

HTTP/1.1 200 OK

This proves that the Nginx web server was reachable on port 8080.

## Stop and start

I stopped the container with `docker stop td01-web`.

After the stop, `docker ps -a` showed:

Exited (0)

A curl request failed because nothing was listening on port 8080.

I started the container again with `docker start td01-web`.

The container ID was still:

6902de522996f4ea67b8040bdfa4cdc6d0fe8e940c6e2e643e356b392dc5bdd1

The ID stayed the same because `docker start` starts the existing container. It does not create a new container.

## Remove and recreate

I stopped and removed the first container. Then I executed `scripts/td01-run.sh` again.

The new container ID was:

abe7db23f23df13197749a34d18121b622e4a4b7c3bb5125c9c1713372759245

The ID was different because the previous container was removed and Docker created a new container.

After recreation, curl returned:

HTTP/1.1 200 OK

The web service was working again.

## Final state

At the end of TD01, I stopped and removed `td01-web`.

The container was removed, but the pinned Nginx image and `scripts/td01-run.sh` were kept.

The final checks confirmed that:
- the script syntax was valid;
- the `td01-web` container was removed;
- the pinned Nginx image was still available.
