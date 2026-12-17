{
  stdenv,
  buildFHSEnv,
  callPackage,
}:
let
  patcher = callPackage ./patcher.nix { };
  unwrapped = callPackage ./unwrapped.nix { inherit patcher; };
in
if !stdenv.hostPlatform.isLinux then
  unwrapped
else
  buildFHSEnv (finalAttrs: {
    pname = "discord-phoenix";
    inherit (unwrapped) version;

    executableName = finalAttrs.pname;

    targetPkgs =
      p: with p; [
        stdenv.cc.cc.lib

        alsa-lib
        libpulseaudio
        libxkbcommon
        wayland
        vulkan-loader
        libGL
        pipewire
        libva

        nspr
        nss
        atk
        at-spi2-atk
        at-spi2-core
        cairo
        cups
        expat
        libgbm
        libx11
        libxext
        libxcomposite
        libxdamage
        libxfixes
        libxrandr
        pango

        libdrm
        libxcb
        libxshmfence
        libxtst
        libxscrnsaver
        libxcursor
        libxrender
        libxi

        gtk3
        glib
        dbus
        systemdLibs
        libnotify
        pciutils
        fontconfig
        freetype
      ];

    runScript = "${unwrapped}/bin/discord-phoenix";

    extraBwrapArgs = [
      "--bind-try /run /run"
      "--ro-bind-try /sys /sys"
    ];

    extraInstallCommands = ''
      mkdir -p $out/share
      ln -s ${unwrapped}/share/applications $out/share/applications
      ln -s ${unwrapped}/share/icons $out/share/icons
    '';

    passthru = {
      inherit unwrapped;
      inherit (unwrapped) distro patcher updateScript;
    };

    meta = unwrapped.meta // {
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
      ];
    };
  })
