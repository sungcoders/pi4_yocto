
DIR_OUTPUT="/workspace/output/image/"
DIR_IMAGE="/workspace/build/tmp/deploy/images/raspberrypi4/"
NAME_IMAGE="core-image-minimal-raspberrypi4.rootfs-20251026163749.tar.bz2"

cd poky-rpi/
# source oe-init-build-env
source oe-init-build-env ../build
# bitbake core-image-base
bitbake core-image-minimal
cp $DIR_IMAGE/$NAME_IMAGE $DIR_OUTPUT
echo "Image copied to output folder ${DIR_OUTPUT}"