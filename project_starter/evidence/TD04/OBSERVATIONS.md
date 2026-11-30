# TD4 - Docker Compose

I configured three services with Docker Compose: PostgreSQL, the Python API and Nginx.

During the first startup, Nginx could not read its configuration file because of a permission problem. PostgreSQL and the API were healthy.

I changed the file permissions to 644 and recreated only the proxy container.

After this correction, all three services were healthy and the HTTP requests returned status 200.

The data from TD3 was preserved. Only Nginx was accessible from the host on port 8080.

The startup error and the successful tests are saved in the evidence folder. The specific 502 incident exercise is still pending.
