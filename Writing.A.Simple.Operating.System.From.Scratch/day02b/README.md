### 2.5 获取内存映射

### 编译步骤

1.  **放置包目录**：将你的 `MikanLoaderPkg` 文件夹（内含 `MikanLoaderPkg.dec`、`MikanLoaderPkg.dsc` 以及 `Loader.inf`、`Main.c`）整个复制到 EDK2 源码根目录下（即与 `MdePkg`、`MdeModulePkg` 同级）。
2.  **初始化环境**：在 EDK2 根目录打开终端，执行你之前构建时用过的环境初始化命令：
    ```bash
    source edksetup.sh
    ```
3.  **执行编译**：使用 `-p` 参数直接指定你的 `.dsc` 文件，这样可以避开修改全局的 `Conf/target.txt`。
    ```bash
    build -p MikanLoaderPkg/MikanLoaderPkg.dsc -a X64 -t GCC5 -b DEBUG
    # build -p MikanLoaderPkg/MikanLoaderPkg.dsc -b DEBUG -a X64 -t CLANG38
    ```
    *   `-a X64`：指定架构。
    *   `-t GCC5`：指定工具链（clang用CLANG38）。
    *   `-b DEBUG`：构建类型。

### 预期输出

根据 EDK2 的构建规范，UEFI 应用程序（`.efi` 文件）会生成在你 `MikanLoaderPkg.dsc` 中定义的 `OUTPUT_DIRECTORY` 下，并遵循固定的子目录结构。

你的 `MikanLoaderPkg.dsc` 中设置了 `OUTPUT_DIRECTORY = Build/MikanLoader$(ARCH)`。因此，编译成功后，`Loader.efi` 应该位于：
```text
Build/MikanLoaderX64/DEBUG_GCC5/X64/Loader.efi
```

