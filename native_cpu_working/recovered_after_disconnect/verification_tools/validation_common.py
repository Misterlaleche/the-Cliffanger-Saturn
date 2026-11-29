"""Receipt and process helpers for the final native validation drivers.

This module has no import-time probes, repository imports, or filesystem writes.
The drivers perform their work only after parsing their command line.
"""
from contextlib import contextmanager
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import sys
import time


CACHE_DIRECTORIES = {".git", "__pycache__", ".pytest_cache"}
BUILD_ENVIRONMENT = (
    "PATH", "CC", "CXX", "CFLAGS", "CPPFLAGS", "CXXFLAGS", "LDFLAGS",
    "CPATH", "C_INCLUDE_PATH", "CPLUS_INCLUDE_PATH", "LIBRARY_PATH",
    "COMPILER_PATH", "GCC_EXEC_PREFIX", "LD_LIBRARY_PATH", "PYTHONPATH",
    "LANG", "LC_ALL", "LC_CTYPE", "SOURCE_DATE_EPOCH",
)


def utc_now():
    return datetime.now(timezone.utc).isoformat()


def sha256(path):
    digest = hashlib.sha256()
    with Path(path).open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def object_sha256(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True,
                                    separators=(",", ":")).encode()).hexdigest()


def save_json(path, value):
    path = Path(path)
    temporary = path.with_name(path.name + ".writing")
    temporary.write_text(json.dumps(value, indent=2, sort_keys=True) + "\n")
    temporary.replace(path)


def inside(path, directory):
    try:
        Path(path).resolve().relative_to(Path(directory).resolve())
        return True
    except ValueError:
        return False


def prepare_paths(root, output, tmp_dir):
    root, output, tmp_dir = (Path(p).resolve() for p in (root, output, tmp_dir))
    if not (root / "project/logic/fast_cpu.inc").is_file():
        raise ValueError("--root does not contain the recovered game source")
    if inside(output, root) or inside(tmp_dir, root):
        raise ValueError("--output and --tmp-dir must be outside the source root")
    if output.exists():
        raise ValueError("--output must be a new, nonexistent directory")
    tmp_dir.mkdir(parents=True, exist_ok=True)
    output.mkdir(parents=True, exist_ok=False)
    return root, output, tmp_dir


def regular_files(root, excluded=CACHE_DIRECTORIES):
    """Walk deterministically without following directory symlinks."""
    for directory, directories, files in os.walk(root, followlinks=False):
        directories[:] = sorted(d for d in directories if d not in excluded)
        for name in sorted(files):
            path = Path(directory) / name
            if path.is_file():
                yield path


def snapshot_tree(root):
    """Bind the complete repository, including SDK, data and retained evidence.

    Evidence is excluded from *test discovery*, not from this source/input
    binding. Only interpreter/VCS caches are excluded here. Directory symlinks
    are recorded separately and rejected: silently omitting a compiled tree
    behind such a link would make the whole-source claim ambiguous.
    """
    root = Path(root).resolve()
    files, links, size = {}, {}, 0
    for directory, directories, _ in os.walk(root, followlinks=False):
        directories[:] = sorted(d for d in directories if d not in CACHE_DIRECTORIES)
        for name in directories:
            path = Path(directory) / name
            if path.is_symlink():
                raise ValueError("Directory symlink in source tree: " + str(path))
    for path in regular_files(root):
        relative = path.relative_to(root).as_posix()
        files[relative] = sha256(path)
        size += path.stat().st_size
        if path.is_symlink():
            links[relative] = os.readlink(path)
    return {"root": str(root), "files_sha256": files, "symlinks": links,
            "file_count": len(files), "total_bytes": size,
            "excluded_directory_names": sorted(CACHE_DIRECTORIES),
            "identity_sha256": object_sha256({"files": files, "symlinks": links})}


def mapping_changes(before, after):
    return {
        "added": sorted(after.keys() - before.keys()),
        "removed": sorted(before.keys() - after.keys()),
        "changed": sorted(k for k in before.keys() & after.keys() if before[k] != after[k]),
    }


def tree_changes(before, after):
    files = mapping_changes(before["files_sha256"], after["files_sha256"])
    links = mapping_changes(before["symlinks"], after["symlinks"])
    return {"unchanged": not any(files.values()) and not any(links.values()),
            "files": files, "symlinks": links}


def driver_binding(directory):
    return {p.name: sha256(p) for p in sorted(Path(directory).glob("*.py"))}


def _query(command):
    result = subprocess.run([str(p) for p in command], stdin=subprocess.DEVNULL,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            text=True, timeout=30, check=True)
    return result.stdout.strip()


def toolchain_binding(root, *, cxx=False):
    """Hash compiler/linker programs, runtime libraries and installed headers.

    Repository SDK programs, headers, libraries and specs are already covered
    by snapshot_tree. This receipt adds the external host compiler dependency
    trees and the actual programs selected through PATH. Metadata commands do
    not compile any source. It does not claim a reproducible OS/kernel image.
    """
    aliases, files, query_results, include_roots = {}, set(), {}, set()
    names = ["cc", "gcc", "objcopy", "as", "ld", "ldd"]
    if cxx:
        names.append("g++")
    for name in names:
        located = shutil.which(name)
        if located is None:
            raise ValueError("Required host tool is unavailable: " + name)
        aliases[name] = str(Path(located).resolve())
        files.add(Path(located).resolve())
    aliases["python"] = str(Path(sys.executable).resolve())
    files.add(Path(sys.executable).resolve())
    for name in (["cc", "gcc", "g++"] if cxx else ["cc", "gcc"]):
        compiler = aliases[name]
        values = {"version": _query([compiler, "--version"]),
                  "machine": _query([compiler, "-dumpmachine"]),
                  "search_directories": _query([compiler, "-print-search-dirs"])}
        for program in ("cc1", "cc1plus", "collect2", "lto1", "lto-wrapper", "as", "ld"):
            value = _query([compiler, "-print-prog-name=" + program])
            values["program:" + program] = value
            resolved = Path(value) if Path(value).is_file() else Path(shutil.which(value) or "/missing")
            if resolved.is_file():
                files.add(resolved.resolve())
        for name_of_file in (
            "include", "include-fixed", "specs", "libgcc.a", "libgcc_s.so",
            "libstdc++.so", "liblto_plugin.so", "crtbegin.o", "crtend.o",
            "crtbeginS.o", "crtendS.o", "crt1.o", "Scrt1.o", "crti.o", "crtn.o",
            "libc.so", "libm.so", "libpthread.so", "libdl.so", "librt.so",
        ):
            value = _query([compiler, "-print-file-name=" + name_of_file])
            values["file:" + name_of_file] = value
            path = Path(value)
            if path.is_dir():
                include_roots.add(path.resolve())
            elif path.is_file():
                files.add(path.resolve())
        query_results[name] = values
    for directory in ("/usr/include", "/usr/local/include"):
        if Path(directory).is_dir():
            include_roots.add(Path(directory).resolve())
    for name in ("CPATH", "C_INCLUDE_PATH", "CPLUS_INCLUDE_PATH"):
        for value in os.environ.get(name, "").split(os.pathsep):
            if value and Path(value).is_dir():
                include_roots.add(Path(value).resolve())
    # ldd is run only on selected, locally installed build tools/interpreter.
    # Strip its process-specific load addresses; bind the actual dependency
    # bytes, not ASLR-dependent text. Non-ELF linker scripts simply add no libs.
    for path in sorted(files):
        result = subprocess.run([aliases["ldd"], str(path)], stdin=subprocess.DEVNULL,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                text=True, timeout=30)
        if result.returncode == 0:
            for value in re.findall(r"(?:=>\s+)?(/[^\s()]+)", result.stdout):
                dependency = Path(value)
                if dependency.is_file():
                    files.add(dependency.resolve())
    for directory in sorted(include_roots):
        for path in regular_files(directory):
            files.add(path.resolve())
    digests = {str(p): sha256(p) for p in sorted(files)}
    binding = {"aliases": aliases, "compiler_queries": query_results,
               "include_roots": [str(p) for p in sorted(include_roots)],
               "files_sha256": digests,
               "build_environment": {k: os.environ.get(k) for k in BUILD_ENVIRONMENT},
               "sdk_binding": "All files under source root are bound by source_before/source_after",
               "scope": "Host tools, their resolved shared libraries and installed C/C++ headers; not a whole OS image"}
    binding["identity_sha256"] = object_sha256(binding)
    return binding


@contextmanager
def temporary_environment(values):
    previous = {name: os.environ.get(name) for name in values}
    try:
        os.environ.update({name: str(value) for name, value in values.items()})
        yield
    finally:
        for name, value in previous.items():
            if value is None:
                os.environ.pop(name, None)
            else:
                os.environ[name] = value


@contextmanager
def subprocess_commands():
    """Observe exact argv without patching build or comparator functions."""
    commands, active = [], [True]

    def audit(event, arguments):
        if active[0] and event == "subprocess.Popen":
            executable, argv, cwd, _environment = arguments
            commands.append({"executable": str(executable),
                             "argv": [str(x) for x in argv] if isinstance(argv, (list, tuple)) else str(argv),
                             "cwd": str(cwd) if cwd is not None else str(Path.cwd())})

    sys.addaudithook(audit)
    try:
        yield commands
    finally:
        active[0] = False


@contextmanager
def redirected_build_output(path):
    """Capture child compiler output as well as Python output in one log."""
    sys.stdout.flush()
    sys.stderr.flush()
    saved = [os.dup(1), os.dup(2)]
    try:
        with Path(path).open("wb") as log:
            os.dup2(log.fileno(), 1)
            os.dup2(log.fileno(), 2)
            try:
                yield
            finally:
                sys.stdout.flush()
                sys.stderr.flush()
    finally:
        os.dup2(saved[0], 1)
        os.dup2(saved[1], 2)
        for descriptor in saved:
            os.close(descriptor)


def run_logged(command, *, cwd, environment, log, timeout):
    """Run one isolated module, terminating its own process group on timeout."""
    started = time.monotonic()
    timed_out = False
    with Path(log).open("wb") as stream:
        process = subprocess.Popen([str(p) for p in command], cwd=cwd, env=environment,
                                   stdin=subprocess.DEVNULL, stdout=stream,
                                   stderr=subprocess.STDOUT, start_new_session=True)
        try:
            process.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            timed_out = True
            os.killpg(process.pid, signal.SIGTERM)
            try:
                process.wait(timeout=10)
            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()
        except BaseException:
            if process.poll() is None:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()
            raise
    return {"command": [str(p) for p in command], "cwd": str(cwd),
            "returncode": process.returncode, "timed_out": timed_out,
            "seconds": round(time.monotonic() - started, 3),
            "log": str(log), "log_sha256": sha256(log)}
