### 2.2 EDK II的Hello World程序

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

### 代码提示

你提供的 `Main.c` 中使用了 `while (1);` 死循环。在 UEFI 应用调试中，这通常是为了防止程序返回后直接退出，方便观察打印信息。如果后续要正常退出，记得移除或修改这个循环。`Print` 函数来自 `UefiLib`，该库已在你的 `.dsc` 和 `.inf` 中正确映射，编译应该能顺利通过。
