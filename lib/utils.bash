#!/usr/bin/env bash
set -euo pipefail

GH_REPO="https://github.com/spqw/alt-tab-alpha"
TOOL_NAME="alt-tab-alpha"

fail() {
  echo -e "asdf-${TOOL_NAME}: $*" >&2
  exit 1
}

sort_versions() {
  sed 'h; s/[+-]/\x00/g; s/[^[:digit:][:space:]\x00]//g; s/^\s//; G; s/\n/ /' |
    sort -t. -k 1,1n -k 2,2n -k 3,3n -k 4,4n |
    awk '{print $2}'
}

list_github_tags() {
  git ls-remote --tags --refs "${GH_REPO}" |
    grep -o 'refs/tags/.*' |
    cut -d/ -f3- |
    sed 's/^v//'
}

list_all_versions() {
  list_github_tags
}

download_release() {
  local version="$1"
  local filename="$2"
  local url="${GH_REPO}/archive/refs/tags/v${version}.tar.gz"

  echo "* Downloading ${TOOL_NAME} release ${version}..."

  local curl_opts=(-fsSL)
  if [ -n "${GITHUB_API_TOKEN:-}" ]; then
    curl_opts+=(-H "Authorization: token ${GITHUB_API_TOKEN}")
  fi

  curl "${curl_opts[@]}" -o "${filename}" "${url}" || fail "Could not download ${url}"
}
