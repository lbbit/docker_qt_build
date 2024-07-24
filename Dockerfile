FROM ubuntu:16.04

ENV QT_MAIN_VERSION 5.15
ENV QT_VERSION 5.15.2

# Build prerequisites
RUN apt-get -y update && apt-get -y install qtbase5-dev \
	build-essential python

# xcb dependencies
RUN apt-get -y update && apt-get -y install libfontconfig1-dev libfreetype6-dev libx11-dev \
	libx11-xcb-dev libxext-dev libxfixes-dev libxi-dev libxrender-dev \
	libxcb1-dev libxcb-glx0-dev libxcb-keysyms1-dev libxcb-image0-dev \
	libxcb-shm0-dev libxcb-icccm4-dev libxcb-sync-dev libxcb-xfixes0-dev \
	libxcb-shape0-dev libxcb-randr0-dev libxcb-render-util0-dev \
	libxkbcommon-dev libxkbcommon-x11-dev libxcb-xtest0-dev libxcb-xinerama0-dev \
	libxcb-xkb-dev '^libxcb.*-dev' libglu1-mesa-dev libxcb-util-dev

# Other useful tools
RUN apt-get -y update && apt-get -y install wget \
	zip git vim

# linuxdeployqt dependencies
RUN apt-get -y update && apt-get -y install patchelf

# aarch64 dependencies
RUN apt-get -y update && apt-get -y install g++-aarch64-linux-gnu

# arm dependencies
RUN apt-get -y update && apt-get -y install g++-arm-linux-gnueabihf

# Simple root password in case we want to customize the container
RUN echo "root:root" | chpasswd

# build qt
RUN mkdir -p /qt/build

WORKDIR /qt/build

ADD build_qt.sh /qt/build/build_qt.sh
RUN QT_VERSION=$QT_VERSION QT_MAIN_VERSION=$QT_MAIN_VERSION /qt/build/build_qt.sh

RUN mkdir -p /qt/code

# 默认你无屏幕显示，方便运行Qt测试用例程序
ENV QT_QPA_PLATFORM offscreen

WORKDIR /qt/code

CMD ["bash"]