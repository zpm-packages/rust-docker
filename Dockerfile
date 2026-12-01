FROM node:24-bookworm-slim AS frontend-source

WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY vite.config.ts tsconfig.json ./
COPY resources/ resources/
COPY public/ public/

FROM frontend-source AS vite

RUN install -d -o 65534 -g 65534 node_modules/.vite node_modules/.vite-temp public/vite
ENV HOME=/tmp
USER 65534:65534
CMD ["npm", "run", "dev:vite"]

FROM frontend-source AS frontend

ARG INERTIA_SSR=false
ARG REVERB_PUBLIC_APP_ID
ARG VITE_REVERB_HOST
ARG VITE_REVERB_PORT
ARG VITE_REVERB_SCHEME
RUN export VITE_REVERB_APP_KEY="$REVERB_PUBLIC_APP_ID"; \
    if [ "$INERTIA_SSR" = true ]; then npm run build:ssr; else npm run build; fi

FROM rust:1.99-bookworm AS rust-build

WORKDIR /app
ENV CARGO_BUILD_BUILD_DIR=/app/target
ARG DOCKER_FEATURES

COPY .cargo/ .cargo/
COPY Cargo.toml Cargo.lock* build.rs ./
COPY src/ src/
COPY database/ database/
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/app/target,sharing=locked \
    cargo build --features "$DOCKER_FEATURES" \
    && binary=$(cargo metadata --no-deps --format-version 1 | python3 -c 'import json, sys; print(next(target["name"] for target in json.load(sys.stdin)["packages"][0]["targets"] if "bin" in target["kind"]))') \
    && install -D "target/debug/$binary" /out/laravel-app

FROM node:24-bookworm-slim AS ssr

WORKDIR /app
COPY --from=frontend /app/node_modules/ node_modules/
COPY --from=frontend /app/bootstrap/ssr/ bootstrap/ssr/
USER node
CMD ["node", "bootstrap/ssr/app.js"]

FROM debian:bookworm-slim AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN install -d -o 65534 -g 65534 storage storage/app storage/logs
COPY --from=rust-build /out/laravel-app /usr/local/bin/laravel-app
COPY --from=frontend /app/public/ public/
RUN install -d -o 65534 -g 65534 public/vite && ln -s vite/hot public/hot
COPY resources/views/ resources/views/
COPY --chmod=755 docker/start.sh /usr/local/bin/start-laravel

ENV SERVER_HOST=0.0.0.0 SERVER_PORT=8000
EXPOSE 8000
USER 65534:65534
ENTRYPOINT ["start-laravel"]
CMD ["serve"]
