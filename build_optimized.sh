#!/bin/bash
set -e

# Emacs Build Script for CachyOS (Optimized for Intel i9-9880H)

# Compiler Flags
# -march=native: Use instruction set for this specific CPU (AVX2, etc.)
# -O3: Aggressive optimization
# -pipe: Faster compilation
# -fomit-frame-pointer: Performance gain
export CFLAGS="-O3 -march=native -pipe -fomit-frame-pointer"
export CXXFLAGS="-O3 -march=native -pipe -fomit-frame-pointer"

# Configure
# --with-native-compilation=aot: Compile all Lisp files to native code ahead of time.
# --enable-link-time-optimization: Enable LTO for core Emacs binary.
# --with-pgtk: Pure GTK for Wayland (Standard on CachyOS).
# --with-tree-sitter: Better syntax highlighting.

echo "Configuring Emacs..."
./configure \
  --with-native-compilation=aot \
  --enable-link-time-optimization \
  --with-pgtk \
  --with-tree-sitter \
  --with-imagemagick \
  --with-gnutls \
  --with-mailutils \
  --with-modules \
  --with-harfbuzz \
  --with-cairo \
  --with-compress-install

# Build
echo "Building Emacs with $(nproc) threads..."
make -j$(nproc) NATIVE_FULL_AOT=1

echo "Build complete!"
echo "You can now run 'sudo make install' to install Emacs optimized for your system."
