{
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
}:
stdenvNoCC.mkDerivation {
  pname = "discord-phoenix-patcher";
  version = "0-unstable-2026-12-22";

  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "DiscordPhoenixPatcher";
    rev = "3dd5e3de52927803ab9c45e96e53b2ee399b73a5";
    hash = "sha256-3Yz/w1DAhVlAITP2mvEMnNIlYtFn1HBqv4801y+bpsE=";
  };

  dontUnpack = true;
  installPhase = ''
    cp -r $src $out
  '';

  # nix-update tracks the default branch as an unstable snapshot.
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Patcher for Discord Phoenix desktop builds";
    homepage = "https://github.com/Vendicated/DiscordPhoenixPatcher";
  };
}
