#!/usr/bin/env bash
# installs syft and grype on a Linux runner
set -euo pipefail

install_tool() {
  file="$1_$2_linux_amd64.tar.gz"
  curl -sSfLO "https://github.com/anchore/$1/releases/download/v$2/$file"
  echo "$3  $file" | sha256sum --check
  sudo tar -xzf "$file" -C /usr/local/bin "$1"
  rm "$file"
}

install_tool syft 1.58.0 8bf6b1b9f1cd0b9eaca595f8f4b45f5d2815850a5b0f78d31fac0023772d24e8
install_tool grype 0.124.0 eac3d7bfde660dcf286c32da3e470e1dd957fe5fe31bf4b32967587b35fb28fe
