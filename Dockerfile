FROM debian:latest

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update
RUN apt-get -y dist-upgrade

RUN apt-get -y install apt-file
RUN apt-file update

RUN apt-get -y install git
RUN apt-get -y install wget

RUN mkdir /usr/src/edk2
WORKDIR /usr/src/edk2
RUN git clone https://github.com/tianocore/edk2.git
RUN git clone https://github.com/tianocore/edk2-platforms.git
RUN git clone https://github.com/tianocore/edk2-non-osi.git

ENV PACKAGES_PATH=/usr/src/edk2/edk2:/usr/src/edk2/edk2-platforms:/usr/src/edk2/edk2-non-osi

WORKDIR /usr/src/edk2/edk2
RUN git submodule update --init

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
RUN apt-get -y install binutils-aarch64-linux-gnu
RUN apt-get -y install gcc-aarch64-linux-gnu
RUN apt-get -y install cpp-aarch64-linux-gnu
RUN apt-get -y install clang
RUN apt-get -y install llvm
RUN apt-get -y install lld


ENV EDK_TOOLS_PATH=/usr/src/edk2/edk2/BaseTools
WORKDIR /usr/src/edk2
RUN --mount=type=cache,id=ccache,target=/ccache \
	ccache -z; \
	CCACHE_DIR=/ccache make CC="ccache gcc" -C edk2/BaseTools -j $(nproc); \
	ccache --show-stats;

RUN --mount=type=cache,id=ccache-arm64,target=/ccache \
	bash -c 'source edk2/edksetup.sh && CCACHE_DIR=/ccache CC="ccache gcc" GCC_AARCH64_PREFIX=aarch64-linux-gnu- bear -- build -a AARCH64 -t GCC -p Platform/Qemu/SbsaQemu/SbsaQemu.dsc'
RUN --mount=type=cache,id=ccache-arm64,target=/ccache \
	bash -c 'source edk2/edksetup.sh && CCACHE_DIR=/ccache CC="ccache gcc" GCC_AARCH64_PREFIX=aarch64-linux-gnu- bear --append -- build -a AARCH64 -t GCC -p ArmVirtPkg/ArmVirtQemu.dsc'
RUN --mount=type=cache,id=ccache-x64,target=/ccache \
	bash -c 'source edk2/edksetup.sh && CCACHE_DIR=/ccache CC="ccache gcc" bear --append -- build -a X64 -t GCC -p OvmfPkg/OvmfPkgX64.dsc'
#RUN --mount=type=cache,id=ccache,target=/ccache \
#	bash -c 'source edksetup.sh && CCACHE_DIR=/ccache CC="ccache gcc" bear -- ./OvmfPkg/build.sh'
