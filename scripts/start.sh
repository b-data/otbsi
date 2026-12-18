#!/bin/bash
# Copyright (c) 2023 b-data GmbH.
# Distributed under the terms of the MIT License.

set -e

# Test if PREFIX location is whithin limits
if [[ ! "${PREFIX}" == "/usr/local" && ! "${PREFIX}" =~ ^"/opt" ]]; then
  echo "ERROR:  PREFIX set to '${PREFIX}'. Must either be '/usr/local' or within '/opt'."
  exit 1
fi

# Download and extract source code
curl -sSL https://www.orfeo-toolbox.org/packages/archives/OTB/OTB-${OTB_VERSION}.tar.gz \
  -o /tmp/OTB-${OTB_VERSION}.tar.gz
mkdir -p /tmp/OTB-${OTB_VERSION}
if [[ "${OTB_VERSION%%.*}" -lt "10" ]]; then
  tar xfz /tmp/OTB-${OTB_VERSION}.tar.gz --no-same-owner -C /tmp/OTB-${OTB_VERSION}
else
  tar xfz /tmp/OTB-${OTB_VERSION}.tar.gz --no-same-owner --strip-components=1 -C /tmp/OTB-${OTB_VERSION}
fi

. /etc/os-release

if echo $VERSION_CODENAME | grep -Eq "trixie|resolute"; then
  if [[ "${OTB_VERSION%%.*}" -ge "10" ]]; then
    apt-get -y install --no-install-recommends swig
  else
    # Install Swig 4.2.1 if OS is (Debian 13 or Ubuntu 26.04)
    # and OTB version < 10
    # https://github.com/numpy/numpy/issues/27578
    install-swig.sh
  fi
fi

# Use SuperBuild version of ITK if OTB version ≥ 10
if [[ "${OTB_VERSION%%.*}" -ge "10" ]]; then \
  install-itk.sh
fi
# Use SuperBuild version of ITK if OTB version < 10
# and OS is (Debian 13 or Ubuntu 24.04/26.04)
if [[ "${OTB_VERSION%%.*}" -lt "10" ]] \
  && echo $VERSION_CODENAME | grep -Eq "trixie|noble|resolute"; then \
  install-itk.sh
fi

# Install Shark if OTB version ≥ 9
if [[ "${OTB_VERSION%%.*}" -ge "9" ]]; then
  install-shark.sh
fi

# Install OTB
install-otb.sh
