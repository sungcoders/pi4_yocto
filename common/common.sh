REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
POKY_DIR="$REPO_ROOT/poky-rpi"
BUILD_DIR="$REPO_ROOT/build"
BBLAYERS_CONF="$BUILD_DIR/conf/bblayers.conf"

POKY_GIT="https://github.com/yoctoproject/poky.git"
META_RPI_GIT="https://github.com/agherzan/meta-raspberrypi.git"

BBLAYERS_FILE="/workspace/build/conf/bblayers.conf"
LOCALCONF_FILE="/workspace/build/conf/local.conf"
BBLAYER_RAS="/workspace/poky-rpi/meta-raspberrypi"

DIR_OUTPUT="/workspace/output/image/"
DIR_IMAGE="/workspace/build/tmp/deploy/images/raspberrypi4/"
NAME_IMAGE="core-image-minimal-raspberrypi4.rootfs-20251026163749.tar.bz2"

echo "repo root: $REPO_ROOT"

color_echo() {
  local color="$1"; shift
  local text="$*"
  local code

  case "$color" in
    black)   code=30 ;;
    red)     code=31 ;;
    green)   code=32 ;;
    yellow)  code=33 ;;
    blue)    code=34 ;;
    magenta) code=35 ;;
    cyan)    code=36 ;;
    white)   code=37 ;;
    reset)   code=0  ;;
    *)       code=0  ;; # default (no color)
  esac

  # Bold color text, reset after printing
  printf "\033[1;%sm%s\033[0m\n" "$code" "$text"
}

add_layer_bbfile() {
    NEW_LAYER=$1

    if ! grep -qF "$NEW_LAYER" "$BBLAYERS_FILE"; then
    tmp="$(mktemp)"
    awk -v layer="$NEW_LAYER" '
        BEGIN { in_bb=0 }
        /BBLAYERS[[:space:]]*[\?\+]?=[[:space:]]*"/ { in_bb=1; print; next }
        in_bb && /^\s*"\s*$/ {
        print "  " layer " \\"
        print
        in_bb=0
        next
        }
        { print }
    ' "$BBLAYERS_FILE" > "$tmp" && mv "$tmp" "$BBLAYERS_FILE"
        echo "added: $NEW_LAYER"
    else
        echo "Layer exist."
    fi
}

# Cập nhật local.conf
set_config() {
    KEY=$1
    VALUE=$2

    if grep -q "^${KEY}\s*=" "$LOCALCONF_FILE"; then
        # Đã tồn tại: cập nhật lại giá trị
        sed -i "s|^${KEY}\s*=.*|${KEY} = \"${VALUE}\"|" "$LOCALCONF_FILE"
        echo "updated: ${KEY} = \"${VALUE}\""
    else
        # Chưa tồn tại: thêm mới
        echo "${KEY} = \"${VALUE}\"" >> "$LOCALCONF_FILE"
        echo "added: ${KEY} = \"${VALUE}\""
    fi
}

copy_image() {
    SRC_IMAGE=$1
    DEST_DIR=$2

    mkdir -p "$DEST_DIR"
	# Copy all flashable images for Raspberry Pi 4 to output for user selection
	for ext in wic.bz2 img sdimg tar.bz2; do
		for f in "$SRC_IMAGE"/*raspberrypi4*.$ext; do
			[ -e "$f" ] || continue
			cp "$f" "$DEST_DIR" || { echo "Failed to copy $f to $DEST_DIR"; exit 1; }
		done
	done
}