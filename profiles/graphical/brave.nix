{ config, ... }:

{
  home-manager.users."${config.vars.username}".programs.brave.enable = true;
}
