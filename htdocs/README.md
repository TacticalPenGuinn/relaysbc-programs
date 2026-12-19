# htdocs

HTML documentation for the Relay Trainer. Pages are assembled from
`header-src.html`, a `*-src.html` body, and `footer-src.html`. Images stay
next to the generated HTML so the site can be opened as a static tree.

Generated files are written to `build/` and are not committed.

## Local build

```bash
make all
```

This writes the assembled HTML and the GIF/JPEG files those pages reference
into `build/`. Open `build/index.html` in a browser, or serve that directory.

`make clean` removes `build/`.

## Docker

The image is a multi-stage Alpine build pinned to `alpine:3.25.1`. The
`builder` stage runs `make all` and exits. The default `serve` stage copies
that site into a static file server.

Build and run from this directory.

### Serve the docs

```bash
docker compose up --build docs
```

Then open http://127.0.0.1:8080/

`docker compose up --build` also starts `docs`. Stop it with
`docker compose down`.

The server runs as a non-root user and listens on port 8080.

### Build files onto the host

The builder writes `build/` and exits. It does not start a web server.

```bash
mkdir -p build
docker compose --profile build run --rm -u "$(id -u):$(id -g)" builder
```

The same result with the Docker CLI:

```bash
docker build --target builder -t relaysbc-htdocs-builder .
docker run --rm -u "$(id -u):$(id -g)" -v "$(pwd)/build:/src/build" relaysbc-htdocs-builder
```

Pass `-u` so the files in `build/` are owned by your user.

To serve a previously built tree without Compose:

```bash
docker build -t relaysbc-htdocs .
docker run --rm -p 8080:8080 relaysbc-htdocs
```
