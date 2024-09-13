#! /bin/bash
set -e # 失败立即退出
set -x
SCRIPT_PATH=`readlink -f $0`
QT_TOP_DIR=`dirname $SCRIPT_PATH`

[[ -z ${QT_MAIN_VERSION+x} ]] && QT_MAIN_VERSION="5.15"
[[ -z ${QT_VERSION+x} ]] && QT_VERSION="5.15.2"

QT_INSTALL_X86_DIR=/opt/Qt${QT_VERSION}/${QT_VERSION}/gcc_64
QT_INSTALL_AARCH64_DIR=/opt/Qt${QT_VERSION}/${QT_VERSION}/aarch64
QT_INSTALL_ARMV7_DIR=/opt/Qt${QT_VERSION}/${QT_VERSION}/armv7
QT_SOURCE_URL="https://download.qt.io/archive/qt/${QT_MAIN_VERSION}/${QT_VERSION}/single/qt-everywhere-src-${QT_VERSION}.tar.xz"
QT_SOURCE_TAR="qt-everywhere-src-${QT_VERSION}.tar.xz"
QT_SOURCE_DIR="qt-everywhere-src-${QT_VERSION}"
QT_BUILD_CORES=$(($(nproc) - 1))

# download qt source
echo "download qt source, url: $QT_SOURCE_URL"
#wget -e "http_proxy=http://10.1.8.1:1080" -e "https_proxy=http://10.1.8.1:1080" $QT_SOURCE_URL
wget $QT_SOURCE_URL
tar -xvf $QT_SOURCE_TAR > /dev/null

TARGET_VERSION="5.15"
# ===build x86_64===
echo "start build x86_64..."
pushd $QT_TOP_DIR
QT_BUILD_DIR="build_x86"
if [ $(echo "$QT_MAIN_VERSION < $TARGET_VERSION" | bc) -eq 1 ]; then
    VER_DIFF_FLAGS="-skip qtquick3d"
else
    VER_DIFF_FLAGS="-bundled-xcb-xinput"
fi
mkdir ${QT_BUILD_DIR} && cd ${QT_BUILD_DIR}
../${QT_SOURCE_DIR}/configure \
-verbose \
-opensource \
-release \
-shared \
-confirm-license \
-nomake tests \
-no-opengl \
-skip qtwebengine \
-skip qtlocation \
-nomake examples \
-make libs \
-prefix ${QT_INSTALL_X86_DIR} \
-xcb -xcb-xlib ${VER_DIFF_FLAGS}
make -j$(QT_BUILD_CORES)
make install
popd # $QT_TOP_DIR
# clean build
rm -rf ${QT_BUILD_DIR}
echo "build x86_64 done"


# ===build aarch64===
echo "start build aarch64..."
pushd $QT_TOP_DIR
QT_BUILD_DIR="build_aarch64"
if [ $(echo "$QT_MAIN_VERSION < $TARGET_VERSION" | bc) -eq 1 ]; then
    VER_DIFF_FLAGS="-skip qtquick3d"
else
    VER_DIFF_FLAGS=""
fi
mkdir ${QT_BUILD_DIR} && cd ${QT_BUILD_DIR}
../${QT_SOURCE_DIR}/configure \
-verbose \
-opensource \
-release \
-shared \
-confirm-license \
-nomake tests \
-no-opengl ${VER_DIFF_FLAGS} \
-skip qtwebengine \
-skip qtlocation \
-nomake examples \
-make libs \
-prefix ${QT_INSTALL_AARCH64_DIR} \
-xplatform linux-aarch64-gnu-g++
make -j$(QT_BUILD_CORES)
make install
popd # $QT_TOP_DIR
# clean build
rm -rf ${QT_BUILD_DIR}
echo "build aarch64 done"

# ===build armv7===
echo "start build armv7..."
pushd $QT_TOP_DIR
QT_BUILD_DIR="build_armv7"
if [ $(echo "$QT_MAIN_VERSION < $TARGET_VERSION" | bc) -eq 1 ]; then
    VER_DIFF_FLAGS="-skip qtquick3d"
else
    VER_DIFF_FLAGS=""
fi
mkdir ${QT_BUILD_DIR} && cd ${QT_BUILD_DIR}
sed -i 's/arm-linux-gnueabi-/arm-linux-gnueabihf-/g' ../${QT_SOURCE_DIR}/qtbase/mkspecs/linux-arm-gnueabi-g++/qmake.conf
../${QT_SOURCE_DIR}/configure \
-verbose \
-opensource \
-release \
-shared \
-confirm-license \
-nomake tests \
-no-opengl ${VER_DIFF_FLAGS} \
-skip qtwebengine \
-skip qtlocation \
-nomake examples \
-make libs \
-prefix ${QT_INSTALL_ARMV7_DIR} \
-xplatform linux-arm-gnueabi-g++
make -j$(QT_BUILD_CORES)
make install
popd # $QT_TOP_DIR
# clean build
rm -rf ${QT_BUILD_DIR}
echo "build armv7 done"

# ===build linuxdeployqt===
echo "start build linuxdeployqt..."
pushd $QT_TOP_DIR
git clone https://gitee.com/code_clouds/linuxdeployqt.git
cd linuxdeployqt
${QT_INSTALL_X86_DIR}/bin/qmake
make -j$(QT_BUILD_CORES)
# install
cp bin/linuxdeployqt /usr/local/bin/
popd # $QT_TOP_DIR
rm -rf linuxdeployqt
echo "build linuxdeployqt done"

# clean download
rm -rf $QT_SOURCE_TAR $QT_SOURCE_DIR
