# ===============================================================
FROM haxe:latest AS build-env

# install dependencies
RUN apt-get update
RUN apt-get install -y build-essential
RUN apt-get install -y libpng-dev libturbojpeg-dev libvorbis-dev libopenal-dev libsdl2-dev libglu1-mesa-dev libmbedtls-dev libuv1-dev libsqlite3-dev

# clone hashlink into /src
RUN mkdir /src
RUN git clone --depth 1 https://github.com/HaxeFoundation/hashlink /src
WORKDIR /src

# compile hashlink
RUN make
RUN make install

# print out the hashlink version
RUN hl --version && echo ""

# ===============================================================
FROM ubuntu:latest AS snap-env

RUN apt-get update
RUN apt-get install -y --no-install-recommends snapd
RUN snap install blender --classic

 # ===============================================================
FROM haxe:latest

# install dependencies
RUN apt-get update
RUN apt-get install -y --no-install-recommends make lame inkscape krita imagemagick libpng-dev libturbojpeg-dev libvorbis-dev libopenal-dev libsdl2-dev libglu1-mesa-dev libmbedtls-dev libuv1-dev libsqlite3-dev

# copy hashlink from the build environment
COPY --from=build-env /usr/local/bin/hl /usr/local/bin/
COPY --from=build-env /usr/local/lib/*.hdll /usr/local/lib/
COPY --from=build-env /usr/local/lib/libhl.so /usr/local/lib/
COPY --from=build-env /usr/local/include/hl.h /usr/local/include/
COPY --from=build-env /usr/local/include/hlc.h /usr/local/include/
COPY --from=build-env /usr/local/include/hlc_main.c /usr/local/include/
COPY --from=snap-env /usr/bin/blender /usr/bin/blender

# print out the hashlink version
RUN hl --version && echo ""
RUN blender --version && echo ""
RUN inkscape --version && echo ""
RUN krita --version && echo ""

CMD [ "hl" ]
