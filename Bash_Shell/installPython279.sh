#!/usr/bin/env bash

# This will install python2.7.9
# It can be called as "py2" to avoid name conflicts since most distros will use "python" for python3 already

set -euo pipefail

PREFIX=/opt/python2.7.9
SSL_PREFIX="$PREFIX/openssl"
PY_URL=https://www.python.org/ftp/python/2.7.9/Python-2.7.9.tgz
SSL_URL=https://www.openssl.org/source/old/1.0.2/openssl-1.0.2u.tar.gz
OLD_C_FLAGS="-std=gnu99 -Wno-error=implicit-function-declaration -Wno-error=incompatible-pointer-types -Wno-error=int-conversion"

if [ -e "$PREFIX" ]; then
    echo "$PREFIX already exists" >&2
    exit 1
fi

. /etc/os-release
case " $ID ${ID_LIKE:-} " in
    *" arch "*)
        sudo pacman -S --needed --noconfirm base-devel bzip2 sqlite readline ncurses gdbm libffi ca-certificates
        CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt
        ;;
    *" debian "*)
        sudo apt-get update -y
        sudo apt-get install -y build-essential zlib1g-dev libbz2-dev libsqlite3-dev libreadline-dev libncurses-dev libgdbm-dev libffi-dev ca-certificates curl
        CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt
        ;;
    *" rhel "*)
        sudo dnf install -y dnf-plugins-core
        sudo dnf config-manager --set-enabled crb
        sudo dnf install -y gcc make perl zlib-devel bzip2-devel sqlite-devel readline-devel ncurses-devel gdbm-devel libffi-devel ca-certificates curl
        CA_BUNDLE=/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem
        ;;
    *" fedora "*)
        sudo dnf install -y gcc make perl zlib-devel bzip2-devel sqlite-devel readline-devel ncurses-devel gdbm-devel libffi-devel ca-certificates curl
        CA_BUNDLE=/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem
        ;;
    *)
        echo "Unsupported distribution: $ID" >&2
        exit 1
        ;;
esac

if [ ! -f "$CA_BUNDLE" ]; then
    echo "CA bundle not found: $CA_BUNDLE" >&2
    exit 1
fi

BUILD_DIR=$(mktemp -d)
cd "$BUILD_DIR"
curl -fLO "$SSL_URL"
curl -fLO "$PY_URL"

tar xzf openssl-1.0.2u.tar.gz
cd openssl-1.0.2u
./config --prefix="$SSL_PREFIX" --openssldir="$SSL_PREFIX/ssl" no-shared -fPIC $OLD_C_FLAGS
make
sudo make install_sw
cd ..

sudo ln -s "$CA_BUNDLE" "$SSL_PREFIX/ssl/cert.pem"

tar xzf Python-2.7.9.tgz
cd Python-2.7.9
sed -i 's/\bsinpi\b/m_sinpi/g' Modules/mathmodule.c
./configure --prefix="$PREFIX" --with-ensurepip=install \
    CFLAGS="$OLD_C_FLAGS" \
    CPPFLAGS="-I$SSL_PREFIX/include" \
    LDFLAGS="-L$SSL_PREFIX/lib"
make -j"$(nproc)"
sudo make install
sudo ln -s "$PREFIX/bin/python2.7" /usr/local/bin/py2