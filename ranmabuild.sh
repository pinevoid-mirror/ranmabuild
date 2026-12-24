#!/usr/bin/env bash

source ./ranmabuild.env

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

CMD_CONFIG=""

defconfigs_update() {
  if [[ $DEFCONFIGS -eq "" ]]; then
    printf "!!! error: defconfigs not specified !!!\n" >&2
    exit 1
  fi
  CMD_CONFIG="make \"\$@\" $DEFCONFIGS"
  printf "!!! the %s defconfigs will be updated !!!\n" "$DEFCONFIGS"
}

if [[ ! -d $OUT_DIR ]]; then
  defconfigs_update
fi

for arg in "$@"; do
  case "$arg" in
    -c|--clean)
      if [[ ! -d $OUT_DIR || ! -d $CCACHE_DIR ]]; then
        printf "!!! warning: one of the dirs was not found during cleaning !!!\n"
      fi
      rm -rf "$OUT_DIR" "$CCACHE_DIR"
      defconfigs_update
      ;;
    -ud|--update-defconfs)
      defconfigs_update
      ;;
  esac
done

mkdir -p "$OUT_DIR" "$CCACHE_DIR"

docker run --rm -it \
       -u "$(id -u):$(id -g)" \
       -e KBUILD_BUILD_USER="$USER" \
       -e KBUILD_BUILD_HOST="$HOSTNAME" \
       -e CCACHE_DIR=/ranmabuild/ccache \
       -v "$CLANG_DIR:/opt/clang:ro,Z" \
       -v "$SRC_DIR:/ranmabuild/src:ro,Z" \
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
