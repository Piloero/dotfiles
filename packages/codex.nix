{
  autoPatchelfHook,
  fetchurl,
  installShellFiles,
  lib,
  stdenv,
  versionCheckHook,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "codex";
  version = "0.180.0";

  src = fetchurl {
    url = "https://github.com/openai/codex/releases/download/rust-v${finalAttrs.version}/codex-package-x86_64-unknown-linux-musl.tar.zst";
    hash = "sha256-3Ml6vAo29XfJcF+ZBuP9+wQVYTidrPHh7Rjj8J8BKKE=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoPatchelfHook
    installShellFiles
    zstd
  ];

  autoPatchelfFlags = [ "--relativize-rpath" ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    tar --zstd --no-same-owner -xf "$src" -C "$out"

    runHook postInstall
  '';

  postInstall = ''
    installShellCompletion --cmd codex \
      --bash <("$out/bin/codex" completion bash) \
      --fish <("$out/bin/codex" completion fish) \
      --zsh <("$out/bin/codex" completion zsh)
  '';

  preFixup = ''
    addAutoPatchelfSearchPath "$out/codex-resources/voice/lib"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Lightweight coding agent that runs in your terminal";
    homepage = "https://github.com/openai/codex";
    changelog = "https://github.com/openai/codex/releases/tag/rust-v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "codex";
    platforms = [ "x86_64-linux" ];
  };
})
