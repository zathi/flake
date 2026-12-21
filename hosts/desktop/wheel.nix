# Volante Logitech G29 (046d:c24f, chave do volante em "PS3"): basta plugar
{ pkgs, lib, ... }:
let
  enable = true; # false para desligar tudo deste arquivo
in
lib.mkIf enable {
  hardware.new-lg4ff.enable = true; # driver novo do kernel: force feedback completo (atrito, amortecimento, molas) nos jogos via Proton

  environment.systemPackages = [ pkgs.oversteer ]; # app para ajustar rotação, força e centralização, e testar pedais
  services.udev.packages = [ pkgs.oversteer ]; # deixa o usuário mudar esses ajustes sem sudo

  # o roblox só entende controle: o sdl do sober passa a ver o volante como um (direção = analógico esquerdo, acelerador/freio = gatilhos, pás = LB/RB)
  services.flatpak.overrides.settings."org.vinegarhq.Sober".Environment.SDL_GAMECONTROLLERCONFIG =
    lib.concatStringsSep ","
      [
        "0300f04c6d0400004fc2000011010000" # guid do sdl para o g29 em modo PS3
        "Logitech G29"
        "platform:Linux"
        "leftx:a0"
        "righttrigger:a2~" # pedais vão de 255 (solto) a 0 (no fundo)
        "lefttrigger:a3~"
        "a:b0"
        "x:b1"
        "b:b2"
        "y:b3"
        "rightshoulder:b4"
        "leftshoulder:b5"
        "back:b8"
        "start:b9"
        "rightstick:b10"
        "leftstick:b11"
        "guide:b24"
        "dpup:h0.1"
        "dpright:h0.2"
        "dpdown:h0.4"
        "dpleft:h0.8"
        ""
      ];
}
