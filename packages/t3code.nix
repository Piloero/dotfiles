# clanker coded t3 package

{
  cacert,
  cloudflared,
  copyDesktopItems,
  electron_44,
  fetchFromGitHub,
  fetchPnpmDeps,
  installShellFiles,
  jq,
  lib,
  libsecret,
  makeBinaryWrapper,
  makeDesktopItem,
  node-gyp,
  nodejs_26,
  pkg-config,
  pnpm_12,
  pnpmBuildHook,
  pnpmConfigHook,
  python3,
  rustPlatform,
  stdenv,
  vulkan-loader,
}:

let
  version = "0.1.16";
  appName = "T3 Code (Beta)";
  electron = electron_44;
  nodejs = nodejs_26;
  pnpm = pnpm_12;
  desktopIcon = "assets/prod/black-universal-1024.png";

  src = fetchFromGitHub {
    owner = "pingdotgg";
    repo = "t3code";
    tag = "v${version}";
    hash = "sha256-g7iwYrCBnxcIZ/oOC7JmHyY3Z32dVq6R5j0+1MJtw8M=";
  };

  resourceMonitor = rustPlatform.buildRustPackage {
    pname = "t3code-resource-monitor";
    inherit version src;
    sourceRoot = "${src.name}/native/resource-monitor";
    cargoHash = "sha256-QartZALjE2BxgfKcV3CJjtG6oSNE/Vcbz2ESx1UrRbk=";
    meta.mainProgram = "t3-resource-monitor";
  };

  hyprlandSnapShot = rustPlatform.buildRustPackage {
    pname = "t3code-hyprland-snap-shot";
    inherit version src;
    sourceRoot = "${src.name}/native/hyprland-snap-shot";
    cargoHash = "sha256-oki1DAzUJ/8YIFhaJlw2wOukiQMcAaexdJqxDcFXFW4=";
    meta.mainProgram = "t3-hyprland-snap-shot";
  };

  wrapperArgs = [
    "--set-default"
    "T3CODE_CLOUDFLARED_PATH"
    (lib.getExe cloudflared)
    "--set-default"
    "T3CODE_TELEMETRY_ENABLED"
    "false"
    "--set-default"
    "T3CODE_RESOURCE_MONITOR_PATH"
    (lib.getExe resourceMonitor)
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "t3code";
  inherit version src;
  strictDeps = true;
  __structuredAttrs = true;

  # pnpm 12.9 in nixpkgs checks the raw specifier before resolving the
  # `undici@^8: 8.12.4` override recorded by pnpm 12.26 in pnpm-lock.yaml.
  postPatch = ''
    substituteInPlace apps/server/package.json \
      --replace-fail '"undici": "catalog:"' '"undici": "8.12.4"'
  '';

  nativeBuildInputs = [
    cacert
    copyDesktopItems
    installShellFiles
    jq
    makeBinaryWrapper
    node-gyp
    nodejs
    pkg-config
    pnpm
    pnpmBuildHook
    pnpmConfigHook
    python3
  ];

  buildInputs = [ libsecret ];

  pnpmWorkspaces = [
    "@t3tools/monorepo"
    "t3..."
    "@t3tools/desktop..."
    "@t3tools/scripts..."
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit pnpm;
    pname = "t3code-unwrapped";
    inherit (finalAttrs)
      version
      src
      postPatch
      pnpmWorkspaces
      ;
    fetcherVersion = 5;
    hash = "sha256-BOXiyB77KQ1Yp7/v5T50ptvXt66pxukpJD49RAS7X/k=";
  };

  preBuild = ''
    export pnpm_config_verify_deps_before_run=false
    node scripts/update-release-package-versions.ts ${finalAttrs.version}

    export npm_config_nodedir=${nodejs}
    export ELECTRON_SKIP_BINARY_DOWNLOAD=1
    pnpm rebuild --pending "''${pnpmInstallFlags[@]}" --filter '!@t3tools/monorepo'
  '';

  pnpmBuildScript = "build:desktop";

  postBuild = ''
    pnpm vp cache clean
  '';

  dontPatchELF = true;
  noAuditTmpdir = true;

  installPhase = ''
    runHook preInstall

    mkdir --parents "$out"/libexec/t3code/apps/desktop "$out"/libexec/t3code/apps/server
    cp --recursive --no-preserve=mode node_modules "$out"/libexec/t3code
    cp --recursive --no-preserve=mode apps/server/{node_modules,dist} "$out"/libexec/t3code/apps/server
    cp --recursive --no-preserve=mode \
      apps/desktop/{node_modules,dist-electron} \
      "$out"/libexec/t3code/apps/desktop

    jq '.name = "t3code" | del(.productName)' apps/desktop/package.json \
      > "$out"/libexec/t3code/apps/desktop/package.json

    mkdir --parents "$out"/libexec/t3code/apps/desktop/prod-resources
    install --mode=444 ${desktopIcon} \
      "$out"/libexec/t3code/apps/desktop/prod-resources/icon.png
    install -Dm755 \
      native/browser-secret/build/${stdenv.hostPlatform.node.arch}/t3-browser-secret \
      "$out"/libexec/t3code/apps/desktop/prod-resources/browser-secret/t3-browser-secret
    install -Dm755 ${lib.getExe hyprlandSnapShot} \
      "$out"/libexec/t3code/native/hyprland-snap-shot/target/release/t3-hyprland-snap-shot

    find "$out"/libexec/t3code -xtype l -delete

    makeWrapper ${lib.getExe nodejs} "$out"/bin/t3 \
      --add-flags "$out"/libexec/t3code/apps/server/dist/bin.mjs \
      ${lib.escapeShellArgs wrapperArgs}

    makeWrapper ${lib.getExe electron} "$out"/bin/t3code-desktop \
      --add-flags "$out"/libexec/t3code/apps/desktop \
      --set-default T3CODE_DESKTOP_LAUNCHER_PATH "$out/bin/t3code-desktop" \
      --inherit-argv0 \
      ${lib.escapeShellArgs wrapperArgs}

    mkdir --parents "$out"/share/icons/hicolor/{1024x1024,scalable}/apps
    install --mode=444 ${desktopIcon} \
      "$out"/share/icons/hicolor/1024x1024/apps/t3code.png
    install --mode=444 assets/prod/logo.svg \
      "$out"/share/icons/hicolor/scalable/apps/t3code.svg

    runHook postInstall
  '';

  postInstall = ''
    for shell in bash fish zsh; do
      installShellCompletion --cmd t3 --"$shell" <("$out/bin/t3" --completions "$shell")
    done
  '';

  postFixup = ''
    for module in \
      "$out"/libexec/t3code/node_modules/.pnpm/node-pty@*/node_modules/node-pty/prebuilds/linux-${stdenv.hostPlatform.node.arch}/pty.node \
      "$out"/libexec/t3code/node_modules/.pnpm/@koromix+koffi-linux-${stdenv.hostPlatform.node.arch}@*/node_modules/@koromix/koffi-linux-${stdenv.hostPlatform.node.arch}/linux_${stdenv.hostPlatform.node.arch}/koffi.node \
      "$out"/libexec/t3code/node_modules/.pnpm/onnxruntime-node@*/node_modules/onnxruntime-node/bin/napi-v6/linux/${stdenv.hostPlatform.node.arch}/{onnxruntime_binding.node,libonnxruntime.so.*} \
      "$out"/libexec/t3code/node_modules/.pnpm/@transcribe-cpp+linux-${stdenv.hostPlatform.node.arch}-*@*/node_modules/@transcribe-cpp/linux-${stdenv.hostPlatform.node.arch}-*/*.so*; do
      patchelf --add-rpath ${lib.makeLibraryPath [ stdenv.cc.cc.lib ]} "$module"
    done
    for module in "$out"/libexec/t3code/node_modules/.pnpm/@transcribe-cpp+linux-${stdenv.hostPlatform.node.arch}-*@*/node_modules/@transcribe-cpp/linux-${stdenv.hostPlatform.node.arch}-*/libggml-vulkan.so; do
      patchelf --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]} "$module"
    done
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "t3code";
      desktopName = appName;
      comment = "Minimal web GUI for coding agents";
      exec = "t3code-desktop %U";
      terminal = false;
      icon = "t3code";
      startupWMClass = "t3code";
      categories = [ "Development" ];
      mimeTypes = [ "x-scheme-handler/t3code" ];
    })
  ];

  meta = {
    description = "Minimal web GUI for coding agents";
    homepage = "https://t3.codes";
    changelog = "https://github.com/pingdotgg/t3code/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "t3code-desktop";
    platforms = lib.platforms.linux;
  };
})
