FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update
RUN apt-get install -y --no-install-recommends \
            git flex bison bc openssl \ 
            cpio lz4 \
            build-essential ccache python2 \
            libssl-dev libelf-dev libncurses-dev perl \
            gcc-aarch64-linux-gnu gcc-arm-linux-gnueabi
RUN ln -sf /usr/bin/python2 /usr/bin/python
RUN rm -rf /var/lib/apt/lists/*
RUN mkdir -p /ranmabuild

ENV PATH="/opt/clang/bin:${PATH}"

WORKDIR /ranmabuild/src
