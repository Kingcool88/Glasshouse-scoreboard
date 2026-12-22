#!/bin/sh
# Builds dist/com.tvweb.addon.scoreboard_<version>_all.ipk with LG's packager
# (npm i -g @webos-tools/cli) and prints its SHA-256 for the catalog.
set -e
cd "$(dirname "$0")/.."
rm -rf dist
ares-package app -o dist >&2
cd dist && sha256sum ./*.ipk
