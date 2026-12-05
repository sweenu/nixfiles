{ config, pkgs, ... }:

let
  limitedRangeIcc = pkgs.runCommand "limited-range.icc" { } ''
    ${pkgs.python3}/bin/python3 -I ${../../pkgs/limited-range-icc.py} > $out
  '';
in
{
  # Lifting black to 16 keeps the projector's dark-scene boost from kicking in
  # on near-black Netflix scenes. Layout comes from shikane; this only adds the
  # ICC.
  home-manager.users."${config.vars.username}".wayland.windowManager.hyprland.settings.monitor = [
    {
      output = "desc:FMX Laser Proj 0x00000001";
      icc = "${limitedRangeIcc}";
    }
  ];
}
