# syntax=docker/dockerfile:1
# SpeedRunners (Switch) title front door. Plain HTTP on 23610 (serves /healthz);
# online play itself is NEX on switch-nex (requested port base 22360).
FROM --platform=$BUILDPLATFORM golang:1.26-alpine@sha256:d8fb4fff81351d1107e8cf6e1e542e556dcb78bb55e70631c65813e4a4e685dd AS build
ARG TARGETOS TARGETARCH
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH GOWORK=off go build -trimpath -buildvcs=false -ldflags="-s -w" -o /out/speedrunnersd ./cmd/speedrunnersd

FROM gcr.io/distroless/static@sha256:4c2cd1dee442c9a99924a378c7c126fac8fef14771579ef567c3f2bdd7a5122a
COPY --from=build /out/speedrunnersd /speedrunnersd
USER nonroot:nonroot
EXPOSE 23610
ENTRYPOINT ["/speedrunnersd"]
