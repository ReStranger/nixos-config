_: final: prev: {
  cmake-format = prev.cmake-format.overrideAttrs {
    pname = "cmakelang";
  };
}
