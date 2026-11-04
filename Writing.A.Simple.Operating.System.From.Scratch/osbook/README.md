# mikanos-build

本仓库收录了构建 uchan 开发的教育用操作系统 [MikanOS](https://github.com/uchan-nos/mikanos) 的步骤及工具。
已在 Ubuntu 18.04 上确认可正常运行。

此处介绍的步骤以读者对 Linux 命令行操作有一定熟悉度为前提。
不熟悉 Linux 命令的读者，建议先阅读 [这些必须了解的 Linux 命令](https://github.com/uchan-nos/os-from-zero/wiki/Basic-Linux-Commands)。

MikanOS 的构建步骤大致分为以下 4 个阶段。

1. 构建构建环境
2. 获取 MikanOS 源代码
3. 构建引导加载程序
4. 构建 MikanOS

## 构建构建环境

准备构建引导加载程序及 MikanOS 本体所需的工具和文件。

### 下载仓库

首先安装 Git，然后下载 mikanos-build 仓库。

```bash
$ sudo apt update
$ sudo apt install git
$ cd $HOME
$ git clone https://github.com/uchan-nos/mikanos-build.git osbook
```

mikanos-build 最新版支持 Ubuntu 22.04。但是已发现使用引入的 lld-14 会因链接地址偏移导致 OS 及应用程序误动作。
- [day03a 之后无法进行到内核启动 · Issue #134](https://github.com/uchan-nos/os-from-zero/issues/134)
- [用 LLVM 10 构建 tview 时发生缺页异常 · Issue #4](https://github.com/uchan-nos/mikanos/issues/4)

如需使用 lld-7，请使用 Ubuntu 18.04 或 20.04。面向 Ubuntu 18.04 及 20.04，请执行以下命令使用旧版 mikanos-build。

```bash
$ cd osbook
$ git checkout 8d4882122ec548ef680b6b5a2ae841a0fd4d07a1
```

### 导入开发工具

接下来进行 Clang、Nasm 等开发工具以及 EDK II 的安装配置。
`ansible_provision.yml` 中记载了所需的工具。
使用 Ansible 进行安装配置会比较轻松。

注意）ansible_provision.yml 会将 LLVM7 设为默认。这是通过 Ubuntu 的 alternatives 机制，在 /usr/bin 下创建链接来实现的。

```bash
$ sudo apt install ansible
$ cd $HOME/osbook/devenv
$ ansible-playbook -K -i ansible_inventory ansible_provision.yml
```

或者不依赖ansible，直接执行ansible_provision.sh
```bash
$ cd $HOME/osbook/devenv
$ bash ansible_provision.sh
```

如果安装配置顺利，应当会安装 `iasl` 命令，并生成 `$HOME/edk2` 目录。
如果没有这些，则说明安装配置失败。

```bash
$ iasl -v
$ ls $HOME/edk2
```

在 WSL 上的 Ubuntu 中执行上述命令时，可能会在 `$HOME/.profile` 中追加 `DISPLAY` 环境变量的设置。
要使该设置生效，需要重启终端或执行以下命令。

    $ source $HOME/.profile

### 关于标准库的许可证

此外，上述 `ansible-playbook` 命令会将已构建的标准库下载到 `$HOME/osbook/devenv/x86_64-elf`。

该目录中包含的文件是 [Newlib](https://sourceware.org/newlib/)、[libc++](https://libcxx.llvm.org/)、[FreeType](https://www.freetype.org/) 构建而成的。
它们的许可证遵循各库固有的许可证。
请注意这与 MikanOS 及 mikanos-build 仓库整体的许可证不同。

以下文件群源自 Newlib。许可证请参阅 `x86_64-elf/LICENSE.newlib`。

    x86_64-elf/lib/
        libc.a
        libg.a
        libm.a
    x86_64-elf/include/
        除 c++/ 之外的所有内容

以下文件群源自 libc++。许可证请参阅 `x86_64-elf/LICENSE.libcxx`。

    x86_64-elf/lib/
        libc++.a
        libc++abi.a
        libc++experimental.a
    x86_64-elf/include/c++/v1/
        全部

以下文件群源自 FreeType。许可证请参阅 `x86_64-elf/LICENSE.freetype`。

    x86_64-elf/lib/
        libfreetype.a
    x86_64-elf/include/freetype2/
        全部

## 获取 MikanOS 源代码

可通过 Git 获取。

    $ git clone https://github.com/uchan-nos/mikanos.git

最后的 `git clone` 会在当前目录下生成 mikanos 目录，并将 MikanOS 源代码下载到其中。

## 构建引导加载程序

将 MikanOS 引导加载程序的目录链接到 EDK II 的目录中。

| :warning: 请将以下的 `/path/to/mikanos` 替换为您环境中合适的字符串。 |
| :----------------------------------------------------------- |
| 若按照《从零自制操作系统》进行实验，则应为 `ln -s $HOME/workspace/mikanos/MikanLoaderPkg ./`。 |

    $ cd $HOME/edk2
    $ ln -s /path/to/mikanos/MikanLoaderPkg ./

`/path/to/mikanos` 指定为先前通过 `git clone` 下载的 mikanos 目录的路径。
如果能正确看到引导加载程序的源代码，则链接成功。

    $ ls MikanLoaderPkg/Main.c

接下来，通过读取 `edksetup.sh` 来设置 EDK II 构建所需的环境变量。

    $ source edksetup.sh

读取 `edksetup.sh` 文件后，除设置环境变量外，还会自动生成 `Conf/target.txt`。
用编辑器打开该文件，修改以下项目。

| 设置项目        | 设置值                            |
| --------------- | --------------------------------- |
| ACTIVE_PLATFORM | MikanLoaderPkg/MikanLoaderPkg.dsc |
| TARGET          | DEBUG                             |
| TARGET_ARCH     | X64                               |
| TOOL_CHAIN_TAG  | CLANG38                           |

设置完成后构建引导加载程序。

    $ build

- 如果出现「ModuleNotFoundError: No module named 'distutils.util'」错误，执行 `sudo apt install python3-distutils` 后再次执行 `build` 可能会成功。请尝试一下。
- 如果出现「Instance of library class [RegisterFilterLib] is not found」错误导致构建失败，请参阅 [因 RegisterFilterLib 相关错误无法构建 MikanLoaderPkg](https://github.com/uchan-nos/os-from-zero/blob/main/faq.md#registerfilterlib-%E9%96%A2%E4%BF%82%E3%81%AE%E3%82%A8%E3%83%A9%E3%83%BC%E3%81%A7-mikanloaderpkg-%E3%81%8C%E3%83%93%E3%83%AB%E3%83%89%E3%81%A7%E3%81%8D%E3%81%BE%E3%81%9B%E3%82%93)。

如果输出了 Loader.efi 文件，则构建成功。

    $ ls Build/MikanLoaderX64/DEBUG_CLANG38/X64/Loader.efi

## 构建 MikanOS

读取构建所需的环境变量。

    $ source $HOME/osbook/devenv/buildenv.sh

进行构建。

    $ cd /path/to/mikanos
    $ ./build.sh

要在 QEMU 中启动，请给 `./build.sh` 指定 `run` 选项。

    $ ./build.sh run

要将应用程序群放入 apps 目录，并创建包含字体等资源的磁盘镜像，请指定 APPS_DIR 和 RESOURCE_DIR 变量。

    $ APPS_DIR=apps RESOURCE_DIR=resource ./build.sh run
