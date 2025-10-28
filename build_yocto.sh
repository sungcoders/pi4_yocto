source ./common/common.sh

set -euo pipefail

git clone -b scarthgap "$POKY_GIT" "$POKY_DIR" || true
git clone -b scarthgap "$META_RPI_GIT" "$POKY_DIR/meta-raspberrypi" || true

cd "$POKY_DIR"
set +u
source oe-init-build-env "$BUILD_DIR"
set -u

add_layer_bbfile "$BBLAYER_RAS"

set_config "MACHINE" "raspberrypi4"
set_config "INIT_MANAGER" "systemd"
set_config "LICENSE_FLAGS_ACCEPTED" "synaptics-killswitch"

bitbake core-image-minimal || { echo "bitbake failed"; exit 1; }
# bitbake core-image-base || { echo "bitbake failed"; exit 1; }
copy_image "$DIR_IMAGE/$NAME_IMAGE" "$DIR_OUTPUT"
color_echo green "Done."