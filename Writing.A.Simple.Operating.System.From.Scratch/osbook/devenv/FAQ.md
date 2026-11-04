### make -C "$HOME/edk2/BaseTools/Source/C"失败

```bash
make[1]: 离开目录“/home/hexu/edk2/BaseTools/Source/C/VfrCompile”
make -C BrotliCompress
make[1]: 进入目录“/home/hexu/edk2/BaseTools/Source/C/BrotliCompress”
gcc  -c -I ./brotli/c/include -I .. -I ../Include/Common -I ../Include/ -I ../Include/IndustryStandard -I ../Common/ -I .. -I . -I ../Include/X64/ -MD -fshort-wchar -fno-strict-aliasing -fwrapv -fno-delete-null-pointer-checks -Wall -Werror -Wno-deprecated-declarations -Wno-stringop-truncation -Wno-restrict -Wno-unused-result -nostdlib -g -O2  BrotliCompress.c -o BrotliCompress.o
BrotliCompress.c:20:10: fatal error: ./brotli/c/common/constants.h: 没有那个文件或目录
   20 | #include "./brotli/c/common/constants.h"
      |          ^~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
compilation terminated.
make[1]: *** [../Makefiles/footer.makefile:21：BrotliCompress.o] 错误 1
make[1]: 离开目录“/home/hexu/edk2/BaseTools/Source/C/BrotliCompress”
make: *** [GNUmakefile:76：BrotliCompress] 错误 2
```

修改.gitmodule
```
[submodule "CryptoPkg/Library/OpensslLib/openssl"]
    path = CryptoPkg/Library/OpensslLib/openssl
    url = https://github.com/openssl/openssl
```

to

```
[submodule "CryptoPkg/Library/OpensslLib/openssl"]
    path = CryptoPkg/Library/OpensslLib/openssl
    url = https://gitee.com/mirrors/openssl.git
```

执行

```bash
$ git config --global url."https://gitee.com/mirrors/cryptography.git".insteadOf "https://github.com/pyca/cryptography.git"
$ git submodule sync
$ git submodule update --init --recursive
```

然后可以把修改改回去:

```bash
git config --global --unset url."https://gitee.com/mirrors/cryptography.git".insteadOf
```


