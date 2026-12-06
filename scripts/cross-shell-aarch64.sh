#!/bin/sh
# Cross-compile cheip-shell for aarch64 musl (device feature: software on simpledrm + femtovg).
# Usage: cross-shell-aarch64.sh SYSROOT OUT [strip]
set -e
SYSROOT=$(readlink -f "$1"); OUT=$(realpath -m "$2")
T=aarch64-alpine-linux-musl
for c in clang clang++; do
	o=/tmp/cc-aarch64; [ $c = clang++ ] && o=/tmp/cxx-aarch64
	cat > $o <<EOF
#!/bin/sh
for a do shift; case "\$a" in --target=*) ;; *) set -- "\$@" "\$a" ;; esac; done
exec $c --target=$T --sysroot=$SYSROOT -fuse-ld=lld "\$@"
EOF
	chmod +x $o
done
export CC_aarch64_unknown_linux_musl=/tmp/cc-aarch64
export CXX_aarch64_unknown_linux_musl=/tmp/cxx-aarch64
export AR_aarch64_unknown_linux_musl=llvm-ar
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_MUSL_LINKER=/tmp/cc-aarch64
export RUSTFLAGS="-C target-feature=-crt-static"
export CARGO_PROFILE_RELEASE_STRIP=false
export PKG_CONFIG_ALLOW_CROSS=1 PKG_CONFIG_SYSROOT_DIR=$SYSROOT
export PKG_CONFIG_LIBDIR=$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig
export SDKTARGETSYSROOT=$SYSROOT
export BINDGEN_EXTRA_CLANG_ARGS="--target=$T --sysroot=$SYSROOT"
cd "$(dirname "$0")/../shell"
cargo build --release --target aarch64-unknown-linux-musl --no-default-features --features device --bin cheip-shell
B=target/aarch64-unknown-linux-musl/release/cheip-shell
cp "$B" "$OUT"
[ "${3:-}" = strip ] && llvm-strip "$OUT"
file "$OUT"
