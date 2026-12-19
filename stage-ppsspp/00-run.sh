#!/bin/bash -e

install -D -m 0755 files/ppsspp-kiosk \
	"${ROOTFS_DIR}/usr/local/bin/ppsspp-kiosk"
install -D -m 0755 files/ppsspp-display-session \
	"${ROOTFS_DIR}/usr/local/bin/ppsspp-display-session"
install -D -m 0644 files/ppsspp-kiosk.service \
	"${ROOTFS_DIR}/etc/systemd/system/ppsspp-kiosk.service"
install -D -m 0644 files/PPSSPPos-RECOVERY.txt \
	"${ROOTFS_DIR}/boot/firmware/PPSSPPos-RECOVERY.txt"
install -D -m 0644 files/tft35a-overlay.dts \
	"${ROOTFS_DIR}/usr/share/ppssppos/tft35a-overlay.dts"
install -D -m 0644 files/99-ads7846-calibration.conf \
	"${ROOTFS_DIR}/etc/X11/xorg.conf.d/99-ads7846-calibration.conf"

on_chroot <<'EOF'
set -eu

apt-get update
apt-get install -y --no-install-recommends \
	build-essential \
	cmake \
	git \
	ninja-build \
	pkg-config \
	libegl-dev \
	libgles-dev \
	libsdl3-dev \
	libsdl3-ttf-dev \
	libxcursor-dev \
	libx11-dev \
	libxext-dev \
	libxi-dev \
	libxinerama-dev \
	libxkbcommon-dev \
	libxrandr-dev

git clone --depth 1 --branch v2.0.1 https://github.com/hrydgard/ppsspp.git /tmp/ppsspp
cd /tmp/ppsspp
.github/checkout-submodules.sh

cmake -S . -B build -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX=/usr/local \
	-DUSING_EGL=ON \
	-DUSING_GLES2=ON \
	-DUSE_DISCORD=OFF \
	-DUSE_FFMPEG=OFF \
	-DUSE_MINIUPNPC=OFF \
	-DUSE_SYSTEM_LIBPNG=OFF
cmake --build build --parallel 3 --target PPSSPPSDL
cmake --install build
install -D -m 0644 LICENSE.TXT /usr/local/share/doc/ppsspp/LICENSE.TXT
printf '%s\n' 'https://github.com/hrydgard/ppsspp/tree/v2.0.1' \
	> /usr/local/share/doc/ppsspp/SOURCE

usermod -a -G audio,input,render,video ppsspp
install -d -o ppsspp -g ppsspp /home/ppsspp/PSP/GAME

if ! grep -q '^dtoverlay=vc4-kms-v3d$' /boot/firmware/config.txt; then
	printf '\n# Enable the Raspberry Pi 3 KMS graphics driver.\ndtoverlay=vc4-kms-v3d\n' \
		>> /boot/firmware/config.txt
fi

mkdir -p /boot/firmware/overlays
dtc -@ -I dts -O dtb \
	-o /boot/firmware/overlays/tft35a.dtbo \
	/usr/share/ppssppos/tft35a-overlay.dts

sed -i \
	-e '/^dtoverlay=fbtft,spi0-0,ili9486,/d' \
	-e '/^dtoverlay=ads7846,cs=1,penirq=17,/d' \
	/boot/firmware/config.txt

for setting in \
	'dtparam=spi=on' \
	'dtoverlay=tft35a'
do
	if ! grep -Fxq "$setting" /boot/firmware/config.txt; then
		printf '%s\n' "$setting" >> /boot/firmware/config.txt
	fi
done

apt-mark auto \
	build-essential \
	cmake \
	git \
	ninja-build \
	pkg-config \
	libegl-dev \
	libgles-dev \
	libsdl3-dev \
	libsdl3-ttf-dev \
	libxcursor-dev \
	libx11-dev \
	libxext-dev \
	libxi-dev \
	libxinerama-dev \
	libxkbcommon-dev \
	libxrandr-dev \
	device-tree-compiler
apt-get autoremove -y

mkdir -p /etc/systemd/system/multi-user.target.wants
ln -sf ../ppsspp-kiosk.service \
	/etc/systemd/system/multi-user.target.wants/ppsspp-kiosk.service
ln -sf /dev/null /etc/systemd/system/getty@tty1.service

apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/ppsspp
EOF
