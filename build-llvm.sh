#!/bin/sh

# Usage: build-llvm.sh PREFIX

set -x
set -e

PREFIX=$1

mkdir -p $PREFIX/sysroot/usr/lib
mkdir -p $PREFIX/sysroot/lib
mkdir -p $PREFIX/sysroot/usr/include

# Include this if you want LLVMgold.so
# -DLLVM_BINUTILS_INCDIR=/usr/include \

rm -rf build-llvm-$ARCH
mkdir -p build-llvm-$ARCH
cmake -G Ninja \
    -S /home/noah/code/llvm-project/llvm \
    -B build-llvm-$ARCH \
    -DCMAKE_BUILD_TYPE=Debug \
    -DLLVM_USE_LINKER=lld \
    -DLLVM_ENABLE_ASSERTIONS=ON \
    -DCMAKE_C_COMPILER=clang \
    -DCMAKE_CXX_COMPILER=clang++ \
    -DLLVM_ENABLE_PROJECTS="lld;clang" \
    -DLLVM_TARGETS_TO_BUILD="X86;AArch64;WebAssembly" \
    -DLLVM_DEFAULT_TARGET_TRIPLE="$ARCH-linux-musl" \
    -DCMAKE_CXX_COMPILER_LAUNCHER=ccache \
    -DCMAKE_C_COMPILER_LAUNCHER=ccache \
    -DCMAKE_INSTALL_PREFIX=$PREFIX \
    -DLLVM_BUILD_DOCS=OFF \
    -DLLVM_INSTALL_TOOLCHAIN_ONLY=ON \
    -DCLANG_DEFAULT_RTLIB="compiler-rt" \
    -DCLANG_DEFAULT_CXX_STDLIB="libc++" \
    -DCLANG_DEFAULT_UNWINDLIB="libunwind" \
    -DCLANG_DEFAULT_LINKER="lld" \
    -DCLANG_DEFAULT_OBJCOPY="llvm-objcopy" \
    -DDEFAULT_SYSROOT=../sysroot

cd build-llvm-$ARCH
ninja
ninja install
cd ..

mkdir -p $PREFIX/lfi-bin
mkdir -p $PREFIX/lfi-clang
cd $PREFIX/lfi-bin
ln -sf ../bin/clang $ARCH-linux-musl-clang
ln -sf ../bin/clang++ $ARCH-linux-musl-clang++
cd $PREFIX/lfi-clang
ln -sf ../bin/clang $ARCH-linux-musl-clang
ln -sf ../bin/clang++ $ARCH-linux-musl-clang++
