
### build报错

```bash
$ build -p MikanLoaderPkg/MikanLoaderPkg.dsc -b DEBUG -a X64 -t CLANG38
Build environment: Linux-6.8.0-149-generic-x86_64-with-glibc2.35
Build start time: 15:48:59, Nov.30 2026

WORKSPACE        = /home/hexu/edk2
EDK_TOOLS_PATH   = /home/hexu/edk2/BaseTools
CONF_PATH        = /home/hexu/edk2/Conf
PYTHON_COMMAND   = /usr/bin/python3


Processing meta-data .
Architecture(s)  = X64
Build target     = DEBUG
Toolchain        = CLANG38

Active Platform          = /home/hexu/edk2/MikanLoaderPkg/MikanLoaderPkg.dsc


build.py...
/home/hexu/edk2/MikanLoaderPkg/MikanLoaderPkg.dsc(...): error 4000: Instance of library class [RegisterFilterLib] is not found
	in [/home/hexu/edk2/MdePkg/Library/BaseLib/BaseLib.inf] [X64]
	consumed by module [/home/hexu/edk2/MikanLoaderPkg/Loader.inf]
 

- Failed -
Build end time: 15:48:59, Nov.30 2026
Build total time: 00:00:00
```

---

这个错误是因为你使用的 EDK2 源码版本较新，而 `MikanLoaderPkg.dsc` 文件是基于旧版 EDK2 编写的，缺少了新版 EDK2 强制要求声明的 `RegisterFilterLib` 库实例。最直接的解决方法是**在你的 `.dsc` 文件中手动添加这个库的映射**。

### 解决方法：修改 `MikanLoaderPkg.dsc`

打开你的 `MikanLoaderPkg/MikanLoaderPkg.dsc` 文件，找到 `[LibraryClasses]` 这一节，在已有库列表的末尾添加一行：

```ini
[LibraryClasses]
  # ... 你原有的其他库 ...
  RegisterFilterLib|MdePkg/Library/RegisterFilterLibNull/RegisterFilterLibNull.inf
```

保存文件后，重新执行原来的 `build` 命令即可。

### 为什么这样做有效

`RegisterFilterLib` 是 EDK2 后续版本引入的一个基础库，`BaseLib` 等核心库需要依赖它。你的 `MikanLoaderPkg.dsc` 没有指定它的具体实现，导致构建系统在解析依赖时找不到对应的库实例，从而报错。

添加的 `RegisterFilterLibNull` 是一个空实现，它不会改变程序原有的行为，只是满足构建系统的依赖检查要求。这个问题在 MikanOS 的构建过程中很常见，社区中的标准修复方式就是手动补充这行配置。

编译成功输入如下：
```
cp -p -f /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/Loader.dll /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/Loader.debug
objcopy --strip-unneeded -R .eh_frame /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/Loader.dll
objcopy --add-gnu-debuglink=/home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/Loader.debug /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/Loader.dll
cp -p -f /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/Loader.debug /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/Loader.debug
"GenFw" -e UEFI_APPLICATION -o /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/OUTPUT/Loader.efi /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/Loader.dll
cp -p -f /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/OUTPUT/Loader.efi /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG
cp -p -f /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/OUTPUT/Loader.efi /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/Loader.efi
cp -p -f /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/DEBUG/*.map /home/hexu/edk2/Build/MikanLoaderX64/DEBUG_CLANG38/X64/MikanLoaderPkg/Loader/OUTPUT
```
