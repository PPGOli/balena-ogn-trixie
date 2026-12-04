# balena-ogn-trixie

Balena deployment project for an OGN ground receiver using Debian 13 (Trixie) ARM64 receiver binaries. This repository is separate from the Balena fleet/application; deploying it is an explicit action.

## Build design

- Debian 13 Trixie slim image; ARM64 is the intended Balena target (Dockerfile also selects upstream x64 bundle for amd64 local builds)
- Runtime based on [VirusPilot/docker-ogn](https://github.com/VirusPilot/docker-ogn) and [ogn-pi34](https://github.com/VirusPilot/ogn-pi34), using the upstream 0.3.3 ARM64/x64 bundle and pinning `ogn-pi34` source revision `5759a4c906cc640fca04607bf855113c5a115e6f` for both archive and geoid grid
- RTL-SDR USB bus access and Balena Compose deployment metadata
- Station/SDR settings supplied via container environment variables

The receiver executable is upstream binary software downloaded during image build, not committed to this repository. Check upstream licensing, integrity and release availability before redistributing. The upstream archive is pinned by source commit, but it is not cryptographically checksum-verified yet. The upstream commit is unsigned; this pin provides repeatable source selection, not a publisher authenticity guarantee.

## Hardware

- Balena-supported ARM64 device; initial target Raspberry Pi 4 64-bit
- RTL-SDR USB receiver, appropriate 868 MHz antenna in Europe, network connectivity
- Correct antenna coordinates and altitude above mean sea level

## Configuration

For local Docker Compose:

```sh
cp config.vars.example config.vars
# edit config.vars with station coordinates, station name and SDR values
docker compose --env-file config.vars up -d --build
```

Required values: `STATION_LAT`, `STATION_LON`, `STATION_ALT_MSL_M`, and `STATION_NAME` (maximum 9 characters; follow the [OGN naming convention](https://wiki.glidernet.org/receiver-naming-convention)).

SDR settings: `SDR_868_SERIAL`, `SDR_868_PPM` (0 for a TCXO unless measured otherwise), `SDR_868_BIAS_T_ENABLE` (1 only when Bias-T is needed), and `FREQ_PLAN` (0 automatic; 1 EU/Africa).

Do not commit populated `config.vars`, contact details, secrets, or credentials. The example file is safe to commit.

## Ports

- 8082: OGN RF processor status page
- 8083: OGN demodulator/decoder status page (provided by current upstream 0.3.3 build)
- 50000 and 50001: receiver/procServ TCP interfaces proxied from loopback

Check upstream documentation and actual listeners after the first image/device test; these ports have not yet been validated in this container build.

## Balena deployment

1. Confirm the intended Balena target. The discussed destination is `gh_diveinstructor/balena-ogn`.
2. Configure station/SDR variables as application or device environment variables in BalenaCloud.
3. From this repository, explicitly select and push to the intended fleet, e.g. `balena push gh_diveinstructor/balena-ogn`.
4. Inspect device logs and verify SDR detection, OGN reception and status endpoints.

**This repository does not auto-deploy to BalenaCloud.** A Git commit does not change the running fleet. Do not push until the target and station configuration are verified.

## Upstream references

- [VirusPilot/docker-ogn](https://github.com/VirusPilot/docker-ogn) — container recipe/configuration
- [VirusPilot/ogn-pi34](https://github.com/VirusPilot/ogn-pi34) — setup script and receiver bundle
- [OGN receiver documentation](https://wiki.glidernet.org/ogn-receiver-hardware-and-software)

## Status

An ARM64 GitHub Actions build workflow has been added (`.github/workflows/build-arm64.yml`) and will run on pushes, pull requests and manual dispatch. This environment has no Docker/Podman/Balena Engine, so I could not execute a local build here. CI build completion, runtime startup, port mapping and live RTL-SDR reception still require confirmation.


## Build validation

- CI builds the image for `linux/arm64` only; it does not publish an image or deploy to Balena.
- Local x64 build: `docker build --platform linux/amd64 -t balena-ogn-trixie:local ./receiver`
- ARM64 build with Buildx: `docker buildx build --platform linux/arm64 -t balena-ogn-trixie:arm64 ./receiver`
- Check the Actions run for package installation and archive extraction success before attempting a Balena push.
- Runtime acceptance still needs an ARM64 Pi test: confirm `rtlsdr-ogn` starts, the SDR serial is detected, both status pages answer, TCP 50000/50001 are reachable, and packets are actually being received/forwarded.
