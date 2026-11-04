# ============================================================
# 1. 更新 APT 并安装开发工具（对应第一个 apt task）
# ============================================================
sudo apt-get update

# 先检查哪些包可以升级到最新（state: latest 相当于全部升级）
sudo apt-get install --only-upgrade -y \
  build-essential \
  llvm-14-dev \
  lld-14 \
  clang-14 \
  nasm \
  acpica-tools \
  uuid-dev \
  qemu-system-x86 \
  qemu-utils \
  xauth \
  unzip \
  python3-distutils \
  ca-certificates

# 注意：如果上面有包尚未安装，需要先 install 一次。更稳妥做法：
sudo apt-get install -y --no-install-recommends \
  build-essential \
  llvm-14-dev \
  lld-14 \
  clang-14 \
  nasm \
  acpica-tools \
  uuid-dev \
  qemu-system-x86 \
  qemu-utils \
  xauth \
  unzip \
  python3-distutils \
  ca-certificates

# 再统一升级到最新版本
sudo apt-get install --only-upgrade -y \
  build-essential llvm-14-dev lld-14 clang-14 nasm acpica-tools \
  uuid-dev qemu-system-x86 qemu-utils xauth unzip python3-distutils ca-certificates

# ============================================================
# 2. 检查 qemu-system-gui 是否存在，存在则安装/升级
# ============================================================
if dpkg-query --show qemu-system-gui >/dev/null 2>&1; then
    sudo apt-get install -y --no-install-recommends qemu-system-gui
    sudo apt-get install --only-upgrade -y qemu-system-gui
fi

# ============================================================
# 3. 将 LLVM 14 设为默认（update-alternatives）
# ============================================================
for item in \
  llvm-PerfectShuffle llvm-ar llvm-as llvm-bcanalyzer llvm-cat \
  llvm-cfi-verify llvm-config llvm-cov llvm-c-test llvm-cvtres \
  llvm-cxxdump llvm-cxxfilt llvm-diff llvm-dis llvm-dlltool \
  llvm-dwarfdump llvm-dwp llvm-exegesis llvm-extract llvm-lib \
  llvm-link llvm-lto llvm-lto2 llvm-mc llvm-mca llvm-modextract \
  llvm-mt llvm-nm llvm-objcopy llvm-objdump llvm-opt-report \
  llvm-pdbutil llvm-profdata llvm-ranlib llvm-rc llvm-readelf \
  llvm-readobj llvm-rtdyld llvm-size llvm-split llvm-stress \
  llvm-strings llvm-strip llvm-symbolizer llvm-tblgen llvm-undname \
  llvm-xray ld.lld lld-link clang clang++ clang-cpp; do
    if [ -e "/usr/bin/${item}-14" ]; then
        sudo update-alternatives --install "/usr/bin/${item}" "${item}" "/usr/bin/${item}-14" 100
    else
        echo "跳过（不存在 /usr/bin/${item}-14）: ${item}"
    fi
done

# ============================================================
# 4. 克隆 EDK II 仓库（指定 edk2-stable202208 tag）
# ============================================================
# https://gitee.com/mirrors/edk2.git
git clone --branch edk2-stable202208 --depth 1 \
  https://github.com/tianocore/edk2.git "$HOME/edk2"
old_pwd="$PWD"
cd "$HOME/edk2"
git submodule update --init --recursive
cd $old_pwd

# ============================================================
# 5. 编译 EDK II BaseTools
# ============================================================
make -C "$HOME/edk2/BaseTools/Source/C"

# ============================================================
# 6. 下载标准库并解压到 ~/osbook/devenv
# ============================================================
mkdir -p "$HOME/osbook/devenv"
wget -O /tmp/x86_64-elf.tar.gz \
  https://github.com/uchan-nos/mikanos-build/releases/download/v2.0/x86_64-elf.tar.gz
tar -xzf /tmp/x86_64-elf.tar.gz -C "$HOME/osbook/devenv"
rm -f /tmp/x86_64-elf.tar.gz

