{
  config,
  pkgs,
  utils,
  inputs,
  ...
}:

let
  rootDevice = "/dev/disk/by-label/NixOS";
  rootDeviceUnit = "${utils.escapeSystemdPath rootDevice}.device";
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      #max-jobs = 8;
      #cores = 4;
    };
    optimise.automatic = true;
  };

  services = {
    immich = {
      enable = true;
      package = inputs.nixpkgs-unstable.legacyPackages.x86_64-linux.immich;
      port = 2283;
      host = "0.0.0.0";
      mediaLocation = "/data/media/immich";
      openFirewall = true;
    };

    navidrome = {
      enable = true;
      openFirewall = true;
      settings = {
        MusicFolder = "/mnt/data/media/music";
        Address = "0.0.0.0";
        Port = 4533;
      };
      # plugins = with pkgs.navidromePlugins; [
      # listenbrainz-daily-playlist
      #lyrics-plugin
      # ];
    };
    mbpfan = {
      enable = true;
      package = pkgs.mbpfan;
      verbose = true;
      settings = { };
    };
    #  };
    #  postgresqlBackup = {
    #   enable = true;
    #  backupAll = true;
    #  location = "/persist/backups/postgresql";
    # startAt = "03:00";
    #};

    # restic = {
    #	backups = {
    #   initialize = true;
    #	   repository = "/backup/restic/genma";
    #	   passwordFile = "/persist/secrets/restic-password";
    #	};
    # };

    adguardhome = {
      enable = true;
      host = "0.0.0.0";
      port = 3000;
      #	settings.dns.bind_hosts = [ "192.168.31.255" ];
    };
    openssh = {
      enable = true;
      settings = {
        # PasswordAuthentication = false;
        PermitRootLogin = "prohibit-password";

      };
    };

    tailscale = {
      enable = true;
    };
  };
  boot = {
    loader = {
      grub = {
        enable = true;
        devices = [ "nodev" ];
        efiSupport = true;
        gfxmodeEfi = "3840x2160";
        gfxpayloadEfi = "keep";
        efiInstallAsRemovable = true; # installs GRUB at the standard EFI fallback path, which firmware can use even after its NVRAM boot entries have been reset
      };
      efi.efiSysMountPoint = "/boot";
    };

    # kernelParams = [
    # "brcmfmac.feature_disable=0x82000"
    # ];
    initrd = {
      supportedFilesystems = [ "btrfs" ];
      kernelModules = [
        "applespi"
        "applesmc"
        "coretemp"
        "amdgpu"
      ];

      systemd.services.wipe-root = {
        wantedBy = [ "initrd.target" ];
        requires = [ rootDeviceUnit ];
        after = [
          rootDeviceUnit
          "local-fs-pre.target"
        ];
        before = [ "sysroot.mount" ];

        unitConfig.DefaultDependencies = false;
        serviceConfig.Type = "oneshot";

        script = ''
          		   set -eu
          		   mkdir -p /btrfs_tmp
          		   mount -t btrfs -o subvolid=5 "${rootDevice}" /btrfs_tmp
          		   trap 'umount /btrfs_tmp' EXIT

          	  	   mkdir -p /btrfs_tmp/@old_roots
          		   if [ -e /btrfs_tmp/@root ]; then
          		      timestamp=$(date +%Y%m%d-%H%M%S)
          		      mv /btrfs_tmp/@root "/btrfs_tmp/@old_roots/$timestamp"
          		   fi

          	       btrfs su cr /btrfs_tmp/@root
          	       '';
      };
    };
  };

  fileSystems."/persist".neededForBoot = true;
  boot.loader.systemd-boot.enable = false;

  hardware = {
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-vaapi-driver
      ];
    };
  };
  networking = {
    hostName = "genma";
    wireless = {
      enable = true;
    };
    networkmanager = {
      enable = true;
      wifi.powersave = false;
    };

    firewall = {
      enable = true;

      interfaces."wlp3s0".allowedTCPPorts = [
        22
        2283
        4553
      ];
      # Allows Tailscale's WireGuard traffic, which can help with direct
      # peer-to-peer connections. This is not an app-port forward.
      allowedUDPPorts = [ config.services.tailscale.port ];
      interfaces."tailscale0" = {
        allowedTCPPorts = [
          22 # SSH
          2283 # Immich
          4533 # Navidrome
          3000 # Adguard web UI
          53 # Adguard DNS over UDP
        ];

        allowedUDPPorts = [
          53
        ];
      };
    };

  };

  time.timeZone = "Asia/Qatar";
  i18n.defaultLocale = "en_US.UTF-8";

  #console = {
  # font = "Lat2-Terminus16";
  # keyMap = "us";
  # useXkbConfig = true; # use xkb.options in tty.
  #};

  environment = {
    persistence."/persist" = {
      hideMounts = true;

      # Keep these directories on every reboot
      directories = [
        "/etc/nixos"
        "/etc/ssh"
        "/var/lib/nixos"
        "/var/lib/systemd"
        "/var/log"
        "/etc/NetworkManager/system-connections" # This is important for wireless connections!!
        "/var/lib/postgresql"
        "/var/lib/navidrome"
        "/var/lib/immich"
        "/var/lib/tailscale"
        "/var/lib/AdGuardHome"
        "/var/db/sudo/lectured"
      ];

      files = [
        "/etc/machine-id"
      ];
      users.imac = {
        directories = [
          ".ssh"
          ".config"
          "nixos-server-config"
          ".local"
          ".vscodium-server"
        ];
        files = [
          ".git-credentials"
        ];
      };
    };

    systemPackages = with pkgs; [
      vim
      wget
      tmux
      git
      git-lfs
      micro
      btop
      htop
      fastfetch
      hyfetch
      zsh
      jq
      ncdu
      gh

      nix-ld
      nix-du
      nix-top
      nix-tree
      nixd
      nixfmt

      nvme-cli
      lm_sensors
      smartmontools
      tailscale
      restic
      pciutils
      usbutils
      nethogs
      ethtool
      dmidecode
      tree

    ];
  };

  programs = {
    nix-ld = {
      enable = true;
    };

    git = {
      enable = true;
      lfs.enable = true;
      config = {
        user.name = "Jojo";
        user.email = "imjustjxjo@gmail.com";
        credential.helper = "store";
      };

    };

    bash = {
      enable = true;
      shellAliases = {
        rebuild = "sudo nixos-rebuild switch";
        update-flake = "nix flake update";
        upgrade-flake = "nix flake update && sudo nixos-rebuild switch";
        fetch = "hyfetch";
        lla = "ls -la";
      };
      enableLsColors = true;
      completion.enable = true;
    };
  };
  users.mutableUsers = false;
  users.users."imac" = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    hashedPasswordFile = "/persist/passwords/imac";

  };

  zramSwap = {
    enable = true;
    memoryPercent = 25;
    algorithm = "zstd";
    priority = 100;
  };

  nixpkgs.config = {
    allowUnfree = true;
  };

  system.stateVersion = "26.05"; # Never change this

}
