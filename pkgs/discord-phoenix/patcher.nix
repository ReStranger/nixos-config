{
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
}:
stdenvNoCC.mkDerivation {
  pname = "discord-phoenix-patcher";
  version = "0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "DiscordPhoenixPatcher";
    rev = "3422a81ddeac63ddc6bef7f18d963556732fdd9e";
    hash = "sha256-Nqv2WrIR9jcQlllRlSkriD5BC88u1P8bAq5aAn8RRBI=";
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
