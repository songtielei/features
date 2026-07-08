#!/usr/bin/env bash
set -euxo pipefail

export DEBIAN_FRONTEND=noninteractive
export PATH=/usr/local/bin:$PATH

PYTHON_VERSION="${PYTHON_VERSION:-3.14.6}"
PYTHON_SHA256="${PYTHON_SHA256:-143b1dddefaec3bd2e21e3b839b34a2b7fb9842272883c576420d605e9f30c63}"

# runtime dependencies
apt-get update
apt-get install -y --no-install-recommends \
    libbluetooth-dev \
    tk-dev \
    uuid-dev

savedAptMark="$(apt-mark showmanual)"

apt-get install -y --no-install-recommends \
    libzstd-dev \
    wget

wget -O python.tar.xz "https://mirrors.tuna.tsinghua.edu.cn/python/${PYTHON_VERSION%%[a-z]*}/Python-$PYTHON_VERSION.tar.xz"
echo "$PYTHON_SHA256 *python.tar.xz" | sha256sum -c -
mkdir -p /usr/src/python
tar --extract --directory /usr/src/python --strip-components=1 --file python.tar.xz
rm python.tar.xz

cd /usr/src/python
gnuArch="$(dpkg-architecture --query DEB_BUILD_GNU_TYPE)"
./configure \
    --build="$gnuArch" \
    --enable-loadable-sqlite-extensions \
    # --enable-optimizations \
    --enable-option-checking=fatal \
    --enable-shared \
    # $(test "${gnuArch%%-*}" != 'riscv64' && echo '--with-lto') \
    --with-ensurepip

nproc="$(nproc)"
EXTRA_CFLAGS="$(dpkg-buildflags --get CFLAGS)"
LDFLAGS="$(dpkg-buildflags --get LDFLAGS)"
arch="$(dpkg --print-architecture)"
arch="${arch##*-}"
case "$arch" in
    amd64|arm64)
        EXTRA_CFLAGS="${EXTRA_CFLAGS:-} -fno-omit-frame-pointer -mno-omit-leaf-frame-pointer"
        ;;
    i386)
        ;;
    *)
        EXTRA_CFLAGS="${EXTRA_CFLAGS:-} -fno-omit-frame-pointer"
        ;;
esac

make -j "$nproc" \
    "EXTRA_CFLAGS=${EXTRA_CFLAGS:-}" \
    "LDFLAGS=${LDFLAGS:-}"

# prevent accidental usage of a system installed libpython of the same version
rm python
make -j "$nproc" \
    "EXTRA_CFLAGS=${EXTRA_CFLAGS:-}" \
    "LDFLAGS=${LDFLAGS:-} -Wl,-rpath='\$\$ORIGIN/../lib'" \
    python
make install

# enable GDB to load debugging data
bin="$(readlink -ve /usr/local/bin/python3)"
dir="$(dirname "$bin")"
mkdir -p "/usr/share/gdb/auto-load/$dir"
cp -vL Tools/gdb/libpython.py "/usr/share/gdb/auto-load/$bin-gdb.py"

cd /
rm -rf /usr/src/python

find /usr/local -depth \
    \( \
        \( -type d -a \( -name test -o -name tests -o -name idle_test \) \) \
        -o \( -type f -a \( -name '*.pyc' -o -name '*.pyo' -o -name 'libpython*.a' \) \) \
    \) -exec rm -rf '{}' +

ldconfig

apt-mark auto '.*' > /dev/null
apt-mark manual $savedAptMark
find /usr/local -type f -executable -not \( -name '*tkinter*' \) -exec ldd '{}' ';' \
    | awk '/=>/ { so = $(NF-1); if (index(so, "/usr/local/") == 1) { next }; gsub("^/(usr/)?", "", so); printf "*%s\n", so }' \
    | sort -u \
    | xargs -rt dpkg-query --search \
    | awk 'sub(":$", "", $1) { print $1 }' \
    | sort -u \
    | xargs -r apt-mark manual
apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false
rm -rf /var/lib/apt/lists/*

export PYTHONDONTWRITEBYTECODE=1
python3 --version
pip3 --version

for src in idle3 pip3 pydoc3 python3 python3-config; do
    dst="$(echo "$src" | tr -d 3)"
    [ -s "/usr/local/bin/$src" ]
    [ ! -e "/usr/local/bin/$dst" ]
    ln -svT "$src" "/usr/local/bin/$dst"
done
