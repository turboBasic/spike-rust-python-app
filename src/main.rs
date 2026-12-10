use std::error::Error;
use std::io;
use std::path::PathBuf;
use std::process::Command;

use clap::Parser;

const DATA: &str = "title = \"spike\"\nx = [1, 2, 3, 4, 5]\ny = [1, 4, 9, 16, 25]\n";

#[derive(Parser)]
struct Arguments {
    #[arg(long, default_value = ".")]
    out: PathBuf,
}

fn main() -> Result<(), Box<dyn Error>> {
    let arguments = Arguments::parse();
    std::fs::create_dir_all(&arguments.out)?;

    let toml_path = arguments.out.join("data.toml");
    let png_path = arguments.out.join("plot.png");
    std::fs::write(&toml_path, DATA)?;

    let executable = std::env::current_exe()?.canonicalize()?;
    let install_root = executable
        .parent()
        .and_then(|path| path.parent())
        .ok_or_else(|| io::Error::other("could not resolve the application install root"))?;
    let plotter = install_root.join("lib/spike-rust-python-app/plotter.py");
    if !plotter.is_file() {
        return Err(io::Error::new(
            io::ErrorKind::NotFound,
            format!("plotter is missing: {}", plotter.display()),
        )
        .into());
    }

    let python = std::env::var_os("SPIKE_PYTHON").unwrap_or_else(|| "python3".into());
    let status = Command::new(python)
        .arg(&plotter)
        .arg(&toml_path)
        .arg(&png_path)
        .status()?;
    if !status.success() {
        return Err(io::Error::other(format!("plotter exited with {status}")).into());
    }
    if !toml_path.is_file() || !png_path.is_file() {
        return Err(io::Error::other("application output is missing").into());
    }

    println!("wrote {}", toml_path.display());
    println!("wrote {}", png_path.display());
    Ok(())
}
