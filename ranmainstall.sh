#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/ranmainstall.env"

mkdir -p "$TOOLS_DIR" "$DEPS_DIR"

if [[ ! -d $TOOLS_DIR/magisk || ! -f $TOOLS_DIR/magisk/magiskboot ]]; then
  mkdir -p "$TOOLS_DIR/magisk"

  MAGISK_TMP=$(mktemp -d)
  trap 'rm -rf "$MAGISK_TMP"' EXIT

  curl -L -o "$MAGISK_TMP/magisk.apk" "$MAGISK_URL"

  unzip "$MAGISK_TMP/magisk.apk" -d "$MAGISK_TMP/magisk"
  cp "$MAGISK_TMP/magisk/lib/x86_64/libmagiskboot.so" "$TOOLS_DIR/magisk/magiskboot"
  chmod +x "$TOOLS_DIR/magisk/magiskboot"

  printf "!!! the magiskboot tool was installed; place your system orig boot.img into the %s to have it patched and replace with your own version !!!\n" "$TOOLS_DIR/magisk/stock_boot.img"
else
  printf "!!! magiskboot installation skipped !!!\n"
fi

if [[ ! -d $TOOLS_DIR/AnyKernel3 ]]; then
  git clone --depth 1 "$AK3_URL" "$TOOLS_DIR/AnyKernel3"

  printf "!!! the AnyKernel3 tool was installed; adjust its %s script for your device !!!\n" "$TOOLS_DIR/AnyKernel3/anykernel.sh"
else
  printf "!!! AnyKernel3 installation skipped !!!\n"
fi

for arg in "$@"; do
  case "$arg" in
    spes|spesn)
      if [[ ! -d $SRC_DIR ]]; then
        git clone --depth 1 "$SPES_KERNEL_URL" "$SRC_DIR"
        printf "!!! %s kernel src was installed !!!\n" "$arg"
      else
        printf "!!! skip installation of the %s kernel src, as the src folder arleady exists !!!\n" "$arg"
      fi

      if [[ ! -d $CLANG_DIR ]]; then
        git clone --depth 1 "$SPES_CLANG_URL" "$CLANG_DIR"
        printf "!!! %s specific clang compilier was installed !!!\n" "$arg"
      else
        printf "!!! skip installation of the %s specific clang compilier, as the clang folder arleady exists !!!\n" "$arg"
      fi

      exit 0
      ;;
    "")
      printf "!!! installation of device-specific components skipped !!!\n"
      exit 0
      ;;
    *)
      printf "!!! warning: your device is not supported by the auto-installation script !!!\n"
      exit 0
      ;;
  esac
done
