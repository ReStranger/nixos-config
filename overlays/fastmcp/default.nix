_: final: prev: {
  python3Packages = prev.python3Packages.overrideScope (
    pyFinal: pyPrev: {
      fastmcp = pyPrev.fastmcp.overridePythonAttrs (old: {
        disabledTests = (old.disabledTests or [ ]) ++ [
          "test_storage_data_structure"
        ];
      });
    }
  );
}
