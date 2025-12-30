#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT=.mbedtls
XCFRAMEWORK=Prebuilt/mbedtls.xcframework
BUILD_DIR=${REPO_ROOT}/build

if [ ! -e ${REPO_ROOT} ] ; then
    git clone --depth 1 https://github.com/ARMmbed/mbedtls.git ${REPO_ROOT}
    (cd ${REPO_ROOT} && git submodule update --init --recursive)
fi

rm -rf ${XCFRAMEWORK}
mkdir -p ${BUILD_DIR}

build() {
  local sdk=$1
  local arch=$2
  local build_dir=$3

  cmake -S ${REPO_ROOT} -B ${build_dir} \
    -DCMAKE_INSTALL_PREFIX=${build_dir}/usr \
    -DCMAKE_SYSTEM_NAME=iOS \
    -DCMAKE_OSX_SYSROOT=${sdk} \
    -DCMAKE_OSX_ARCHITECTURES=${arch} \
    -DCMAKE_BUILD_TYPE=Release \
    -DENABLE_PROGRAMS=OFF \
    -DENABLE_TESTING=OFF

  cmake --build ${build_dir} -- -j $(nproc) VERBOSE=1
  cmake --install ${build_dir}

  libtool -static -o ${build_dir}/libmbedtls.a ${build_dir}/usr/lib/*.a
}

IOS_BUILD_DIR=${BUILD_DIR}/ios
build "iphoneos" "arm64" ${IOS_BUILD_DIR}

IOS_SIMULATOR_BUILD_DIR=${BUILD_DIR}/ios-simulator
build "iphonesimulator" "arm64" ${IOS_SIMULATOR_BUILD_DIR}

xcodebuild \
    -create-xcframework \
    -library ${IOS_BUILD_DIR}/libmbedtls.a -headers ${IOS_BUILD_DIR}/usr/include \
    -library ${IOS_SIMULATOR_BUILD_DIR}/libmbedtls.a -headers ${IOS_SIMULATOR_BUILD_DIR}/usr/include \
    -output ${XCFRAMEWORK}
