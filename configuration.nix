# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./kernel.nix
    ./input-method.nix
    ./desktop.nix
    ./boot-fs.nix
    ./hardware-media.nix
    ./packages.nix
    ./power.nix
    ./sleep.nix
  ];
  zramSwap = {
	enable = true;
	priority = 100;
	algorithm = "lz4";
	memoryPercent = 50;
     };
  nix = {
    settings = {
      max-jobs = 1;
      cores = 12;
      sandbox = false;
      auto-optimise-store = true;
      experimental-features = [ "nix-command" "flakes" ];

      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
    };
  };

  nixpkgs.config.allowUnfree = true;


  system.stateVersion = "26.05";

  networking.hostName = "nixos-btw";
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Ho_Chi_Minh";

  security.polkit.enable = true;
  services.libinput.enable = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/etc/nixos";
  };
    
  programs.zalo = {
    enable = true;

    # Zalo là Electron 22 / Chromium 108 (2023) chạy trên Mesa 26.3 + i915
    # (Iris Xe Raptor Lake-P). Khi app khởi tạo GL context, GPU bị treo:
    #   i915 0000:00:02.0: [drm] GPU HANG: ecode 12:1:85dffffb, in QSGRenderThread
    #   plasmashell: QRhiGles2: Context is lost.
    #   plasmashell: Graphics device lost, cleaning up scenegraph and releasing RHI
    # -> cả phiên Plasma mất GPU, màn hình đứng, phải hard reset.
    # Tắt tăng tốc GPU riêng cho Zalo (app chat 2D nên software rendering là đủ).
    commandLineArgs = [
      "--disable-gpu"
      "--disable-gpu-compositing"
      "--disable-accelerated-video-decode"
    ];

    # Flake zalo tự build package bằng một bản nixpkgs riêng, nên overlay
    # dwarfs của hệ thống không áp dụng cho nó. Build lại package bằng pkgs
    # của hệ thống để dùng đúng dwarfs đã override ở trên.
    package = pkgs.callPackage "${inputs.zalo-for-linux}/nix/package.nix" {
      inherit (config.programs.zalo) variant commandLineArgs;
    };
  };
  services.flatpak.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;

    extraConfig.pipewire."99-disable-x11-bell" = {
      "context.properties"."module.x11.bell" = false;
    };
  };

  users.users.nixos-user = {
    isNormalUser = true;
    description = "NixOS User";
    extraGroups = [ "wheel" "networkmanager" "video" "audio" ];
  };

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    extraSpecialArgs = { inherit inputs; };
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;   
                       
  };

  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";   
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
    configPackages = [ pkgs.hyprland ];
  };

  security.pam.services.hyprlock = { };

  # Workaround cho hyprpolkitagent 0.2.0 build hỏng (nixpkgs 2026-11-10):
  # hyprgraphics-0.6.0.pc có "Requires: ... glesv2" nhưng không propagate
  # libglvnd, nên CMake báo:
  #   Package 'glesv2', required by 'hyprgraphics', not found
  #   The following required packages were not found: hyprtoolkit, hyprgraphics
  # Chỉ cần thêm libglvnd vào buildInputs là build được.
  # Xoá khối này khi nixpkgs sửa xong (kiểm tra: nix build nixpkgs#hyprpolkitagent).
  nixpkgs.overlays = [
    (final: prev: {
      hyprpolkitagent = prev.hyprpolkitagent.overrideAttrs (old: {
        buildInputs = (old.buildInputs or [ ]) ++ [ prev.libglvnd ];
      });

      # Workaround cho dwarfs-0.15.8 test hỏng (nixpkgs 2026-11-10):
      # 6 test dwarfsextract_format_test (pwb/raw/xar) abort với
      # "terminate called without an active exception".
      # Hydra cũng reproduce: https://github.com/NixOS/nixpkgs/issues/585413
      # Chỉ loại đúng suite test này; các test còn lại vẫn chạy.
      # Xoá khối này khi nixpkgs sửa xong (kiểm tra: nix build nixpkgs#dwarfs).
      dwarfs = prev.dwarfs.overrideAttrs (old: {
        env = (old.env or { }) // {
          GTEST_FILTER = "${old.env.GTEST_FILTER}:dwarfs/dwarfsextract_format_test*";
        };
      });
    })
  ];

  # ── NTFS: dùng ntfs-3g (FUSE) thay vì driver kernel ntfs3 ────────────────
  # ntfs3 từ chối mount volume đang bật dirty flag:
  #   ntfs3(nvme0n1p3): volume is dirty and "force" flag is not set!
  # ntfs-3g thì tự replay $LogFile rồi mount bình thường, không phụ thuộc
  # vào việc Windows có clear cờ dirty hay không.
  boot.supportedFilesystems = [ "ntfs-3g" ];

  services.udisks2.settings."mount_options.conf" = {
    defaults = {
      # Thứ tự driver cho chữ ký "ntfs": "ntfs" = helper mount.ntfs -> ntfs-3g
      # (FUSE, tự replay journal), "ntfs3" chỉ là fallback.
      ntfs_drivers = [
        "ntfs"
        "ntfs3"
      ];
    };
  };
}
