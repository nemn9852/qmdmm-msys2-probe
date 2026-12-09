#!/usr/bin/env bash
#
# Stage A's pack half for the MSYS2 ucrt64 line: hand makepkg-mingw a tree it
# can build and collect what it produces. Mirrors packaging/arch in shape --
# the recipe is the build description and the tarball comes from the checkout
# this run made, so the package carries the ref the run was handed rather than
# whatever a branch happened to point at.
#
# makepkg-mingw, not makepkg: the recipe is a mingw one, and the plain script
# would look for a native toolchain that is not being used here. --nodeps
# because setup-msys2 installed every dependency before this ran; makepkg
# must not try to install anything itself.
set -euxo pipefail

pkgver=$(sed -n 's/^pkgver=\(.*\)$/\1/p' packaging/msys2/PKGBUILD)
echo "pkgver: $pkgver"

mkdir -p msys2-build
cp packaging/msys2/PKGBUILD msys2-build/
# The prefix is what the recipe's own `cd "$srcdir/$_realname-$pkgver"` finds.
# Absolute output path on purpose: -C would make it relative to qmdmm-src.
git -C qmdmm-src archive --format=tar.gz \
  --prefix="qmdmm-${pkgver}/" HEAD \
  -o "$PWD/msys2-build/qmdmm-${pkgver}.tar.gz"

command -v makepkg-mingw

# MINGW_ARCH narrows the run to the one architecture this line is about; the
# recipe declares it as well, and the two saying the same thing is what makes
# the shell the job was started in irrelevant.
[ -f msys2-build/PKGBUILD ]
( cd msys2-build && MINGW_ARCH=ucrt64 makepkg-mingw -f --nodeps --noconfirm )

mkdir -p out
cp -v msys2-build/*.pkg.tar.zst out/
ls -l out

# Read the package back rather than trusting the filename: the member list
# says what actually went in and the metadata says the name the repository
# would index it under. Neither may fail the run - they are here to be read,
# not to gate anything, and pacman -Qip reads the archive alone so a failure
# would mean the shell lost pacman, not that the package is wrong.
for f in out/*.pkg.tar.zst; do
  echo "== members of $f =="
  bsdtar -tvf "$f"
  echo "== metadata of $f =="
  pacman -Qip "$f" || echo "WARN: pacman -Qip could not read $f"
done
