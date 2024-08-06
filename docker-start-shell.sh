#! /bin/sh
# 容器已经创建时，运行该脚本

# Make xorg disable access control, i.e. let any x client connect to our
# server.
xhost +

sudo -E docker start qt_builder_sh --attach --interactive