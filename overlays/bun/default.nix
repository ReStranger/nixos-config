_: final: prev:
let
  version = "1.5.0";

  sources = {
    "aarch64-darwin" = {
      file = "bun-darwin-aarch64.zip";
      hash = "sha256-8ZTCyXwYzzseVbW+hrzG8x2PthThltomaYbfRAJ+bmc=";
    };
    "aarch64-linux" = {
      file = "bun-linux-aarch64.zip";
      hash = "sha256-JPAjC8twdHz0iSAZeiK6TgV9Z2NjgaOnZLanf3Bi8Vk=";
    };
    "x86_64-linux" = {
      file = "bun-linux-x64-baseline.zip";
      hash = "sha256-leV+7L4V1FcLA1O60Onu4zZWyKTlM67oZ3ga2+LacB0=";
    };
  };

  fetchSource =
    source:
    final.fetchurl {
      url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/${source.file}";
      inherit (source) hash;
    };
in
{
  bun = prev.bun.overrideAttrs (old: {
    inherit version;

    src = fetchSource (
      sources.${final.stdenv.hostPlatform.system}
        or (throw "bun: unsupported system ${final.stdenv.hostPlatform.system}")
    );

    passthru = (old.passthru or { }) // {
      sources = builtins.mapAttrs (_: fetchSource) sources;
    };
  });
}
