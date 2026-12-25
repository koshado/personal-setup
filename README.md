# New Ubuntu PC setup for robotics

For a PC that has Windows, Ubuntu or both.

Coming from Windows? Follow the [Windows to Ubuntu guide](windows_to_ubuntu.md) first.

Already have Ubuntu? To add a second one, or replace, upgrade or remove it, follow the
[existing Ubuntu guide](existing_ubuntu.md) first.

Something went wrong, or need to resize partitions? See the [FAQ](faq.md).

1. [install_ubuntu.md](install_ubuntu.md): which Ubuntu, what you need, backup, install, first packages.
2. [setup_vscode.md](setup_vscode.md): VS Code for C++ and Python. Its config files are in `vscode/`.

## Check your versions

Each Ubuntu comes with one GCC and one Python. The C++ standard is set per project, in its `CMakeLists.txt`; the table
shows what GCC uses if the project sets none.

| Ubuntu | GCC | C++ if not set | C++20 | Python |
|---|---|---|---|---|
| 20.04 | 9 | C++14 | Only parts, set with `-std=c++2a` | 3.8 |
| 22.04 | 11 | C++17 | Yes | 3.10 |
| 24.04 | 13 | C++17 | Yes | 3.12 |
| 26.04 | 15 | C++17 | Yes | 3.14 |

The install guide covers 20.04 and 24.04. The VS Code setup also works on 26.04. Take note of these:

- **22.04:** Ubuntu has no `clangd-18` or `clang-format-18` package. Get them from https://apt.llvm.org.
- **20.04, debugging Python:** the newest Python Debugger extension needs a newer Python than 3.8. On its page in VS
  Code, choose Install Specific Version and pick a 2024.2 version.
- **C or C++11 code, any Ubuntu:** formatting on save turns `1000000` into `1'000'000`, which needs C++14 or newer.
  Delete the `IntegerLiteralSeparator` block at the end of the `.clang-format` you copied.
- **Debugging a ROS node:** in `launch.json`, set `program` to the built file: `install/PKG/lib/PKG/NODE` for ROS 2,
  `devel/lib/PKG/NODE` for ROS 1.

Keep a copy of this folder on the backup drive, and open it on your phone or another PC while you install.
