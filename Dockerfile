# syntax=docker/dockerfile:1
FROM debian:12-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git unzip xz-utils zip \
    && rm -rf /var/lib/apt/lists/*
ENV PATH="/opt/flutter/bin:${PATH}" \
    FLUTTER_SUPPRESS_ANALYTICS=true
RUN git clone --depth 1 --branch 3.44.4 https://github.com/flutter/flutter.git /opt/flutter \
    && flutter precache --web

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile
COPY lib/ lib/
COPY web/ web/
ARG API_BASE_URL
RUN test -n "$API_BASE_URL" && flutter build web --release --no-pub \
    --dart-define="API_BASE_URL=$API_BASE_URL"

FROM caddy:2-alpine
ENV XDG_DATA_HOME=/tmp
COPY --from=build /app/build/web/ /srv/
COPY <<'EOF' /etc/caddy/Caddyfile
{
	admin off
	persist_config off
}

http://:{$PORT:8080} {
	bind 0.0.0.0
	handle /health {
		respond "ok" 200
	}
	handle {
		root * /srv
		encode zstd gzip
		try_files {path} /index.html
		file_server
	}
}
EOF
USER 10001:10001
