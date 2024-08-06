#! /bin/sh
# 容器未创建时，需要先运行该脚本

# Make xorg disable access control, i.e. let any x client connect to our
# server.
xhost +

# Debug output for DISPLAY
echo "DISPLAY is set to: $DISPLAY"

# Create the container with all options needed to let a GUI program
# like qtcreator connect to the host xorg server.
sudo -E docker run -it \
	--privileged \
	-v /tmp/.X11-unix:/tmp/.X11-unix \
	-v ./code:/qt/code \
	-e DISPLAY=$DISPLAY \
	--name qt_builder_sh \
	hc_sw/qt_builder