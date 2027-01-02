{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  callPackage,
  rust,
  rustPlatform,
  cargo,
  cargo-tauri,
  rustc,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_12,
  nodejs,
  jq,
  brotli,
  pkg-config,
  installShellFiles,
  wrapGAppsHook3,

  glib,
  glib-networking,
  gtk3,
  libayatana-appindicator,
  librsvg,
  openssl,
  vulkan-loader,
  webkitgtk_4_1,
  aws-lc,

  mihomo,
  clash-rs,
  dbip-country-lite,
  v2ray-geoip,
  v2ray-domain-list-community,

  withMihomo ? true,
  withClashRs ? true,
}:
let
  # Updated together by update.sh from the commit tagged pre-release.
  version = "2.1.1-alpha.20270101153341.gd25cb3d";
  rev = "d25cb3d1d175805de8436695c125eae23fbaec97";
  commitDate = "2027-01-01T15:33:41Z";
  srcHash = "sha256-X5Ib6mGI/TQZ0Sj6nuDOM4p1czgA5QZ5Oggz/V+zYU4=";
  pnpmHash = "sha256-f/QRhUp94mKsnSTPeqalVJAMq3FM17m91vMFOGhwYkA=";
  cargoHash = "sha256-XSOT50X9IEQgbQO+a25UBCY5pu8heMMveXhU1trgnuI=";
  serviceCargoHash = "sha256-s4mdLfL9LKYZE1FqEMEsucj/Ccaz5TwqC+735lg+8eQ=";

  offlineJs = {
    "es-toolkit" = fetchurl {
      url = "https://fastly.jsdelivr.net/npm/es-toolkit@1.39.10/+esm";
      hash = "sha256:1nwnwb2lyy9pschdv7j4a7ncqbmzcyaw8nws8fwxyv22m9h5g9ik";
    };
    yaml = fetchurl {
      url = "https://fastly.jsdelivr.net/npm/yaml@2.8.1/+esm";
      hash = "sha256:12vs7plkv84h850s31ywr60vsl9rgdm12fznky9wqwj46xbxq3y1";
    };
    dedent = fetchurl {
      url = "https://fastly.jsdelivr.net/npm/dedent@1.7.0/+esm";
      hash = "sha256:00k6fa73zg1kdhalzz8mpff5ry0c5lwf5bmrn3k6mlbi6jgyhgj5";
    };
    "js-base64" = fetchurl {
      url = "https://fastly.jsdelivr.net/npm/js-base64@3.7.8/+esm";
      hash = "sha256:0jqcxqcina2x2agzc6mz0yw31baz2zh14ypqnwh56axgijzd2cny";
    };
  };

  inlangPlugins = {
    messageFormat = fetchurl {
      url = "https://cdn.jsdelivr.net/npm/@inlang/plugin-message-format@4.6.2/dist/index.js";
      hash = "sha256-4HWYlGjFzgggrAAwBEpkWjyXmYc0ixZXuK9tcWtq1wQ=";
    };
    functionMatcher = fetchurl {
      url = "https://cdn.jsdelivr.net/npm/@inlang/plugin-m-function-matcher@2.4.4/dist/index.js";
      hash = "sha256-RnXf/UKOuYlPO/n/SrCBcI4K5hrUzRNfGm/1AIoaqbU=";
    };
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clash-nyanpasu-nightly";
  inherit version;

  src = fetchFromGitHub {
    owner = "libnyanpasu";
    repo = "clash-nyanpasu";
    inherit rev;
    hash = srcHash;
    fetchSubmodules = true;
  };

  __structuredAttrs = true;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname src;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    hash = pnpmHash;
  };

  cargoRoot = "backend";
  inherit cargoHash;
  tauriBuildFlags = [
    "--features"
    "nightly"
  ];
  env = {
    RUSTC_BOOTSTRAP = 1;
    NIGHTLY = "true";
    # Tauri otherwise finds backend/mobile first and skips the desktop web build.
    TAURI_APP_PATH = "backend/tauri";
  };

  nativeBuildInputs = [
    cargo
    cargo-tauri.hook
    rustc
    pnpmConfigHook
    pnpm_12
    nodejs
    jq
    brotli
    pkg-config
    installShellFiles
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    glib-networking
    gtk3
    libayatana-appindicator
    librsvg
    openssl
    webkitgtk_4_1
    aws-lc
  ];

  postPatch = ''
    # These modules are normally fetched by proc macros during compilation.
    cp ${offlineJs."es-toolkit"} backend/boa_utils/src/module/builtin/es-toolkit.js
    cp ${offlineJs.yaml} backend/boa_utils/src/module/builtin/yaml.js
    cp ${offlineJs.dedent} backend/boa_utils/src/module/builtin/dedent.js
    cp ${offlineJs."js-base64"} backend/boa_utils/src/module/builtin/js-base64.js
    brotli backend/boa_utils/src/module/builtin/*.js
    substituteInPlace backend/boa_utils/src/module/builtin.rs \
      --replace-fail 'include_url_bytes_with_brotli!("' 'include_bytes!("' \
      --replace-fail 'https://fastly.jsdelivr.net/npm/es-toolkit@1.39.10/+esm' 'builtin/es-toolkit.js.br' \
      --replace-fail 'https://fastly.jsdelivr.net/npm/yaml@2.8.1/+esm' 'builtin/yaml.js.br' \
      --replace-fail 'https://fastly.jsdelivr.net/npm/dedent@1.7.0/+esm' 'builtin/dedent.js.br' \
      --replace-fail 'https://fastly.jsdelivr.net/npm/js-base64@3.7.8/+esm' 'builtin/js-base64.js.br'
  '';

  preBuild = ''
    # Reproduce prepare-nightly --linux without Git. The app reads its
    # prerelease marker from package.json, not the Linux bundle version.
    jq -s '.[0] * .[1] | .build.beforeBuildCommand = "pnpm run web:build"' \
      backend/tauri/tauri.conf.json backend/tauri/overrides/nightly.conf.json > nightly.json
    mv nightly.json backend/tauri/tauri.conf.json
    for manifest in package.json frontend/nyanpasu/package.json; do
      jq --arg version "$(jq -r .version backend/tauri/tauri.conf.json)-alpha+${builtins.substring 0 7 rev}" \
        '.version = $version' "$manifest" > manifest.tmp
      mv manifest.tmp "$manifest"
    done
    substituteInPlace backend/tauri/build.rs \
      --replace-fail 'format!("{:.3}", Timestamp::now())' 'commit_date.clone()'

    # Paraglide normally fetches these plugins from the network.
    cp ${inlangPlugins.messageFormat} frontend/nyanpasu/inlang-message-format.js
    cp ${inlangPlugins.functionMatcher} frontend/nyanpasu/inlang-m-function-matcher.js
    substituteInPlace frontend/nyanpasu/project.inlang/settings.json \
      --replace-fail 'https://cdn.jsdelivr.net/npm/@inlang/plugin-message-format@4/dist/index.js' './inlang-message-format.js' \
      --replace-fail 'https://cdn.jsdelivr.net/npm/@inlang/plugin-m-function-matcher@2/dist/index.js' './inlang-m-function-matcher.js'

    # Install sidecars, resources and shell completions directly into the Nix
    # output instead of relying on prebuilt files in the upstream deb layout.
    jq '
      .bundle.createUpdaterArtifacts = false
      | del(.bundle.externalBin, .bundle.resources)
      | del(.bundle.linux.deb.files[]? | select(test("^completions/_?nyanpasu-cli([.]|$)")))
    ' \
      backend/tauri/tauri.conf.json > backend/tauri/tauri.conf.json.tmp
    mv backend/tauri/tauri.conf.json.tmp backend/tauri/tauri.conf.json

    mkdir -p backend/tauri/tmp
    echo '{ "hash": "${finalAttrs.src.rev}", "author": "libnyanpasu", "time": "${commitDate}" }' > backend/tauri/tmp/git-info.json
  '';

  # Match scripts/src/prepare/cli.ts. The CLI reads the nightly version from
  # the patched package.json and uses the same vendored workspace as the GUI.
  postBuild = ''
    ${rust.envVars.setEnv} cargo build --frozen -j "$NIX_BUILD_CORES" \
      --manifest-path backend/Cargo.toml --profile release-cli \
      --package nyanpasu-cli --bin nyanpasu-cli
  '';

  # Only the GUI needs GTK. The automatic hook would also wrap the helper
  # and cores, leaking the GUI's library path into those processes.
  dontWrapGApps = true;
  postFixup = ''
    wrapGApp "$out/bin/Clash Nyanpasu" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath (finalAttrs.buildInputs ++ [ vulkan-loader ])}"
    ln -s 'Clash Nyanpasu' "$out/bin/clash-nyanpasu"
  '';

  doCheck = false;

  # Exercise both read-only queries used by the Integrations page without a running GUI.
  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/nyanpasu-cli" --json install --check > /dev/null
    "$out/bin/nyanpasu-cli" --json skill status > /dev/null
    runHook postInstallCheck
  '';

  passthru.nyanpasu-service = callPackage ./nyanpasu-service.nix {
    inherit (finalAttrs) src version;
    cargoHash = serviceCargoHash;
  };

  preInstall = "pushd backend";

  postInstall = ''
    popd
    for icon in "$out"/share/icons/hicolor/*/apps/"Clash Nyanpasu.png"; do
      mv "$icon" "''${icon%/*}/clash-nyanpasu.png"
    done
    substituteInPlace "$out/share/applications/Clash Nyanpasu.desktop" \
      --replace-fail 'Icon=Clash Nyanpasu' 'Icon=clash-nyanpasu'

    ln -s ${lib.getExe finalAttrs.passthru.nyanpasu-service} "$out/bin/nyanpasu-service"
    install -Dm755 backend/target/${stdenv.hostPlatform.rust.cargoShortTarget}/release-cli/nyanpasu-cli "$out/bin/nyanpasu-cli"
    mkdir -p "$out/lib/Clash Nyanpasu/skills"
    cp -r skills/nyanpasu-cli "$out/lib/Clash Nyanpasu/skills/"
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd nyanpasu-cli \
      --bash <("$out/bin/nyanpasu-cli" completion bash) \
      --fish <("$out/bin/nyanpasu-cli" completion fish) \
      --zsh <("$out/bin/nyanpasu-cli" completion zsh)
  ''
  + lib.optionalString withMihomo ''
    ln -s ${mihomo}/bin/mihomo "$out/bin/mihomo"
  ''
  + lib.optionalString withClashRs ''
    ln -s ${clash-rs}/bin/clash-rs "$out/bin/clash-rs"
  ''
  + ''
    mkdir -p "$out/lib/Clash Nyanpasu/resources"
    ln -s ${dbip-country-lite.mmdb} "$out/lib/Clash Nyanpasu/resources/Country.mmdb"
    ln -s ${v2ray-geoip}/share/v2ray/geoip.dat "$out/lib/Clash Nyanpasu/resources/geoip.dat"
    ln -s ${v2ray-domain-list-community}/share/v2ray/geosite.dat "$out/lib/Clash Nyanpasu/resources/geosite.dat"
  '';

  meta = {
    description = "Nightly build of the Clash Nyanpasu desktop client";
    homepage = "https://nyanpasu.org/";
    changelog = "https://github.com/libnyanpasu/clash-nyanpasu/commit/${rev}";
    license = lib.licenses.gpl3Plus;
    mainProgram = "clash-nyanpasu";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    maintainers = [ ];
  };
})
