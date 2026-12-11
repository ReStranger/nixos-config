{
  lib,
  fetchFromGitHub,
  llama-cpp-vulkan,
}:
let
  rev = "7fa5dc7662bb179880a09f942a4c8972762a4a73";
  shortRev = builtins.substring 0 7 rev;
in
llama-cpp-vulkan.overrideAttrs (
  finalAttrs: prev: {
    pname = "llama-cpp-rx580";
    version = "1.1.0-${shortRev}";

    src = fetchFromGitHub {
      owner = "ReStranger";
      repo = "llama.cpp";
      inherit rev;
      hash = "sha256-pH4BwmGNzVkhHr1Ptf7WwmPfLfsu8UTK3a82Y5UjTtE=";
    };

    npmDepsHash = "sha256-ogXf1Ay3TnCLbkMcXVHdZhxL3PzJdlMT+RyXpcy/Qrw=";

    cmakeFlags =
      (builtins.filter (f: builtins.substring 0 22 f != "-DLLAMA_BUILD_COMMIT:") prev.cmakeFlags)
      ++ [ "-DLLAMA_BUILD_COMMIT:STRING=${shortRev}" ];

    meta = prev.meta // {
      description = "llama.cpp (ReStranger fork, rx580 branch) tuned for AMD RX 580 / Polaris Vulkan";
      homepage = "https://github.com/ReStranger/llama.cpp/tree/rx580";
      maintainers = prev.meta.maintainers ++ [ lib.maintainers.ReStranger ];
    };
  }
)
