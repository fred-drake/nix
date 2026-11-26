# Home Assistant (Podman OCI container) on gnomeregan.
#
# Runs with `--network=host` (the upstream-recommended mode for Home Assistant
# Container) so local LAN mDNS/HomeKit Bridge/Matter multicast discovery works
# directly on the apartment subnet (192.168.8.0/24), while nginx fronts
# https://homeassistant.internal.freddrake.com -> http://127.0.0.1:8123.
#
# Pre-seeds /var/homeassistant/configuration.yaml (with reverse-proxy trust for
# 127.0.0.1/::1) on first boot and installs the pinned `ha-vivint` custom
# component into /var/homeassistant/custom_components/vivint before startup.
{
  config,
  lib,
  pkgs,
  ...
}: let
  containers-sha = import ../../apps/fetcher/containers-sha.nix {inherit pkgs;};
  repos-src = import ../../apps/fetcher/repos-src.nix {inherit pkgs;};
  mkNginxProxy = import ../../lib/mk-nginx-proxy.nix {inherit config;};

  host = "homeassistant";
  port = 8123;
  dataDir = "/var/homeassistant";

  initialConfigurationYaml = pkgs.writeText "homeassistant-configuration.yaml" ''
    # Loads default set of integrations. Do not remove.
    default_config:

    # Load frontend themes from the themes folder
    frontend:
      themes: !include_dir_merge_named themes

    http:
      use_x_forwarded_for: true
      trusted_proxies:
        - 127.0.0.1
        - ::1

    automation: !include automations.yaml
    script: !include scripts.yaml
    scene: !include scenes.yaml
  '';

  initialHttpStorage = pkgs.writeText "homeassistant-http.json" (builtins.toJSON {
    version = 3;
    minor_version = 1;
    key = "http";
    data = {
      stable = {
        server_port = port;
        use_x_forwarded_for = true;
        trusted_proxies = [
          "127.0.0.1/32"
          "::1/128"
        ];
        cors_allowed_origins = [
          "https://cast.home-assistant.io"
        ];
        login_attempts_threshold = -1;
        ip_ban_enabled = true;
        ssl_profile = "intermediate_v6";
        use_x_frame_options = true;
        created_at = "2026-01-01T00:00:00+00:00";
        error = null;
        error_message = null;
      };
      pending = null;
      yaml_migration_done = true;
    };
  });

  bootstrapScript = pkgs.writeShellScript "homeassistant-bootstrap" ''
    set -euo pipefail
    ${pkgs.coreutils}/bin/install -d -m 0750 ${dataDir}
    ${pkgs.coreutils}/bin/install -d -m 0755 ${dataDir}/.storage
    ${pkgs.coreutils}/bin/install -d -m 0755 ${dataDir}/custom_components

    if [ ! -f ${dataDir}/configuration.yaml ]; then
      ${pkgs.coreutils}/bin/install -m 0644 ${initialConfigurationYaml} ${dataDir}/configuration.yaml
    fi
    for f in automations.yaml scenes.yaml; do
      if [ ! -f "${dataDir}/$f" ]; then
        printf '[]\n' > "${dataDir}/$f"
      fi
    done
    if [ ! -f ${dataDir}/scripts.yaml ]; then
      printf '{}\n' > ${dataDir}/scripts.yaml
    fi

    # Home Assistant 2026.11+ stores HTTP settings in .storage/http with a
    # 5-minute "pending -> stable" confirmation rollback that reverts
    # configuration.yaml's `http:` settings if unconfirmed in the UI. Ensure the
    # reverse-proxy settings are marked stable directly in .storage/http.
    if [ ! -f ${dataDir}/.storage/http ]; then
      ${pkgs.coreutils}/bin/install -m 0600 ${initialHttpStorage} ${dataDir}/.storage/http
    else
      ${pkgs.jq}/bin/jq '
        .data.stable.use_x_forwarded_for = true
        | .data.stable.trusted_proxies = ["127.0.0.1/32", "::1/128"]
        | .data.pending = null
        | .data.yaml_migration_done = true
      ' ${dataDir}/.storage/http > ${dataDir}/.storage/http.tmp
      ${pkgs.coreutils}/bin/mv ${dataDir}/.storage/http.tmp ${dataDir}/.storage/http
      ${pkgs.coreutils}/bin/chmod 0600 ${dataDir}/.storage/http
    fi

    # Install/refresh the declarative ha-vivint custom component from repos-src.
    ${pkgs.coreutils}/bin/rm -rf ${dataDir}/custom_components/vivint
    ${pkgs.coreutils}/bin/cp -r ${repos-src.ha-vivint-src}/custom_components/vivint ${dataDir}/custom_components/vivint
    ${pkgs.coreutils}/bin/chmod -R u+w ${dataDir}/custom_components/vivint
  '';
in {
  imports = [
    ./nginx-acme-proxy.nix
    (mkNginxProxy {
      inherit host port;
    })
  ];

  # Allow Apple HomeKit Bridge (21063/tcp) and mDNS (5353/udp) on the local LAN;
  # port 8123 remains closed externally and is only served via nginx TLS (:443).
  networking.firewall = {
    allowedTCPPorts = [21063];
    allowedUDPPorts = [5353];
  };

  systemd.tmpfiles.rules = [
    "d ${dataDir} 0750 root root -"
  ];

  virtualisation.oci-containers = {
    backend = "podman";
    containers.homeassistant = {
      image = containers-sha."ghcr.io"."home-assistant/home-assistant"."stable"."linux/amd64";
      autoStart = true;
      volumes = [
        "${dataDir}:/config"
        "/etc/localtime:/etc/localtime:ro"
      ];
      environment = {
        TZ = "America/New_York";
      };
      extraOptions = [
        "--network=host"
        "--cap-add=NET_ADMIN"
        "--cap-add=NET_RAW"
      ];
    };
  };

  systemd.services.podman-homeassistant = {
    # Wait for wpa_supplicant + dhcpcd to establish a route on boot before
    # starting Home Assistant (which immediately connects to Vivint's cloud API).
    after = ["network-online.target"];
    wants = ["network-online.target"];
    serviceConfig.ExecStartPre = lib.mkAfter [
      bootstrapScript
    ];
  };
}
