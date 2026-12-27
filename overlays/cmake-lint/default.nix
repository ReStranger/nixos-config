_: final: prev: {
  cmake-lint = prev.cmake-lint.overrideAttrs {
    pname = "cmakelint";
  };
}
