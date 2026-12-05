{ lib
, stdenv
, fetchurl
, fetchFromGitHub
, nodejs_24
, python3
, makeWrapper
, copyDesktopItems
, makeDesktopItem
, platform ? (if stdenv.hostPlatform.isDarwin then "osx" else "linux")
, arch ? (if stdenv.hostPlatform.isAarch64 then "arm64" else "x64")
, release ? (builtins.fromJSON (builtins.readFile ./releases.json))."${platform}-${arch}"
    or (throw "discord-phoenix: unsupported platform/arch pair ${platform}/${arch}")
,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "discord-phoenix-unwrapped";
  inherit (release) version;

  # The patcher is a dependency-free TypeScript tree; Node runs it directly
  # through type stripping, so no node_modules or build step are needed.
  src = fetchFromGitHub {
    owner = "ReStranger";
    repo = "DiscordPhoenixPatcher";
    rev = "2440dca0d37a6d7ae2784d30a3a49d703766d038";
    hash = "sha256-DiYa6G4qtkGfSXVCt1VhsO8jAspgfg4NyWxMKVhhBA4=";
  };

  nativeBuildInputs = [
    nodejs_24
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ copyDesktopItems ];

  dontUnpack = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      install -dm 0755 $out/bin $out/opt
      patchOutput=$out/opt/discord-phoenix
    ''}
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      install -dm 0755 $out/bin
      patchOutput=$out/Applications
    ''}

    node ${lib.escapeShellArg "${finalAttrs.src}/scripts/patchDesktop.ts"} \
      --input ${lib.escapeShellArg (toString finalAttrs.passthru.distro)} \
      --sha256 ${lib.escapeShellArg finalAttrs.passthru.hash} \
      --platform ${lib.escapeShellArg platform} \
      --architecture ${lib.escapeShellArg arch} \
      --output "$patchOutput"

    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      makeWrapper $out/opt/discord-phoenix/bin/DiscordDevelopment $out/bin/discord-phoenix \
        --prefix LD_LIBRARY_PATH : $out/opt/discord-phoenix

      install -Dm644 \
        $out/opt/discord-phoenix/share/icons/hicolor/256x256/apps/com.discord.libdiscord.png \
        $out/share/icons/hicolor/256x256/apps/discord-phoenix.png
      cp -a $out/opt/discord-phoenix/share/icons/hicolor/. $out/share/icons/hicolor/
    ''}
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      app=$(echo $out/Applications/*.app)
      [ -d "$app" ] || (echo "discord-phoenix: no .app bundle in the macOS build" >&2; exit 1)

      exe=""
      for candidate in "Discord Development" "Discord"; do
        if [ -x "$app/Contents/MacOS/$candidate" ]; then
          exe="$app/Contents/MacOS/$candidate"
          break
        fi
      done
      [ -n "$exe" ] || (echo "discord-phoenix: no executable in $app/Contents/MacOS" >&2; exit 1)
      makeWrapper "$exe" $out/bin/discord-phoenix
    ''}

    runHook postInstall
  '';

  desktopItems = lib.optional stdenv.hostPlatform.isLinux (makeDesktopItem {
    name = "discord-phoenix";
    desktopName = "Discord Phoenix";
    genericName = "Instant Messenger";
    comment = "Discord client built on Rust + GPUI";
    exec = "discord-phoenix %U";
    icon = "discord-phoenix";
    categories = [
      "Network"
      "InstantMessaging"
    ];
    startupWMClass = "discord";
  });

  # `nix-update -u --flake discord-phoenix` refreshes ./releases.json from
  # Discord's manifest; the same data can be inspected by hand with
  #   curl 'https://updates.discord.com/distributions/phoenix/manifests/latest?platform=linux&arch=x64&channel=development'
  passthru = {
    distro = fetchurl {
      url = "https://development.dl2.discordapp.net/distro/phoenix/development/${platform}/${arch}/${finalAttrs.version}/full.distro";
      inherit (release) hash;
    };
    inherit (release) hash;
    inherit platform arch;
    patcher = finalAttrs.src;
    updateScript = [
      "${lib.getExe python3}"
      "${./update.py}"
    ];
  };

  meta = {
    description = "Discord client built on Rust + GPUI, with the account access gate patched out";
    homepage = "https://github.com/Vendicated/DiscordPhoenixPatcher";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
    mainProgram = "discord-phoenix";
  };
})
