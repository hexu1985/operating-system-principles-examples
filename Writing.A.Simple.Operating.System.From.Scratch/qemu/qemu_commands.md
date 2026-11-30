QEMU 的命令行选项很多，但日常使用会集中在几个核心场景。下面整理了从**启动虚拟机、管理磁盘、配置网络，到使用监控器**的常用命令和操作。

---

### 🖥️ 启动虚拟机：最常用的 `qemu-system-x86_64` 参数

这是最核心的命令，一个典型的、使用 KVM 加速和 VirtIO 磁盘的启动命令结构如下：

```bash
qemu-system-x86_64 \
  -accel kvm \                    # 或 -enable-kvm，启用 KVM 加速
  -machine q35 \                  # 现代芯片组，兼容性好
  -cpu host \                     # 将物理 CPU 特性暴露给虚拟机，性能最佳
  -smp 4 \                        # 分配 4 个 vCPU
  -m 4096 \                       # 分配 4096 MiB（4 GiB）内存
  -drive file=vmdisk.qcow2,if=virtio \ # 使用 virtio 接口挂载磁盘，性能好
  -nic user                       # 使用最简单的用户模式网络
```

**其他高频启动参数**：
- **从 ISO 安装系统**：`-cdrom ubuntu.iso -boot d`，`-boot d` 表示从 CD-ROM 启动。
- **无图形界面（纯终端）**：`-nographic`，启动信息直接输出到当前终端。
- **指定 CPU 模型**：`-cpu max`（启用所有可用特性）或 `-cpu qemu64`（通用兼容模型）。
- **VNC 远程显示**：`-vnc :1`，然后使用 VNC 客户端连接 `主机IP:5901`。
- **磁盘快照模式**：`-snapshot`，所有写入在退出时丢弃，不修改原磁盘，适合测试。
- **直接启动 Linux 内核**（不经过 BIOS）：`-kernel vmlinuz -initrd initramfs.img -append "root=/dev/vda1 console=ttyS0"`。

---

### 💽 磁盘镜像管理：`qemu-img` 的核心操作

`qemu-img` 是离线管理磁盘镜像的工具，独立于虚拟机运行。

**创建与查看**
```bash
# 创建 qcow2 格式镜像（支持快照、压缩，推荐日常使用）
qemu-img create -f qcow2 disk.qcow2 20G

# 创建 raw 格式镜像（性能最好，但不支持快照等高级功能）
qemu-img create -f raw disk.raw 20G

# 查看镜像详细信息（格式、虚拟大小、实际占用等）
qemu-img info disk.qcow2
```

**格式转换与调整**
```bash
# 将 raw 转换为 qcow2（或其他格式）
qemu-img convert -f raw -O qcow2 disk.raw disk.qcow2

# 增加磁盘容量（+10G），注意扩容后通常还需要在虚拟机内扩展文件系统
qemu-img resize disk.qcow2 +10G
```
> **格式选择**：**qcow2** 功能最丰富（快照、压缩、加密、写时复制），是绝大多数场景的首选；**raw** 性能最优，但缺少高级功能。

---

### 🌐 网络配置：从简单到高性能

QEMU 网络配置分为**后端**（主机如何连接网络）和**前端**（虚拟机看到的网卡型号）。

**1. 用户模式 (User Mode)：最简单，无需配置**
虚拟机通过主机进行 NAT 上网，开箱即用。适合只需要虚拟机访问外网的场景。
```bash
# 基本用法，虚拟机可获得 10.0.2.x 地址
-nic user

# 端口转发：将主机的 2222 端口转发到虚拟机的 22 端口（SSH）
-nic user,hostfwd=tcp::2222-:22
```

**2. TAP 桥接模式：让虚拟机像局域网中的独立主机**
需要主机预先创建 TAP 设备和网桥，配置稍复杂，但虚拟机可获得与主机同网段的独立 IP，可被外部访问。
```bash
# 主机侧准备（需 root 权限）
sudo ip tuntap add tap0 mode tap user $USER
sudo ip link set tap0 up
sudo ip link add br0 type bridge
sudo ip link set tap0 master br0
sudo ip link set br0 up

# QEMU 启动时使用 tap 后端
-netdev tap,id=net0,ifname=tap0,script=no \
-device virtio-net-pci,netdev=net0
```

**3. 网卡（前端）模型选择**
`-device` 或 `-nic model=` 指定虚拟机看到的网卡型号。**`virtio-net-pci`** 是性能最好的半虚拟化网卡，是 Linux 虚拟机的首选；**`e1000`** 兼容性广，适合老旧的或 Windows 虚拟机。

**现代语法提示**：`-nic` 是 `-netdev` + `-device` 的快捷方式，对于简单场景更简洁。例如 `-nic user,model=virtio-net-pci` 等价于分别指定用户模式后端和 virtio 前端。

---

### 📸 快照管理：两种方式

快照用于保存虚拟机某一时刻的状态，方便回滚。

**方式一：`qemu-img` 离线快照（虚拟机必须关机）**
这是 qcow2 格式的内置快照功能，保存在镜像文件内部。
```bash
# 创建名为 boot_done 的快照
qemu-img snapshot -c boot_done disk.qcow2

# 列出所有快照
qemu-img snapshot -l disk.qcow2

# 回滚到指定快照
qemu-img snapshot -a boot_done disk.qcow2
```

**方式二：QEMU Monitor 在线快照（虚拟机运行中）**
通过 QEMU 监控器（见下文）执行，同样依赖 qcow2 格式。
```text
(qemu) savevm my_snapshot    # 创建快照
(qemu) loadvm my_snapshot    # 恢复到快照
(qemu) delvm my_snapshot     # 删除快照
(qemu) info snapshots        # 列出快照
```
> **注意**：如果使用 `libvirt/virsh` 管理，快照操作应通过 `virsh snapshot-create-as` 等命令进行，而非直接使用 QEMU 命令，以避免状态不一致。

---

### 🎛️ 与运行中的虚拟机交互：QEMU Monitor (HMP)

在启动 QEMU 时加上 `-monitor stdio`（或使用 `-nographic` 时默认可用 `Ctrl-a c` 切换），即可进入交互式监控器。

| 命令 | 作用 |
| :--- | :--- |
| `info status` | 查看虚拟机运行状态（running/paused） |
| `info cpus` / `info registers` | 查看 CPU 信息和寄存器 |
| `info block` | 查看块设备（磁盘）信息 |
| `info network` | 查看网络后端和前端信息 |
| `stop` / `cont` | 暂停 / 继续虚拟机 |
| `system_reset` | 重置虚拟机 |
| `system_powerdown` | 发送 ACPI 关机信号 |
| `quit` | 立即退出 QEMU 进程 |

监控器是调试和动态管理虚拟机的直接窗口。对于自动化管理，可以使用 **QMP (QEMU Machine Protocol)**，它是一个基于 JSON 的套接字接口，功能与 HMP 对应但更适合程序调用。

---

QEMU 命令的灵活性在于组合。日常使用中，`qemu-img` 管磁盘、`qemu-system-*` 带参数启动、监控器或 QMP 管运行时状态，构成了最核心的操作闭环。如果你对某个特定场景（如 PCI 直通、UEFI 启动或性能调优）有进一步兴趣，可以再具体探讨。
