<img width="1915" height="1200" alt="image" src="https://github.com/user-attachments/assets/5268b2ab-034e-4b2d-9b72-5c0cad2b2fd8" />

Cấu trúc
```
├── flake.nix
├── flake.lock
├── README.md
│
├── configuration.nix
├── hardware-configuration.nix   # regenerate sau khi cài full NixOS
│
├── boot-fs.nix
├── session.nix                  # GDM + Mango + Dux Shell (DMS) + Niri
├── hardware-media.nix
├── input-method.nix
├── kernel.nix                   # nixpkgs 7.3 + msi-ec
├── packages.nix
├── power.nix
├── sleep.nix
│
├── home.nix
├── mango.nix                    # config Mango + swayidle + DMS IPC
├── chrome-home.nix
├── konsole-home.nix             # cấu hình Alacritty + Foot
├── shell.nix
└── theme-home.nix

dms/                             # baseline fragment do DMS sinh ra
├── colors.conf
├── cursor.conf
├── input.conf
├── layout.conf
└── windowrules.conf
```

CPU: 13th Gen Intel(R) Core(TM) i7-13700H (12+8) @ 5.00 GHz
DE/WM: GNOME (GDM) + Niri/Waybar + Mango/DMS
Kernel: nixpkgs `linuxPackages_latest` (bản lock = 7.3.4) + `msi-ec`

Config cho cá nhân, cảm ơn

## Lưu ý khi cài full

- `hardware-configuration.nix` và `boot.resumeDevice` trong `sleep.nix` đang dính
  UUID/PARTUUID của máy hiện tại. Sau khi cài full phải chạy lại
  `nixos-generate-config` và cập nhật 2 chỗ đó.
- `mango/config.conf` vẫn do home-manager quản lý (chỉ đọc). Các file `dms/`
  được copy một lần vào `$HOME/.config/mango/dms/` rồi để DMS tự ghi, nên có thể
  chỉnh qua Settings GUI mà không bị lỗi read-only sau mỗi rebuild.
- Không còn dual-boot: block NTFS/udisks2 đã bị xoá. `systemd-boot` vẫn giữ làm
  bootloader của NixOS.
