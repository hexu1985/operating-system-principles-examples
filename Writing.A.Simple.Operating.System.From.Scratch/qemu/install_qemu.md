在 Ubuntu 上安装并验证 QEMU，核心步骤是：**先确认硬件虚拟化支持，再通过APT安装软件包，最后通过命令行指令和实际启动测试来验证**。

### 📦 安装步骤

**1. 检查硬件虚拟化支持**
QEMU 搭配 KVM 能发挥最佳性能，但这需要 CPU 支持虚拟化（Intel VT-x 或 AMD-V）。首先安装检查工具并运行：
```bash
sudo apt update
sudo apt install cpu-checker -y
kvm-ok
```
如果输出显示 **`KVM acceleration can be used`**，则表示你的系统支持 KVM 加速。如果提示不支持，QEMU 仍可以运行，但会使用纯软件模拟（TCG），速度会慢很多。

**2. 安装 QEMU 软件包**
安装最核心的 QEMU 系统模拟包。你可以根据需求选择安装：
*   **基础安装**：`sudo apt install qemu-system -y`。这会安装 QEMU 主程序，支持多种架构模拟。
*   **推荐安装（含 KVM 及管理工具）**：对于虚拟化场景，建议一并安装 KVM 加速模块和常用管理工具。
    ```bash
    sudo apt install qemu-system qemu-kvm libvirt-daemon-system virtinst bridge-utils -y
    ```
    - `qemu-kvm`：提供内核级虚拟化加速。
    - `libvirt-daemon-system` 与 `bridge-utils`：便于后续使用 `virt-manager` 等工具进行图形化管理。

### ✅ 验证 QEMU 是否正常工作

安装完成后，可以通过以下几个层级来验证。

**1. 检查版本信息（基础验证）**
运行以下命令，如果能正常打印出版本号，说明 QEMU 主程序已成功安装并可在命令行中调用。
```bash
qemu-system-x86_64 --version
```
你也可以用 `qemu-img -V` 来检查磁盘镜像工具的版本。

**2. 检查已安装的软件包（辅助验证）**
通过 `dpkg` 确认相关包确实已安装在系统中。
```bash
dpkg -l | grep qemu
```

**3. 实际启动测试（核心验证）**
这是最能证明 QEMU 能“正常启动”的一步。即使没有系统镜像，QEMU 在启动后会进入内置的 **SeaBIOS** 并尝试寻找启动介质，这本身就证明了模拟器在工作。

**无图形界面测试（推荐）**
使用 `-nographic` 参数在终端中启动一个无图形界面的最小化虚拟机，分配 512MB 内存。这是一个快速且可靠的验证方法。
```bash
qemu-system-x86_64 -m 512 -nographic
```
**预期现象**：终端会显示 **SeaBIOS** 的启动信息，随后提示“No bootable device”（找不到可启动设备）。这说明 QEMU 已成功初始化并执行了客户机的 BIOS 代码。你可以按 **`Ctrl + a`，然后按 `x`** 来退出这个无界面 QEMU 会话。

**带 KVM 加速的启动测试**
如果你在第一步中确认 KVM 可用，可以加上 `-enable-kvm` 参数来测试硬件加速是否工作正常。
```bash
qemu-system-x86_64 -enable-kvm -m 512 -nographic
```
如果 KVM 配置有问题，这个命令会报错。能成功看到 SeaBIOS 信息，就说明 KVM 加速也已就绪。

**4. （可选）检查 KVM 设备权限**
即使 `kvm-ok` 检查通过，普通用户也可能因权限不足而无法使用 KVM。可以检查 `/dev/kvm` 设备是否存在以及当前用户是否有权限访问。
```bash
ls -l /dev/kvm
```
如果普通用户运行 QEMU 时遇到权限错误，需要将用户加入 `kvm` 组：`sudo usermod -aG kvm $USER`，然后**注销并重新登录**以使组权限生效。
