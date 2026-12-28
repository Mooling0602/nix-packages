{
  src,
  version,
  cargoHash,
  lib,
  rustPlatform,
  pkg-config,
  aws-lc,
}:
rustPlatform.buildRustPackage {
  pname = "nyanpasu-service-nightly";
  inherit src version;

  sourceRoot = "source/backend/nyanpasu-runtime";
  __structuredAttrs = true;

  inherit cargoHash;
  cargoBuildFlags = [
    "--package"
    "nyanpasu-service"
  ];
  env.RUSTC_BOOTSTRAP = 1;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ aws-lc ];

  postPatch = ''
    # The build script otherwise invokes Git, which is unavailable in the sandbox.
    sed -i '/let output = Command::new("git")/,/.collect();/c\   let command_args = ["unknown", "unknown", "1970-01-01T00:00:00Z"];' crates/nyanpasu-service-runtime/build.rs
    substituteInPlace crates/nyanpasu-service-runtime/build.rs \
      --replace-fail 'use std::{env, process::Command};' 'use std::env;' \
      --replace-fail 'Timestamp::now()' 'commit_date'
  '';

  doCheck = false;

  meta = {
    description = "Privileged core service for Clash Nyanpasu";
    homepage = "https://nyanpasu.org/";
    license = lib.licenses.gpl3Plus;
    mainProgram = "nyanpasu-service";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    maintainers = [ ];
  };
}
