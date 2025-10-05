FROM debian:latest

ENV DEBIAN_FRONTEND=noninteractive
ARG LINUX_VER=6.16.4

RUN apt-get update
RUN apt-get -y dist-upgrade

RUN apt-get -y install apt-file
RUN apt-file update

RUN apt-get -y install git
RUN apt-get -y install wget

WORKDIR /usr/src
RUN git clone https://github.com/tianocore/edk2.git
WORKDIR /usr/src/edk2
RUN git submodule update --init
RUN git clone https://github.com/google/brotli.git
RUN wget https://github.com/tianocore/edk2/releases/download/edk2-stable202011/submodule-BaseTools-Source-C-BrotliCompress-brotli.zip

RUN apt-get -y install build-essential
RUN apt-get -y install bison
RUN apt-get -y install bear
RUN apt-get -y install bc
RUN apt-get -y install vim
RUN apt-get -y install flex
RUN apt-get -y install nasm
RUN apt-get -y install iasl
RUN apt-get -y install libelf-dev
RUN apt-get -y install libssl-dev
RUN apt-get -y install cmake
RUN apt-get -y install ccache
RUN apt-get -y install python3
RUN apt-get -y install python3-apt
RUN apt-get -y install uuid-dev
RUN apt-get -y install unzip


WORKDIR /usr/src/edk2
RUN --mount=type=cache,id=ccache,target=/ccache \
	ccache -z; \
	CCACHE_DIR=/ccache make CC="ccache gcc" -C BaseTools -j $(nproc); \
	ccache --show-stats;
ADD target.txt /usr/src/edk2/Conf/target.txt
RUN --mount=type=cache,id=ccache,target=/ccache \
	bash -c 'source edksetup.sh && CCACHE_DIR=/ccache CC="ccache gcc" bear -- build'
#RUN --mount=type=cache,id=ccache,target=/ccache \
#	bash -c 'source edksetup.sh && CCACHE_DIR=/ccache CC="ccache gcc" bear -- ./OvmfPkg/build.sh'
