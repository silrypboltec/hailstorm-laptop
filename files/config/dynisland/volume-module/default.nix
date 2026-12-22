# Builds libexample_module.so (VolumeModule) by swapping the example-module sources of the dynisland workspace.
# Cargo.toml/Cargo.lock stay untouched, so the vendored deps (cargoDeps) of pkgs.dynisland are reused.
{ dynisland }:
dynisland.overrideAttrs (o: {
  pname = "dynisland-volume-module";
  cargoBuildFeatures = [ ];
  cargoBuildFlags = [ "-p" "dynisland_example_module" ];
  doCheck = false;
  postPatch = (o.postPatch or "") + ''
    rm -rf dynisland-modules/example-module/src
    cp -r ${./src} dynisland-modules/example-module/src
    cp ${./default.css} dynisland-modules/example-module/default.css
    chmod -R u+w dynisland-modules/example-module
  '';
  postInstall = "";
  installPhase = ''
    runHook preInstall
    install -Dm755 "$(find target -name libexample_module.so -path '*release*' | head -1)" $out/lib/libexample_module.so
    runHook postInstall
  '';
})
