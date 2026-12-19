# syntax=docker/dockerfile:1

FROM alpine:3.25.1 AS builder

RUN apk add --no-cache make \
    && adduser -D -H -u 1000 builder \
    && mkdir -p /src/build \
    && chown builder:builder /src /src/build

WORKDIR /src

COPY --chown=builder:builder Makefile ./
COPY --chown=builder:builder header-src.html footer-src.html ./
COPY --chown=builder:builder *-src.html ./
COPY --chown=builder:builder *.gif *.jpg ./

USER builder

# Bind-mount host htdocs/build onto /src/build to collect the site tree.
CMD ["make", "all"]


FROM builder AS site

RUN make all


FROM alpine:3.25.1 AS serve

RUN apk add --no-cache darkhttpd \
    && adduser -D -H -u 1000 docs

COPY --from=site --chown=1000:1000 /src/build /www

USER docs

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1

CMD ["darkhttpd", "/www", "--port", "8080", "--no-listing"]
