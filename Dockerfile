FROM golang:1.27.4-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
ARG VERSION=0.2.0-dev
RUN go test -mod=readonly ./... && CGO_ENABLED=0 go build -mod=readonly -trimpath -ldflags "-X main.version=${VERSION}" -o /driver .
FROM docker.io/litestream/litestream:0.5.19@sha256:d079dc4d93507f3ac8c7b6a34ede85433056002eacc463f401dc5624e7fff25c AS litestream
FROM python:3.13.18-alpine3.24@sha256:7984cf56ceaddebe4fefeb75d64000b9f45d8b77b11a09b24524da6cdc3af0c8
RUN apk add --no-cache util-linux
COPY --from=build /driver /usr/local/bin/sqlite-csi
COPY --from=litestream /usr/local/bin/litestream /usr/local/bin/litestream
ENTRYPOINT ["/usr/local/bin/sqlite-csi"]
