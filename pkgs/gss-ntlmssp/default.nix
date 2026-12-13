{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  krb5,
  openssl,
  libunistring,
  zlib,
}:
# GSSAPI NTLMSSP mechanism: lets krb5's SPNEGO fall back to NTLM
# (bank SQL servers have no Kerberos SPNs). Not in nixpkgs (checked 2026-12-13).
stdenv.mkDerivation (finalAttrs: {
  pname = "gss-ntlmssp";
  version = "1.3.2";

  src = fetchFromGitHub {
    owner = "gssapi";
    repo = "gss-ntlmssp";
    rev = "v${finalAttrs.version}";
    hash = "sha256-aDMNOLAmpocEqVhviPeW6MDsoAobmIxeoU6yYXbYhEo=";
  };

  nativeBuildInputs = [autoreconfHook pkg-config krb5.dev];
  buildInputs = [krb5 openssl libunistring zlib];

  configureFlags = [
    "--without-wbclient" # no samba/winbind, credentials come from NTLM_USER_FILE
    "--without-manpages" # skips the docbook/xsltproc toolchain
    "--disable-nls"
  ];

  # upstream tests need a samba/winbind setup
  doCheck = false;

  meta = {
    description = "GSSAPI NTLMSSP mechanism";
    homepage = "https://github.com/gssapi/gss-ntlmssp";
    license = lib.licenses.isc;
    platforms = lib.platforms.linux;
  };
})
