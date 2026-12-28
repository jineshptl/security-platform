#!/usr/bin/env bash
# installs syft, grype and betterleaks on a Linux runner
set -euo pipefail

# owner, tool, version, platform, checksum
install_tool() {
  file="$2_$3_$4.tar.gz"
  curl -sSfLO "https://github.com/$1/$2/releases/download/v$3/$file"
  echo "$5  $file" | sha256sum --check
  sudo tar -xzf "$file" -C /usr/local/bin "$2"
  rm "$file"
}

install_tool anchore syft 1.58.0 linux_amd64 8bf6b1b9f1cd0b9eaca595f8f4b45f5d2815850a5b0f78d31fac0023772d24e8
install_tool anchore grype 0.124.0 linux_amd64 eac3d7bfde660dcf286c32da3e470e1dd957fe5fe31bf4b32967587b35fb28fe
install_tool betterleaks betterleaks 2.0.3 linux_x64 08300905d9c526a19712779ba05084a734ed9fdcc633da72a8ec4a708a6ba2ac
