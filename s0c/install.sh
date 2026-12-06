#!/bin/sh
set -eu

# With curl | sh, the shell reads up to the closing brace before installing.
{
    version=v0.0.3
    platform=$(uname -sm)
    case "$platform" in
        'Linux x86_64'|'Linux amd64') arch=amd64 ;;
        'Linux aarch64'|'Linux arm64') arch=arm64 ;;
        *)
            echo "Unsupported platform: $platform (expected Linux amd64 or arm64)" >&2
            exit 1
            ;;
    esac

    asset="s0c-$version-linux-$arch"
    url="https://github.com/sb0rka/sb0rka/releases/download/apps/s0c/$version/$asset"
    bin_dir="$HOME/.local/bin"
    mkdir -p "$bin_dir"
    tmp_dir=$(mktemp -d "$bin_dir/.s0c.XXXXXXXX")
    trap 'rm -rf -- "$tmp_dir"' EXIT
    cd "$tmp_dir"

    curl -fsSLO --retry 2 "$url"
    curl -fsSLO --retry 2 "$url.sha256"
    sha256sum -c "$asset.sha256"
    chmod 755 "$asset"
    mv -fT "$asset" "$bin_dir/s0c"
    echo "Installed s0c $version to $bin_dir/s0c"

    if [ "$(command -v s0c)" != "$bin_dir/s0c" ]; then
        echo 'Add this line to ~/.bashrc and run it in your current shell:'
        echo '  export PATH="$HOME/.local/bin:$PATH"'
    fi
    echo 'Run s0c --help to see available commands.'
}
