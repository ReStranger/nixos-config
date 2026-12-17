{
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
}:
stdenvNoCC.mkDerivation {
  pname = "discord-phoenix-patcher";
  version = "0-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "DiscordPhoenixPatcher";
    rev = "3f3e5e4f73781f2b603329fd8400b7642d146d67";
    hash = "sha256-hFUa4Rx7weBwkB9EEvjMMbCZ70NGwOqJwAvcE9GWHn4=";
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
