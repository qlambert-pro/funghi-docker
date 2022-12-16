# ===============================================================
FROM haxe:4.2-bullseye AS build-env

ARG HASHLINK_VERSION
ENV HASHLINK_VERSION=$HASHLINK_VERSION

# install dependencies
RUN apt-get update
RUN apt-get install -y build-essential
RUN apt-get install -y libpng-dev libturbojpeg-dev libvorbis-dev libopenal-dev libsdl2-dev libmbedtls-dev libuv1-dev libsqlite3-dev

# clone hashlink into /src
RUN mkdir /src
RUN git clone --depth 1 --branch $HASHLINK_VERSION https://github.com/HaxeFoundation/hashlink /src
WORKDIR /src

# compile hashlink
RUN make
RUN make install

# print out the hashlink version
RUN hl --version && echo ""


# ===============================================================
FROM haxe:4.2-bullseye

LABEL maintainer="haath@protonmail.com"

# copy hashlink from the build environment and create symlink
RUN mkdir -p /opt/hl
COPY --from=build-env /usr/local/bin/hl /opt/hl/
COPY --from=build-env /usr/local/lib/*.hdll /opt/hl/
COPY --from=build-env /usr/local/lib/libhl.so /opt/hl/
RUN mkdir -p /opt/hl/include
COPY --from=build-env /usr/local/include/hl.h /opt/hl/include/
COPY --from=build-env /usr/local/include/hlc.h /opt/hl/include/
COPY --from=build-env /usr/local/include/hlc_main.c /opt/hl/include/
RUN ln -s /opt/hl/hl /usr/local/bin/hl

# print out the hashlink version
RUN hl --version && echo ""

CMD [ "hl" ]
