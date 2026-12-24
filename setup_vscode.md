# VS Code for C++ and Python

Works on Ubuntu 20.04 and 24.04. Needs the C++ and Python tools from section 8 of
[install_ubuntu.md](install_ubuntu.md). Run the commands from this folder.

## 1. Install

```
curl -L "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64" -o ~/Downloads/code.deb
sudo apt install ~/Downloads/code.deb
```

VS Code then updates with the rest of the system.

## 2. Extensions

```
code --install-extension llvm-vs-code-extensions.vscode-clangd --install-extension ms-vscode.cpptools --install-extension ms-vscode.cmake-tools --install-extension xaver.clang-format --install-extension ms-python.python --install-extension charliermarsh.ruff
```

| Extension | Used for |
|---|---|
| clangd | C++ completion, go to definition, warnings |
| C/C++ (cpptools) | C++ debugger only; its completion is turned off |
| CMake Tools | Configure, build, run and debug CMake projects |
| Clang-Format | Formats C++ on save |
| Python | Python completion and debugger |
| Ruff | Python warnings and formatting |

Optional, for reading code:

```
code --install-extension usernamehw.errorlens --install-extension redhat.vscode-yaml --install-extension bierner.markdown-mermaid --install-extension PKief.material-icon-theme
```

Error Lens shows warnings on the line itself. The rest are YAML checks, diagrams in Markdown previews and file icons.

## 3. Settings

This replaces your VS Code settings and keeps the old file as `settings.json.bak`:

```
mkdir -p ~/.config/Code/User
cp --backup=simple --suffix=.bak vscode/settings.json ~/.config/Code/User/settings.json
```

Copy the C++ formatting rules to the folder that holds your code. They apply to everything below it, except where a
repo has its own `.clang-format`:

```
cp vscode/.clang-format ~/your_code_folder/
```

C++ files with no `.clang-format` above them are not formatted.

## 4. Use it

1. The first time VS Code starts, choose Continue without Signing In. An account is only needed for Copilot.
2. Open the folder that holds the project's top `CMakeLists.txt`.
3. If it says Restricted Mode, press Manage > Trust. Until then, building, debugging and most extensions are off.
4. Pick the GCC kit when asked.

| To | Press |
|---|---|
| Build | F7 |
| Run without the debugger | Ctrl+Shift+F5 |
| Debug | Shift+F5 |
| Set a breakpoint | F9 |
| Go to definition, find uses | F12 or Ctrl+click, Shift+F12 |
| Rename everywhere | F2 |
| Open a file, run any command | Ctrl+P, Ctrl+Shift+P |

To debug with arguments, copy the template into the project, edit `args`, and press F5. It also has entries for
attaching to a running program and for Python files.

```
mkdir -p ~/your_code_folder/your_project/.vscode
cp vscode/launch.json ~/your_code_folder/your_project/.vscode/
```

## 5. ROS workspaces

Build with the ROS tools in the terminal, not with CMake Tools. These options let clangd read the code and let the
debugger show variables. Open the workspace folder (the one that holds `src`) in VS Code.

ROS 2:

```
colcon build --cmake-args -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
```

ROS 1:

```
catkin_make -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
```

## If something is wrong

- **clangd can't find headers:** build once, then run "clangd: Restart language server". clangd reads
  `build/compile_commands.json`, which CMake Tools creates.
- **The debugger skips lines or shows "optimized out":** run "CMake: Select Variant" and choose Debug. If it still
  happens, look for a fixed `-O2`, `-O3` or `-g1` in the project's `CMakeLists.txt`, which overrides Debug.
- **Attaching to a running program is refused:** run `sudo sysctl kernel.yama.ptrace_scope=0`. It lasts until the next
  restart.
