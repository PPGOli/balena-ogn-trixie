# balena-ogn-trixie

Balena deployment project for an OGN ground receiver using Debian 13 (Trixie) ARM64 receiver binaries. This repository is separate from the Balena fleet/application; deploying it is an explicit action.

## Current implementation

- Debian 13 Trixie slim, ARM64 container
- Runtime/build pattern adapted from [VirusPilot/docker-ogn](https://github.com/VirusPilot/docker-ogn) and [ogn-pi34](https://github.com/VirusPilot/ogn-pi34), currently referencing the upstream 0.3.3 ARM64 bundle
- RTL-SDR USB passthrough and Balena Compose deployment metadata
- Runtime station settings supplied through environment variables

The OGN decoder includes upstream binary components. This project does not commit binary archives; the image build downloads them from upstream. Review upstream licensing/availability before mirroring or redistributing.

## Hardware

- Balena-supported ARM64 device (initial target Raspberry Pi 4 64-bit; Pi 3 64-bit/Pi 5 need validation on the actual fleet)
- RTL-SDR USB receiver, suitable 868 MHz antenna in Europe, network connectivity
- Correct station coordinates and altitude above mean sea level

## Configure

For local Compose use:

```sh
cp config.vars.example config.vars
```

Required: `STATION_LAT`, `STATION_LON`, `STATION_ALT_MSL_M`, and `STATION_NAME` (up to 9 chars; follow [OGN naming convention](https://wiki.glidernet.org/receiver-naming-convention)).

SDR settings: `SDR_868_SERIAL`, `SDR_868_PPM` (0 for a TCXO unless measured otherwise), `SDR_868_BIAS_T_ENABLE` (1 only when Bias-T is needed), and `FREQ_PLAN` (0 automatic; 1 EU/Africa).

Do not commit contact details, secrets, or credentials. Keep populated `config.vars` untracked.

## Local build (ARM64)

```sh
docker compose build
docker compose up -d
docker compose logs -f ogn
```

USB `/dev/bus/usb` is passed through. Ports 8080, 8081, 50000 and 50001 are published. Upstream status pages, when available, are at `http://<receiver-ip>:8080` and `http://<receiver-ip>:8081`.

## Balena deployment

1. Confirm the intended Balena target. The discussed destination is `gh_diveinstructor/balena-ogn`.
2. Configure station variables as fleet/device environment variables in Balena, or via a deployment-specific environment file kept out of version control.
3. From this repository, explicitly select and push to the intended fleet with Balena CLI, e.g. `balena push gh_diveinstructor/balena-ogn`.
4. Check device logs and receiver status.

**This repository does not auto-deploy to BalenaCloud.** A Git commit does not change the running fleet. Do not push until target and station configuration are verified.

## Upstream

- [VirusPilot/docker-ogn](https://github.com/VirusPilot/docker-ogn) — container recipe/config pattern
- [VirusPilot/ogn-pi34](https://github.com/VirusPilot/ogn-pi34) — setup scripts and ARM64 bundle
- [OGN receiver documentation](https://wiki.glidernet.org/ogn-receiver-hardware-and-software)

## Status

Scaffold committed; ARM64 image build and live SDR test remain to be performed on target hardware.
