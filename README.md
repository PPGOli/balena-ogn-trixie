# balena-ogn-trixie

Debian 13 (Trixie) port of ketilmo/balena-ogn, restoring the original two-service design: OGN receiver and WiFi Connect captive portal. This repository is build-only: Actions builds images but never publishes or deploys.

## Port details
- OGN RF and decoder are run separately under procServ, with consoles on 50000/50001.
- Flat environment settings are converted to nested libconfig by env2conf.py, with required station/callsign validation.
- RTL-SDR Blog driver built from pinned commit 67d4a4ed54e964be128a69c05bf95625a16c52d2 (V3/V4-oriented fork).
- OGN bundle 0.3.3 and geoid grid fetched from pinned VirusPilot/ogn-pi34 revision 5759a4c906cc640fca04607bf855113c5a115e6f.
- WiFi Connect release 4.4.0 runs as host-network captive portal on balenaOS.
- Debian Trixie is used in both images. Upstream downloads are pinned by revision/version, but not independently signature/checksum verified.

## Configure
Copy config.vars.example to config.vars and fill coordinates, altitude and callsign. Local Compose:
    docker compose --env-file config.vars up -d --build

Required values can use APRS_Call, Position_Latitude, Position_Longitude, Position_Altitude or the legacy STATION_NAME, STATION_LAT, STATION_LON, STATION_ALT_MSL_M aliases. Callsign must be 3–8 alphanumeric characters and begin with a letter. Coordinates are decimal degrees; altitude is metres MSL.

Optional original OGN variables include RF_FreqPlan, RF_DeviceSerial, RF_FreqCorr, RF_BiasTee, RF_GSM_CenterFreq, RF_OGN_Gain, Demodulator_MergeServer, APRS_ToAserver, Beacon_Comment and HTTP_Port. Legacy aliases include FREQ_PLAN, SDR_868_SERIAL, SDR_868_PPM, SDR_868_BIAS_T_ENABLE, GSM_CENTER_FREQ, MERGE_SERVER and TOA_SERVER. Bias-T should only be enabled when appropriate for the dongle/antenna chain.

## Ports
8082/8083 status interfaces (verify assignment for the selected binary bundle); 50000/50001 procServ consoles. WiFi portal uses host networking and defaults to SSID balenaWiFi/password balenaWiFi; change these before use. WiFi Connect requires balenaOS DBus integration and NET_ADMIN.

## Validation
Actions builds both ARM64 images on pushes and pull requests. A `v*` release tag publishes `linux/arm64` images to GHCR: `ghcr.io/ppgoli/balena-ogn-trixie-ogn` and `ghcr.io/ppgoli/balena-ogn-trixie-wifi-connect`, each tagged with the release version and `latest`. Main-branch pushes also run the existing Balena deployment step; release-tag publishing does not deploy. Local builds: docker build --platform linux/arm64 -t ogn-trixie ./ogn and docker build --platform linux/arm64 -t wifi-connect-trixie ./wifi-connect. Hardware acceptance remains required: USB enumeration, receiver logs, status endpoints, procServ ports, portal and actual packet forwarding. No local Docker/hardware build was run in this editing session.

## Deployment
Pushes to `main` trigger deployment to the configured Balena fleet through the existing workflow; the separate manual workflow also supports an explicitly confirmed deployment. Review image builds and runtime behavior before deployment.

## Upstream attribution
Original project: https://github.com/ketilmo/balena-ogn
Receiver binary lineage: https://github.com/VirusPilot/ogn-pi34
RTL-SDR Blog fork: https://github.com/rtlsdrblog/rtl-sdr-blog
Captive portal: https://github.com/balena-io/wifi-connect
OGN docs: https://wiki.glidernet.org/
