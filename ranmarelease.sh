#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/ranmarelease.env"

if [[ ! -f $IMAGE_PATH || ! -f $DTBO_PATH ]]; then
  printf "!!! error: packed kernel image or dtbo not found in out dir !!!\n" >&2
  exit 1
fi

DATE_TAG=$(date +%Y%m%d-%H%M%S)
RELEASE_DIR=$ROOT_DIR/releases/$DATE_TAG

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

for arg in "$@"; do
  case "$arg" in
    -magiskboot)
      if [[ ! -d $TOOLS_DIR/magisk || ! -f $TOOLS_DIR/magisk/magiskboot ]]; then
        printf "!!! error: magiskboot tool not found !!!\n" >&2
        exit 1
      fi
      if [[ ! -f $STOCK_BOOT ]]; then
        printf "!!! error: stock boot image for patching not found !!!\n" >&2
        exit 1
      fi

      mkdir -p "$RELEASE_DIR/fastboot"

      cp "$DTBO_PATH" "$RELEASE_DIR/fastboot/"

      (
        mkdir -p "$WORK_DIR/magiskboot" && cd "$_"

        $MAGISKBOOT unpack "$STOCK_BOOT"
        cp "$IMAGE_PATH" kernel
        $MAGISKBOOT repack "$STOCK_BOOT" "$RELEASE_DIR/fastboot/boot.img"
      )
      ;;
    -ak3)
      if [[ ! -d $TOOLS_DIR/AnyKernel3 ]]; then
        printf "!!! error: ak3 tool not found !!!\n" >&2
        exit 1
      fi

      mkdir -p "$RELEASE_DIR/recovery"

      cp -r "$TOOLS_DIR/AnyKernel3" "$WORK_DIR/ak3"
      cp "$IMAGE_PATH" "$DTBO_PATH" "$WORK_DIR/ak3/"

      (
        cd "$WORK_DIR/ak3"
        zip -r9 \
            "$RELEASE_DIR/recovery/$KERNEL_NAME-$DATE_TAG.zip" \
            . \
            -x '.git/*' 'README.md'
      )
      ;;
  esac
done

tree "$RELEASE_DIR"
