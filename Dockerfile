# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: © 2026 m-creations GmbH
#
# SBCL from apt.m-creations.net and qlot from its release archive.
FROM debian:trixie-slim
ARG SBCL_VERSION
ARG QLOT_VERSION
LABEL org.opencontainers.image.source=https://github.com/m-creations/sbcl-debian \
      org.opencontainers.image.description="SBCL ${SBCL_VERSION} and qlot ${QLOT_VERSION} on Debian trixie"
# the apt source stays configured, so that derived images can install
# the C libraries of the same repository
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git libssl3t64 make \
 && curl -fsSL --create-dirs -o /etc/apt/keyrings/m-creations.gpg \
      https://apt.m-creations.net/m-creations.gpg \
 && printf 'Types: deb\nURIs: https://apt.m-creations.net\nSuites: trixie\nComponents: main\nSigned-By: /etc/apt/keyrings/m-creations.gpg\n' \
      > /etc/apt/sources.list.d/m-creations.sources \
 && apt-get update \
 && apt-get install -y --no-install-recommends sbcl \
 && dpkg-query -W -f '${Version}\n' sbcl | grep "^2:${SBCL_VERSION}-" \
 && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://github.com/fukamachi/qlot/releases/download/${QLOT_VERSION}/qlot-${QLOT_VERSION}.tar.gz \
      | tar xz -C /usr/local/lib \
 && /usr/local/lib/qlot/scripts/setup.sh \
 && /usr/local/lib/qlot/scripts/install.sh \

