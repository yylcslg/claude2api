FROM golang:1.25-alpine AS builder
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY VERSION CHANGELOG.md version.go ./
COPY cmd ./cmd
COPY internal ./internal
COPY web ./web
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/claude2api ./cmd/server

FROM alpine:3.24
WORKDIR /app
RUN apk add --no-cache ca-certificates netcat-openbsd
COPY --from=builder /out/claude2api .
COPY config.example.yaml config.yaml
EXPOSE 8787
RUN mkdir -p /app/logs
CMD ["sh", "-c", "exec ./claude2api >> /app/logs/claude2api_$(date +%Y%m%d%H%M).log 2>&1"]
