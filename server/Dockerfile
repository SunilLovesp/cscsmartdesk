# Build from the project root:  docker build -f server/Dockerfile -t smartdesk-license .
FROM dart:stable AS build
WORKDIR /src
COPY packages/license_protocol packages/license_protocol
COPY server server
WORKDIR /src/server
RUN dart pub get && dart build cli -t bin/server.dart -o /out

FROM debian:stable-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
# The bundle holds the server and the SQLite library it loads.
COPY --from=build /out/bundle /app
WORKDIR /data
ENV DATABASE=/data/licenses.db PORT=8080
EXPOSE 8080
# SIGNING_KEY and ADMIN_TOKEN come from the platform's secret settings.
CMD ["/app/bin/server"]
