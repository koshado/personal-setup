# New Ubuntu PC setup for robotics

For a PC that has Windows, Ubuntu or both. It covers two versions: Ubuntu 24.04 for ROS 2 and 20.04 for ROS 1.

Coming from Windows? Follow the [Windows to Ubuntu guide](windows_to_ubuntu.md) first.

Already have Ubuntu? To add a second one, or replace, upgrade or remove it, follow the
[existing Ubuntu guide](existing_ubuntu.md) first.

Something went wrong? For partitions and booting, see the [FAQ](faq.md). For drivers, Wi-Fi, packages and ROS, see
[Problems after installing](troubleshooting.md).

1. [install_ubuntu.md](install_ubuntu.md): which Ubuntu, what you need, backup, install, first packages.
2. [setup_vscode.md](setup_vscode.md): VS Code for C++ and Python. Its config files are in `vscode/`.
3. [setup_terminal.md](setup_terminal.md): zsh with Oh My Zsh, and tmux. Its config files are in `shell/`.

## Check your versions

Each Ubuntu comes with one GCC and one Python. The C++ standard is set per project, in its `CMakeLists.txt`; the table
shows what GCC uses if the project sets none.

| Ubuntu | GCC | C++ if not set | C++20 | Python |
|---|---|---|---|---|
| 20.04 | 9 | C++14 | Only parts, set with `-std=c++2a` | 3.8 |
| 24.04 | 13 | C++17 | Yes | 3.12 |

Take note of these:

- **20.04, debugging Python:** the newest Python Debugger extension needs a newer Python than 3.8. On its page in VS
  Code, choose Install Specific Version and pick a 2024.2 version.
- **C or C++11 code, any Ubuntu:** formatting on save turns `1000000` into `1'000'000`, which needs C++14 or newer.
  Delete the `IntegerLiteralSeparator` block at the end of the `.clang-format` you copied.
- **Debugging a ROS node:** in `launch.json`, set `program` to the built file: `install/PKG/lib/PKG/NODE` for ROS 2,
  `devel/lib/PKG/NODE` for ROS 1. Start VS Code with `code .` from a terminal where the workspace is sourced, or the
  node can't find its libraries.

Keep a copy of this folder on the backup drive, and open it on your phone or another PC while you install.
