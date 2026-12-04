# balena-ogn-trixie

Balena deployment project for an OGN ground receiver using Debian 13 (Trixie) ARM64 receiver binaries. This repository is separate from the Balena fleet/application; deploying it is an explicit action.

## Build design

- Debian 13 Trixie slim image; ARM64 is the intended Balena target (Dockerfile also selects upstream x64 bundle for amd64 local builds)
- Runtime based on [VirusPilot/docker-ogn](https://github.com/VirusPilot/docker-ogn) and [ogn-pi34](https://github.com/VirusPilot/ogn-pi34), currently referencing the upstream 0.3.3 binary bundle
- RTL-SDR USB bus access and Balena Compose deployment metadata
- Station/SDR settings supplied via container environment variables

The receiver executable is upstream binary software downloaded during image build, not committed to this repository. Check upstream licensing, integrity and release availability before redistributing. The bundle URL currently follows upstream's mutable `master` branch; pinning an upstream release/commit and verifying checksums is a production-hardening follow-up.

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

Scaffold and review corrections committed. Image build, ARM64 compatibility, startup lifecycle, port mapping and live RTL-SDR reception remain untested on target hardware.
