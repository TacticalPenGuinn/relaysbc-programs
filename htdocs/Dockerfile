# Use a lightweight base image
FROM alpine:latest

# Install necessary tools: make, sed, and coreutils (for cat)
RUN apk add --no-cache make sed coreutils

# Set working directory
WORKDIR /app

# Copy project files (Makefile, source HTML files, and images)
COPY Makefile ./
COPY *.html ./
COPY *.gif *.jpg ./
COPY entrypoint.sh ./

RUN mkdir -p /app/build

# Run the make command to build HTML files
ENTRYPOINT ["make", "all"]
