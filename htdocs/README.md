# htdocs - Relay Computer Documentation

This directory contains the source files and build system for generating HTML documentation for the Relay Single Board Computer (SBRC) project.

## Overview

The documentation is built from modular HTML source files that are combined using a Makefile to create complete web pages. Each page consists of:

- A common header (`header-src.html`)
- Page-specific content (e.g., `index-src.html`, `arch-src.html`)
- A common footer (`footer-src.html`)

## Files

### Source Files
- `header-src.html` - Common page header with navigation
- `footer-src.html` - Common page footer
- `*-src.html` - Content source files for each documentation page
- `*.gif`, `*.jpg` - Images used in the documentation

### Build Files
- `Makefile` - Build script that combines source files into complete HTML pages
- `Dockerfile` - Container definition for building in Docker
- `docker-compose.yml` - Docker Compose configuration for the build process
- `entrypoint.sh` - Docker entrypoint script

## Building the Documentation

### Using Make (Local Build)
To build the HTML documentation locally:

```bash
make all
```

This will create the built HTML files in the `build/htdocs/` directory.

### Using Docker
To build using Docker (recommended for consistency):

```bash
docker-compose up
```

Or using Docker directly:

```bash
docker build -t relay-htdocs .
docker run -v $(pwd)/../build:/app/build relay-htdocs
```

## Output

The build process generates the following HTML pages in `build/htdocs/`:

- `index.html` - Main documentation page
- `history.html` - History of relay computers
- `relays.html` - Information about relays
- `circuits.html` - Relay circuit design
- `cond.html` - Condition logic
- `arch.html` - Computer architecture
- `iset.html` - Instruction set
- `example-code.html` - Example code
- `usage.html` - Usage instructions
- `semi.html` - Semiconductor information
- `tools.html` - Tools documentation
- `serial.html` - Serial communication

## Publishing

To publish the documentation to SourceForge (requires appropriate permissions):

```bash
make publish
```

This will upload the built HTML files and images to the SourceForge web hosting.

## Dependencies

- `make` - Build system
- `sed` - Text processing for header substitution
- `cat` - File concatenation

For Docker builds, these are included in the Alpine Linux base image.