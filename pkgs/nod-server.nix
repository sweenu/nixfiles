{
  lib,
  stdenv,
  fetchFromGitHub,
  nodejs_24,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  makeWrapper,
  docker-client,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nod-server";
  version = "0.10.9";

  src = fetchFromGitHub {
    owner = "n8n-io";
    repo = "nod";
    rev = "3f8fcd767b60b8e60f6247f053eb1b2dbf6b85fd";
    hash = "sha256-cQRmyHktb9Gwa4XHwju+3evhlJ+AgmEVW/kIw6OCxH8=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_10;
    fetcherVersion = 3;
    hash = "sha256-tzo7r61pXfpONj+D1ODZM3Do7cN9/prl/5Slq26wpyg=";
  };

  nativeBuildInputs = [
    nodejs_24
    pnpmConfigHook
    pnpm_10
    makeWrapper
  ];

  buildPhase = ''
    runHook preBuild
    pnpm exec vite build
    CI=true pnpm --ignore-scripts prune --prod
    find node_modules -xtype l -delete
    runHook postBuild
  '';

  # Same layout as deployment/self-host/Dockerfile: the server runs its TypeScript through tsx.
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/nod/docs/src/content $out/bin
    cp -r package.json node_modules src dist $out/lib/nod/
    cp -r docs/src/content/docs $out/lib/nod/docs/src/content/
    makeWrapper ${lib.getExe nodejs_24} $out/bin/nod-server \
      --chdir $out/lib/nod \
      --add-flags "--import tsx src/server/index.ts" \
      --prefix PATH : ${lib.makeBinPath [ docker-client ]}
    runHook postInstall
  '';

  dontStrip = true;
  dontPatchELF = true;

  meta = {
    description = "Server for Nod, n8n's personal agent";
    homepage = "https://github.com/n8n-io/nod";
    license = lib.licenses.asl20;
    mainProgram = "nod-server";
    platforms = lib.platforms.linux;
  };
})
