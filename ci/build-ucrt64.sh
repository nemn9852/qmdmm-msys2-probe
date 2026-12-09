#!/usr/bin/env bash
#
# Stage A's build half for the MSYS2 ucrt64 line, reduced to what a rehearsal
# needs: fetch QMdmm at the requested ref and build it with the ucrt64
# toolchain. No tests here - ctest is off by the same switch the packaging
# lines use for stage A, and this script asserts only that the tree compiles.
#
# The ref defaults to a full sha rather than a branch: a rehearsal has to be
# able to say which tree it proved, and "main" does not.
set -euxo pipefail

QMDMM_REPO=${QMDMM_REPO:-https://github.com/QMdmm/QMdmm}
QMDMM_REF=${QMDMM_REF:-0db69a749ac4514c5861c086c321e3442de21ec1}

git init qmdmm-src
git -C qmdmm-src remote add origin "$QMDMM_REPO"
git -C qmdmm-src fetch --depth 1 origin "$QMDMM_REF"
git -C qmdmm-src checkout --detach FETCH_HEAD
echo "QMdmm HEAD: $(git -C qmdmm-src log --oneline -1)"

# Same dials the other lines hand to CMake, with the macOS bundle off (there is
# no bundle here) and the tests off (this stage builds, it does not verify).
cmake -B build -S qmdmm-src -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_TESTING=OFF \
  -DQMDMM_MACOS_APP_BUNDLE=OFF

cmake --build build

echo "--- what was built ---"
find build -name '*.exe' -o -name '*.dll' | sort
