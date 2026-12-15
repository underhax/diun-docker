FROM ghcr.io/crazy-max/diun:4.34.0@sha256:f350e8e7cc0e3b33d500e2fc462ac9273d8954327f32e2501b34b6bef5a0de3e AS donor

FROM golang:1.27.5-alpine3.25@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS go-builder

WORKDIR /build

COPY go.mod ./
COPY init/ ./init/

RUN mkdir -p /out/data /out/etc/ssl/certs && \
    chmod 0755 /out/etc /out/etc/ssl /out/etc/ssl/certs && \
    chmod 0700 /out/data && \
    cp /etc/ssl/certs/ca-certificates.crt /out/etc/ssl/certs/ca-certificates.crt && \
    chmod 0444 /out/etc/ssl/certs/ca-certificates.crt && \
    CGO_ENABLED=0 go build -ldflags="-s -w" -trimpath -o /out/init ./init

FROM scratch

COPY --from=go-builder /out/etc /etc
COPY --from=donor --chmod=0555 /usr/local/bin/diun /usr/local/bin/diun
COPY --from=go-builder --chmod=0555 /out/init /usr/local/bin/init
COPY --from=go-builder --chmod=0700 /out/data /data

ENV DIUN_DB_PATH="/data/diun.db"

ENTRYPOINT ["/usr/local/bin/init"]
CMD ["serve"]
