在 Ubuntu 下安装和使用 EDK2，通常是为了开发 UEFI 应用或构建 OVMF 固件。核心流程是：**安装依赖 → 获取源码 → 编译基础工具 → 配置环境 → 编译目标**。虽然网上不少教程基于旧版 SVN，但目前推荐直接使用 Git 从官方仓库获取最新代码。

### 1. 安装依赖包
首先更新软件源，并安装编译所需的工具链和库。注意，EDK2 构建依赖 `nasm`、`iasl`、`uuid-dev` 以及 Python 环境。

```bash
sudo apt update
sudo apt install build-essential uuid-dev iasl nasm git python-is-python3
```

### 2. 获取 EDK2 源码
官方推荐使用 `--recurse-submodules` 参数一次性拉取主仓库及所有必要的子模块，否则后续编译可能因缺少组件而失败。

```bash
mkdir -p ~/src && cd ~/src
git clone --recurse-submodules https://github.com/tianocore/edk2.git
cd edk2
```
*如果克隆时未加参数，也可进入目录后手动执行 `git submodule update --init` 补救。*

### 3. 编译基础工具 (BaseTools)
EDK2 的构建系统依赖于 `BaseTools` 目录下的内部工具，必须先编译它们。

```bash
make -C BaseTools
```

### 4. 初始化构建环境
每次打开新终端进行开发时，都需要运行 `edksetup.sh` 脚本。它会设置 `WORKSPACE`、`EDK_TOOLS_PATH` 等环境变量，并生成配置文件。

```bash
export EDK_TOOLS_PATH=$PWD/BaseTools
source edksetup.sh BaseTools
```

### 5. 配置与编译目标
环境就绪后，需要修改 `Conf/target.txt` 来指定要编译的平台、架构和工具链。如果你只是想验证环境是否正常，可以编译 `MdeModulePkg`（包含 HelloWorld 示例）。

**编辑配置文件**：
```bash
nano Conf/target.txt
```
找到并修改以下关键行（其余保持默认或按需调整）：
```ini
ACTIVE_PLATFORM = MdeModulePkg/MdeModulePkg.dsc
TARGET_ARCH     = X64
TOOL_CHAIN_TAG  = GCC5
```

**执行编译**：
```bash
build
```
编译成功后，生成的 `.efi` 文件（如 `HelloWorld.efi`）通常位于 `Build/MdeModule/DEBUG_GCC5/X64/` 目录下。

### 6. 进阶使用：构建 OVMF 并在 QEMU 中运行
如果你需要构建一个完整的 UEFI 固件来启动虚拟机，可以编译 OVMF。

1.  **修改平台**：将 `Conf/target.txt` 中的 `ACTIVE_PLATFORM` 改为 `OvmfPkg/OvmfPkgX64.dsc`，然后执行 `build`。
2.  **准备运行**：安装 QEMU 后，找到生成的固件文件（通常为 `Build/OvmfX64/DEBUG_GCC5/FV/OVMF.fd`），将其作为 BIOS 参数传递给 QEMU 即可启动 UEFI Shell。

如果你打算开发具体的 UEFI 应用程序（而不仅仅是编译现成包），通常还需要在平台对应的 `.dsc` 文件中注册你的 `.inf` 文件，这样 `build` 命令才会编译你的代码。
