An integration spike with a Rust command and a Python Matplotlib plotter.

Build packages with `scripts/package.sh <triple>`. The packages include the Rust executable and
plotter source; Python and Matplotlib are supplied by the operating system package manager. Homebrew
installs the supported Homebrew Python and Matplotlib. The Ubuntu `.deb` supports Ubuntu 26.04 LTS
and later and declares `python3` (3.14 or newer) and `python3-matplotlib` dependencies.

Install from Homebrew with `brew install turboBasic/spike-rust-python-app/spike-rust-python-app`.
