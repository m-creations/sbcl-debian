#!/bin/bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: © 2026 m-creations GmbH
#
# prepare-source.sh OUT
# Takes Debian's packaging of SBCL at the commit named in PACKAGING,
# imports the upstream release named in UPSTREAM and stamps the version
# 2:<upstream>-0mc1. OUT is then a source tree that dpkg-buildpackage -b
# builds. Meant for a fresh container, run as root.
set -euo pipefail

here=$(dirname "$(readlink -f "$0")")/..
out=$(readlink -f "${1:?output directory}")
version=$(cat "$here/UPSTREAM")
packaging=$(cat "$here/PACKAGING")
work=$(mktemp -d)

apt-get update -q >/dev/null
# procps: the test suite runs ps(1), which is no declared build dependency
DEBIAN_FRONTEND=noninteractive apt-get install -yq --no-install-recommends \
  ca-certificates curl git devscripts bzip2 xz-utils procps >/dev/null

git clone -q --single-branch --branch master \
  https://salsa.debian.org/common-lisp-team/sbcl.git "$work/sbcl"
git -C "$work/sbcl" checkout -q "$packaging"
curl -fsSL -o "$work/sbcl_${version}.orig.tar.bz2" \
  "https://downloads.sourceforge.net/project/sbcl/sbcl/${version}/sbcl-${version}-source.tar.bz2"

cd "$work/sbcl"
uupdate --no-symlink -v "$version" "../sbcl_${version}.orig.tar.bz2"
cd "../sbcl-${version}"
# Stage 1 goes beside the source tree: make.sh of SBCL walks the whole tree
# (canonicalize-whitespace), and Debian's rules make stage1 unreadable
sed -i 's#stage1#../stage1#g' debian/rules
# Ubuntu links with LTO by default, which loses the assembly symbols of the
# runtime (call_into_lisp)
sed -i '1a export DEB_BUILD_MAINT_OPTIONS += optimize=-lto' debian/rules
DEBEMAIL=${DEBEMAIL:-information@m-creations.com} \
DEBFULLNAME=${DEBFULLNAME:-m-creations GmbH} \
  dch -b -v "2:${version}-0mc1" --distribution UNRELEASED --force-distribution \
    "New upstream release ${version}."

rm -rf "$out"
cp -a "$work/sbcl-${version}" "$out"
rm -rf "$out/.git"
echo "2:${version}-0mc1"
