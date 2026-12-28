#!/usr/bin/env bash

source "$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/ranmabuild.env"

if [[ ! -d $SRC_DIR ]]; then
  printf "!!! error: kernel source dir does not exist; build stopped !!!\n" >&2
  exit 1
elif [[ ! -d $DEPS_DIR ]]; then
  printf "!!! error: deps dir does not exist; build stopped !!!\n" >&2
  exit 1
elif [[ ! -d $CLANG_DIR ]]; then
  printf "!!! error: clang dir does not exist; build stopped !!!\n" >&2
  exit 1
fi

CLEAN=false
CMD_CONFIG=""

config_setup() {
  if [[ -z $DEFCONFIGS ]]; then
    printf "!!! error: defconfigs not specified !!!\n" >&2
    exit 1
  fi
  CMD_CONFIG="make \"\$@\" $DEFCONFIGS menuconfig"
  printf "!!! the %s defconfigs will be updated !!!\n" "$DEFCONFIGS"
}

for arg in "$@"; do
  case "$arg" in
    -c|--clean)
      CLEAN=true

      if [[ ! -d $OUT_DIR || ! -d $CCACHE_DIR ]]; then
        printf "!!! warning: one of the dirs was not found during cleaning !!!\n"
      fi
      rm -rf "$OUT_DIR" "$CCACHE_DIR"
      config_setup
      ;;
  esac
done

if [[ $CLEAN == false && (! -d $OUT_DIR || ! -f $OUT_DIR/.config) ]]; then
  config_setup
fi

mkdir -p "$OUT_DIR" "$CCACHE_DIR"

SRC_TMP=$(mktemp -d /dev/shm/ranmabuild.XXXXXX)
trap 'rm -rf "$SRC_TMP"' EXIT

cp -a "$SRC_DIR"/. "$SRC_TMP/"

docker run --rm -it \
       -u "$(id -u):$(id -g)" \
       -e KBUILD_BUILD_USER="$USER" \
       -e KBUILD_BUILD_HOST="$HOSTNAME" \
       -e CCACHE_DIR=/ranmabuild/ccache \
       -v "$CLANG_DIR:/opt/clang:ro,Z" \
       -v "$SRC_TMP:/ranmabuild/src:Z" \
       -v "$OUT_DIR:/ranmabuild/out:Z" \
       -v "$CCACHE_DIR:/ranmabuild/ccache:Z" \
       "$DOCKER_IMAGE_NAME" \
       bash -c '
         set -e
         ccache -M 10G
         '"$CMD_CONFIG"'
         time make "$@" -j '"$JOBS"'
         ccache -s
       ' -- "${MAKE_ARGS[@]}"
