FROM debian:trixie-slim

ARG TARGETARCH
ENV BLOOD_CC=clang \
    BLOOD_TOOLCHAIN_AUTO=0 \
    PATH="/opt/blood:${PATH}" \
    HOME=/tmp

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl clang lld build-essential git \
    && rm -rf /var/lib/apt/lists/*

COPY docker/SHA256SUMS.txt /tmp/blood-sha256.txt
RUN set -eux; \
    case "$TARGETARCH" in \
      amd64) platform=linux-x86_64 ;; \
      arm64) platform=linux-arm64 ;; \
      *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    version=0.0.30; \
    archive="blood-${version}-${platform}.tar.gz"; \
    cd /tmp; \
    curl --fail --silent --show-error --location --retry 3 \
      "https://github.com/anomalyco/blood/releases/download/v${version}/${archive}" -o "$archive"; \
    grep -F "  $archive" blood-sha256.txt > blood-archive.sha256; \
    sha256sum --check blood-archive.sha256; \
    mkdir /opt/blood; \
    tar -xzf "$archive" -C /opt/blood; \
    test -x /opt/blood/blood; \
    test -s /opt/blood/std-store/sysroot.k2; \
    rm "$archive" blood-sha256.txt blood-archive.sha256; \
    blood --version; \
    clang --version

WORKDIR /workspace
COPY --chown=1000:1000 . .
RUN chown 1000:1000 /workspace
USER 1000:1000
ENTRYPOINT ["blood"]
CMD ["test", "--engine", "native"]
