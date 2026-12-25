"""Exercise the native build worker using real toolchains in an MSVC developer environment."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


CPP = """#include <fstream>
#include <iostream>
int main() {
    std::ofstream("marker.txt") << "ran";
    std::cout << "compiled C++";
    return 0;
}
"""
C = """#include <stdio.h>
int main(void) {
    int class = 0;
    puts("compiled C");
    return class;
}
"""


def exercise(editor, family, driver, folder):
    scratch = folder / "work"
    scratch.mkdir()
    source_dir = folder / "source & %TEMP% ! فارسی"
    source_dir.mkdir()
    environment = dict(os.environ, TMP=str(scratch), TEMP=str(scratch))
    if family == "gnu":
        # An explicitly selected portable compiler must work outside its own shell.
        environment["PATH"] = os.pathsep.join(
            part for part in environment["PATH"].split(os.pathsep)
            if Path(part.strip('"')).resolve() != driver.parent
        )
    mode = "--family-build-" + family

    def build(source, selected_driver=driver):
        result = subprocess.run([editor, mode, selected_driver, source], env=environment,
                                cwd=folder, stdin=subprocess.DEVNULL, capture_output=True,
                                timeout=90)
        assert not list(scratch.glob("FamilyPad-*")), "left a build directory"
        return result

    cpp_file = source_dir / "hello & ! %TEMP% تست.cpp"
    cpp_file.write_text(CPP, encoding="ascii")
    result = build(cpp_file)
    assert result.returncode == 0, (result.stdout, result.stderr)
    assert b"compiled C++" in result.stdout
    marker = source_dir / "marker.txt"
    assert marker.read_bytes() == b"ran", "program working directory"
    marker.unlink()

    c_file = source_dir / "strict.c"
    c_file.write_text(C, encoding="ascii")
    result = build(c_file)
    assert result.returncode == 0 and b"compiled C" in result.stdout, (result.stdout, result.stderr)

    cpp_file.write_text("int main( broken", encoding="ascii")
    result = build(cpp_file)
    assert result.returncode != 0 and b"Compilation failed" in result.stderr, "compiler error"
    assert not marker.exists(), "ran the previous successful build"

    result = build(cpp_file, folder / "missing compiler.exe")
    assert result.returncode != 0 and b"could not start" in result.stderr, "missing executable"
    print(f"{editor.stem} passed C, C++, compile failure, and missing-driver checks using {driver}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bin", type=Path)
    parser.add_argument("--gnu", type=Path, help="path to a g++ or clang++ executable")
    args = parser.parse_args()
    cl = shutil.which("cl.exe")
    if not cl:
        parser.error("run this test from an x64 Visual Studio developer environment")
    drivers = [("msvc", Path(cl).resolve())]
    if args.gnu:
        if not args.gnu.is_file():
            parser.error("the requested GNU-style compiler does not exist")
        drivers.append(("gnu", args.gnu.resolve()))
    else:
        candidates = [shutil.which("g++.exe"), r"C:\mingw64\bin\g++.exe",
                      r"C:\msys64\ucrt64\bin\g++.exe"]
        gnu = next((Path(p) for p in candidates if p and Path(p).is_file()), None)
        if gnu:
            drivers.append(("gnu", gnu.resolve()))
        else:
            print("No g++ installation found on this runner.")
    # Prefer the LLVM bundled with the active Visual Studio headers. An
    # independently installed LLVM can be too old for that version of the STL.
    for family, name in (("gnu", "clang++.exe"), ("msvc", "clang-cl.exe")):
        paths = []
        if os.environ.get("VCINSTALLDIR"):
            paths.append(Path(os.environ["VCINSTALLDIR"], "Tools", "Llvm", "x64", "bin", name))
        paths.extend((shutil.which(name), Path(os.environ["ProgramFiles"], "LLVM", "bin", name)))
        driver = next((Path(path).resolve() for path in paths if path and Path(path).is_file()), None)
        if driver and (family, driver) not in drivers:
            drivers.append((family, driver))
    for family, driver in drivers:
        with tempfile.TemporaryDirectory(prefix="pad-build-") as temp:
            exercise((args.bin / "FamilyCodePad.exe").resolve(), family, driver, Path(temp))
