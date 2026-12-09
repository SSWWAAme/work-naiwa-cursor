#!/bin/sh
set -eu
[ "$(uname -s)" = Darwin ] || { echo '需要 macOS'; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
archive=${1:-"$tmp/Mac.zip"}
if [ "$#" -eq 0 ]; then
    /usr/bin/curl -fL --retry 3 --proto '=https' 'https://github.com/SSWWAAme/work-naiwa-cursor/releases/download/v1.1.0/Work-Naiwa-Cursor-macOS.zip' -o "$archive"
fi
actual=$(/usr/bin/shasum -a 256 "$archive" | awk '{print $1}')
[ "$actual" = '11d6dd7d90a624d12bf2365de3d0e91743f4b712d7440b448c82e7efc4c6ab84' ] || { echo '下载文件未通过 SHA-256 校验'; exit 1; }
/usr/bin/ditto -x -k "$archive" "$tmp/files"
/bin/sh "$tmp/files/Mac（需要全部下载本文件夹）/install-macos.command"
