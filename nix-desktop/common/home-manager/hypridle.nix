# Idle handling. The lock listener is only emitted when hyprlock is configured,
# so hosts without a lock screen (alr-game) just get DPMS.
{ config, lib, ... }:

let
  cfg = config.local.hypridle;
  lockEnabled = config.programs.hyprlock.enable;

  # Hyprland 0.57 parses dispatch arguments as Lua, so the old
  # `hyprctl dispatch dpms off` is a syntax error and does nothing.
  dpms = action: "hyprctl dispatch 'hl.dsp.dpms({ action = \"${action}\" })'";
in
{
  options.local.hypridle = {
    enable = lib.mkEnableOption "the shared hypridle configuration";

    lockTimeout = lib.mkOption {
      type = lib.types.int;
      default = 300;
      description = "Seconds of idle before locking. Ignored without hyprlock.";
    };

    dpmsTimeout = lib.mkOption {
      type = lib.types.int;
      default = 600;
      description = "Seconds of idle before turning the displays off.";
    };
  };

  config.services.hypridle = lib.mkIf cfg.enable {
    enable = true;

    settings = {
      listener =
        lib.optional lockEnabled {
          timeout = cfg.lockTimeout;
          on-timeout = "loginctl lock-session";
        }
        ++ [{
          timeout = cfg.dpmsTimeout;
          on-timeout = dpms "off";
          on-resume = dpms "on";
        }];
    }
    // lib.optionalAttrs lockEnabled {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = dpms "on";
      };
    };
  };
}
