# syntax=docker/dockerfile:1

# Builds docling-serve (https://github.com/docling-project/docling-serve) with
# ROCm PyTorch instead of the default CPU/CUDA wheels. Mirrors upstream's
# Containerfile + Makefile `docling-serve-rocm-image` target, which selects the
# ROCm torch group via UV_SYNC_EXTRA_ARGS.

ARG BASE_IMAGE=quay.io/sclorg/python-312-c9s:c9s
ARG UV_IMAGE=ghcr.io/astral-sh/uv:0.8.19
ARG MIMALLOC_VERSION=v3.2.8

FROM ${BASE_IMAGE} AS mimalloc
ARG MIMALLOC_VERSION
USER 0
RUN dnf install -y --best --nodocs --setopt=install_weak_deps=False gcc gcc-c++ make cmake git \
    && git clone --depth 1 --branch ${MIMALLOC_VERSION} https://github.com/microsoft/mimalloc.git /opt/mimalloc \
    && cmake -S /opt/mimalloc -B /opt/mimalloc/out && make -C /opt/mimalloc/out

FROM ${UV_IMAGE} AS uv_stage

FROM ${BASE_IMAGE}

ARG VERSION
# ROCm 6.3 torch group, straight from upstream's docling-serve-rocm-image target.
ARG UV_SYNC_EXTRA_ARGS="--no-group pypi --group rocm72 --no-extra flash-attn"

USER 0
WORKDIR /opt/app-root/src

COPY --from=mimalloc /opt/mimalloc/out/libmimalloc.so /usr/local/lib/libmimalloc.so

RUN dnf -y install --best --nodocs --setopt=install_weak_deps=False dnf-plugins-core git \
    && git clone --depth 1 --branch "v${VERSION}" https://github.com/docling-project/docling-serve.git /tmp/docling-serve \
    && cp -a /tmp/docling-serve/. /opt/app-root/src/ \
    && rm -rf /tmp/docling-serve \
    && dnf config-manager --enable crb \
    && dnf -y update \
    && dnf install -y --best --nodocs --setopt=install_weak_deps=False $(cat os-packages.txt) \
    && dnf -y clean all \
    && rm -rf /var/cache/dnf \
    && chown -R 1001:0 /opt/app-root/src \
    && chmod -R g=u /opt/app-root/src

ENV \
    TESSDATA_PREFIX=/usr/share/tesseract/tessdata/ \
    OMP_NUM_THREADS=4 \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    PYTHONIOENCODING=utf-8 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PROJECT_ENVIRONMENT=/opt/app-root \
    DOCLING_SERVE_ARTIFACTS_PATH=/opt/app-root/src/.cache/docling/models

USER 1001

RUN --mount=from=uv_stage,source=/uv,target=/bin/uv \
    umask 002 \
    && uv sync --frozen --no-dev --all-extras ${UV_SYNC_EXTRA_ARGS}

ARG MODELS_LIST="layout tableformer picture_classifier rapidocr easyocr"
RUN HF_HUB_DOWNLOAD_TIMEOUT=90 HF_HUB_ETAG_TIMEOUT=90 \
    docling-tools models download -o "${DOCLING_SERVE_ARTIFACTS_PATH}" ${MODELS_LIST}

EXPOSE 5001

ENV LD_PRELOAD=/usr/local/lib/libmimalloc.so
CMD ["docling-serve", "run"]
