<!--
SPDX-FileCopyrightText: © 2026 m-creations GmbH
SPDX-License-Identifier: MIT
-->

# SBCL packaging

Debian and Ubuntu packages of [Steel Bank Common Lisp](https://www.sbcl.org/)
(SBCL), newer than the distributions ship, built from Debian's
packaging (https://salsa.debian.org/common-lisp-team/sbcl) with the
plain upstream release and published in the apt repository of
m-creations (https://github.com/m-creations/apt): suites `bookworm`,
`trixie`, `noble` and `resolute`, amd64 and arm64.

- `UPSTREAM` names the SBCL release, `PACKAGING` the commit of Debian's
  packaging. A change of either is a commit of this repository.
- `scripts/prepare-source.sh OUT` imports the release into the
  packaging (`uupdate`) and stamps the version `2:<release>-0mc1`; the
  `-0mc1` revision sorts below Debian's own `-1`, so a machine that
  later switches to Debian's packages upgrades cleanly.
- The workflow builds the packages with SBCL's full test suite on every
  push and, on a tag, attaches them to the release.
- A daily workflow opens an issue when SBCL has released a newer
  version than `UPSTREAM`, or qlot one newer than `QLOT`.

One change to Debian's packaging: stage 1 of the build goes beside the
source tree (`../stage1` in `debian/rules`). Since stage 2 walks the
whole tree (`tools-for-build/canonicalize-whitespace.lisp`), the
unreadable `stage1` that Debian's rules leave inside it stops the build.
And link-time optimisation is switched off (`optimize=-lto`): Ubuntu
enables it by default, and it loses the symbols that the runtime of
SBCL defines in assembly.

When Debian's patches no longer apply to a newer release, the build
fails at `uupdate`; the patch is then rebased or dropped by hand. SBCL
2.6.11 does not build with Debian's rules: its list of known features
lacks `:sb-linkable-runtime`, which the rules enable (fixed upstream
after 2.6.11).

## Image

`ghcr.io/m-creations/sbcl:<UPSTREAM>-<QLOT>` (for example
`2.6.10-1.8.7`) is Debian trixie with the `sbcl` package of the apt
repository and [qlot](https://github.com/fukamachi/qlot) from its
release archive, at the version in `QLOT`; amd64 only. The alias
`ghcr.io/m-creations/sbcl:<UPSTREAM>` (`2.6.10`) points to the image
with the newest qlot for that SBCL release, `latest` to the image
pushed last. The apt
source stays configured, so a derived image installs further packages
of the repository with `apt-get install`.

The workflow `image.yml` builds and tests the image on every push and
daily. It pushes from `main` only a tag that does not exist yet, and
only once the apt repository serves the release in `UPSTREAM`: after
a release is tagged here, the daily run that follows the apt
repository's publication pushes the new image. Raising `QLOT` and
pushing to `main` publishes a new image right away.

## Licence

The scripts and workflows are published under the MIT licence; see
`LICENSES/MIT.txt`. SBCL and Debian's packaging carry their own
licences, listed in the `debian/copyright` of the packaging.
