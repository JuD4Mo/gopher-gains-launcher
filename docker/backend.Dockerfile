FROM golang:1.25-bookworm
RUN go install github.com/air-verse/air@v1.64.0
WORKDIR /app
