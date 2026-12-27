{
  lib,
  stdenv,
  kernel,
  kernelModuleMakeFlags,
  bc,
  pahole,
  src,
}:

let
  kdir = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
  flags = kernelModuleMakeFlags ++ [
    "ARCH=x86_64"
    "KSRC=${kdir}"
    "INSTALL_MOD_PATH=${placeholder "out"}"
  ];
in
stdenv.mkDerivation {
  pname = "rtl8851bu";
  version = "v1.19.10";

  inherit src;

  nativeBuildInputs = [ bc pahole ];
  hardeningDisable = [ "pic" ];

  makeFlags = flags;

  prePatch = ''
    substituteInPlace Makefile --replace-fail "-Werror" ""
  '';

  installPhase = ''
    runHook preInstall
    make -C ${kdir} M="$PWD" ${lib.escapeShellArgs flags} \
      INSTALL_MOD_DIR=kernel/drivers/net/wireless/realtek/rtl8851bu \
      DEPMOD=true modules_install
    runHook postInstall
  '';
}
