{ ... }:

{
  # KDE PowerDevil vẫn chạy trong phiên Hyprland (plasma6 enable + D-Bus
  # activation) và giữ inhibitor handle-lid-switch/handle-power-key, nên nó
  # CHẶN logind xử lý nắp/máy. Vì vậy phải cấu hình cho PowerDevil luôn.
  #
  # LidAction/PowerButtonAction dùng enum PowerButtonAction:
  #   NoAction=0, Sleep=1, Hibernate=2, Shutdown=8, PromptLogoutDialog=16,
  #   LockScreen=32, TurnOffScreen=64, ToggleScreenOnOff=128
  # SleepMode: SuspendToRam=1, HybridSuspend=2, SuspendThenHibernate=3
  #
  # -> nắp: Sleep + SuspendThenHibernate (suspend 30' rồi hibernate),
  #    nút nguồn: Shutdown,
  #    tắt auto-suspend của PowerDevil để chỉ hypridle điều khiển idle.
  xdg.configFile."powerdevilrc".text = ''
    [AC][SuspendAndShutdown]
    AutoSuspendAction=0
    LidAction=1
    SleepMode=3
    PowerButtonAction=8

    [Battery][SuspendAndShutdown]
    AutoSuspendAction=0
    LidAction=1
    SleepMode=3
    PowerButtonAction=8
  '';
}
