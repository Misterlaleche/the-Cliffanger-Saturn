#!/usr/bin/env python3
"""Build R17 phase 1 + 2 from all application/core C sources and the pinned SDK.

The original 22B translation and phase-1 data remain preserved.
Use --allow-source-changes while developing modified C/H/INC inputs.
Every disc resource is read back from the generated BIN and verified.
"""
from __future__ import annotations

import argparse
import errno
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import platform
import shutil
import shlex
import subprocess
import sys

ROOT = Path(__file__).resolve().parent


def sha(path):
    digest = hashlib.sha256()
    with Path(path).open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2, ensure_ascii=False) + "\n")


def editable_source(relative):
    path = Path(relative)
    return path.parts[0] == "project" and path.suffix in {".c", ".h", ".inc"}


def verify_inputs(allow_source_changes):
    manifest = json.loads((ROOT / "FILES_R17_SHA256.json").read_text())
    changed = []
    for relative, expected in manifest["files"].items():
        path = ROOT / relative
        if path.is_symlink() or not path.is_file() or not path.resolve().is_relative_to(ROOT):
            raise ValueError("Missing or non-local package input: " + relative)
        actual = sha(path)
        if actual != expected["sha256"]:
            if allow_source_changes and editable_source(relative):
                changed.append({"path": relative, "original_sha256": expected["sha256"], "sha256": actual})
            else:
                raise ValueError("Package input hash differs: " + relative)
    recipe = json.loads((ROOT / "recipe22b.json").read_text())
    for record in recipe["objects"]:
        if not (ROOT / record["source"]).is_file():
            raise ValueError("Missing source for object: " + record["object"])
    return recipe, changed



def read_fs_capacity():
    """One pinned setting drives C compilation, Make and every ISO gate."""
    path = ROOT / "project/fs_capacity.mk"
    lines = [line.strip() for line in path.read_text().splitlines()
             if line.strip() and not line.lstrip().startswith("#")]
    if len(lines) != 1 or not lines[0].startswith("JO_FS_MAX_FILES := "):
        raise ValueError("Expected one literal JO_FS_MAX_FILES setting")
    value = lines[0].split(":=", 1)[1].strip()
    if not value.isascii() or not value.isdecimal() or not 3 <= int(value) <= 65535:
        raise ValueError("Invalid Jo FS directory capacity")
    return int(value)


def with_fs_capacity(command, capacity):
    if any(arg.startswith(("-DJO_FS_MAX_FILES", "-UJO_FS_MAX_FILES")) for arg in command):
        raise ValueError("Recipe must not override the pinned FS capacity")
    return list(command) + ["-DJO_FS_MAX_FILES=" + str(capacity)]


def rebuild_fs_object(output, cc, env, receipt):
    """The bootstrap fs.o has capacity256; recompile this SDK object too."""
    target = output / "sdk_objects/fs.o"
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists():
        raise ValueError("Fresh FS object output required")
    command = list(cc)
    command[1] = str(ROOT / "sdk/jo_engine/fs.c")
    command[command.index("-o") + 1] = str(target)
    command[command.index("-MF") + 1] = str(target.with_suffix(".d"))
    command[command.index("-MMD")] = "-MD"
    run(command, output, "compile_sdk_fs.log", env, receipt)
    dependency_text = target.with_suffix(".d").read_text().replace("\\\n", " ")
    dependencies = [Path(name) for name in shlex.split(dependency_text.split(":", 1)[1])]
    receipt["sdk_objects_recompiled"] = True
    receipt["recompiled_sdk_objects"] = [{
        "source": "sdk/jo_engine/fs.c", "source_sha256": sha(ROOT / "sdk/jo_engine/fs.c"),
        "object": str(target), "object_sha256": sha(target),
        "capacity": receipt["fs_capacity"],
        "configuration_sha256": sha(ROOT / "project/fs_capacity.mk"),
        "dependencies_sha256": {str(path): sha(path) for path in dependencies},
    }]
    return target


def check_iso_capacity(output, env, receipt, capacity=None):
    capacity = receipt.get("fs_capacity") if capacity is None else capacity
    if type(capacity) is not int or not 3 <= capacity <= 65535:
        raise ValueError("ISO requires the capacity used to compile its FS object")
    result = output / "iso_capacity_receipt.json"
    command = [sys.executable, "-B", str(ROOT / "tools/check_iso_capacity17.py"),
               "--iso", str(output / "game.iso"), "--limit", str(capacity),
               "--receipt", str(result)]
    run(command, output, "iso_capacity.log", env, receipt)
    checked = json.loads(result.read_text())
    if not checked["passed"] or checked["limit"] != capacity:
        raise ValueError("ISO directory capacity gate failed")
    receipt["iso_capacity_verified"] = checked


def expand(argument, output):
    value = argument.replace("${ROOT}", str(ROOT)).replace("${OUT}", str(output))
    if "${" in value:
        raise ValueError("Unexpanded recipe variable: " + value)
    return value


def tool_environment(output):
    env = os.environ.copy()
    for name in ("GCC_EXEC_PREFIX", "COMPILER_PATH", "LIBRARY_PATH", "CPATH", "C_INCLUDE_PATH", "CPLUS_INCLUDE_PATH"):
        env.pop(name, None)
    compiler = ROOT / "sdk/Compiler/LINUX"
    env.update(
        TMPDIR=str(output / "tmp"),
        PYTHONDONTWRITEBYTECODE="1",
        LC_ALL="C",
        COMPILER_PATH=os.pathsep.join([str(compiler / "libexec/gcc/sh-none-elf/8.2.0"), str(compiler / "sh-none-elf/bin")]),
        LIBRARY_PATH=os.pathsep.join([str(compiler / "lib/gcc/sh-none-elf/8.2.0"), str(compiler / "sh-none-elf/lib")]),
    )
    return env


def run(command, output, log_name, env, receipt):
    receipt["executed_commands"].append(command)
    save(output / "rebuild_receipt.json", receipt)
    print("Running " + log_name, flush=True)
    with (output / log_name).open("w") as log:
        subprocess.run(command, cwd=output, env=env, stdout=log, stderr=subprocess.STDOUT, check=True)


def link_or_copy(source, destination):
    destination.parent.mkdir(parents=True, exist_ok=True)
    try:
        os.link(source, destination)
    except OSError as error:
        if error.errno not in (errno.EXDEV, errno.EPERM, errno.EACCES, errno.EOPNOTSUPP):
            raise
        shutil.copy2(source, destination)


def phase2_overlay_configuration(allow_source_changes=False):
    """Optional frozen module sources and their packaged resource form one input."""
    source = ROOT / "project/logic/overlay_src"
    packaged = ROOT / "project/cd/S2CPU.BIN"
    if not source.exists() and not source.is_symlink():
        if packaged.exists() or packaged.is_symlink():
            raise ValueError("S2CPU.BIN requires its frozen project/logic/overlay_src sources")
        return {"enabled": False, "reason": "No phase2 overlay source or resource in this package"}
    if source.is_symlink() or not source.is_dir() or not source.resolve().is_relative_to(ROOT):
        raise ValueError("Phase2 overlay source must be a local directory")
    source_names = ("overlay_cpu.c", "partial_fast.inc", "flags12.inc", "overlay_api.h")
    tools = ROOT / "tools/phase2_overlay"
    linker = source / "overlay.ld"
    if not linker.is_file():
        linker = tools / "overlay.ld"
    resident_api = ROOT / "project/logic/overlay_api.h"
    required = [source / name for name in source_names] + [resident_api, linker]
    required += [tools / "build_overlay.py", tools / "pack_overlay.py"]
    for path in required:
        if path.is_symlink() or not path.is_file() or not path.resolve().is_relative_to(ROOT):
            raise ValueError("Missing or non-local phase2 module input: " + str(path))
    if (source / "overlay_api.h").read_bytes() != resident_api.read_bytes():
        raise ValueError("Module and resident overlay_api.h must be byte identical")
    packaged_present = packaged.is_file() and not packaged.is_symlink()
    if (packaged.exists() or packaged.is_symlink()) and not packaged_present:
        raise ValueError("Packaged S2CPU.BIN must be a regular local file")
    if not packaged_present and not allow_source_changes:
        raise ValueError("Normal phase2 rebuild requires packaged project/cd/S2CPU.BIN")
    return {
        "enabled": True, "source_directory": "project/logic/overlay_src",
        "source_sha256": {name: sha(source / name) for name in source_names},
        "resident_api": "project/logic/overlay_api.h", "api_sha256": sha(resident_api),
        "linker": str(linker.relative_to(ROOT)), "linker_sha256": sha(linker),
        "packaged_resource": "project/cd/S2CPU.BIN",
        "packaged_present": packaged_present,
        "packaged_sha256": sha(packaged) if packaged_present else None,
        "packaged_bytes": packaged.stat().st_size if packaged_present else None,
    }


def rebuild_phase2_overlay(output, env, receipt, allow_source_changes=False, configuration=None):
    """Derive the supplemental resource before any resident C compilation."""
    configuration = (phase2_overlay_configuration(allow_source_changes)
                     if configuration is None else configuration)
    receipt["supplementary_source"] = configuration
    receipt["supplementary_resources"] = {}
    if not configuration["enabled"]:
        return
    command = [sys.executable, "-B", str(ROOT / "tools/phase2_overlay/build_overlay.py"),
               "--source-dir", str(ROOT / configuration["source_directory"]),
               "--output", str(output / "phase2_overlay"), "--root", str(ROOT),
               "--resident-api", str(ROOT / configuration["resident_api"]),
               "--linker", str(ROOT / configuration["linker"])]
    if not allow_source_changes:
        command += ["--expected-package-sha256", configuration["packaged_sha256"]]
    run(command, output, "compile_phase2_overlay.log", env, receipt)
    build_receipt_path = output / "phase2_overlay/rebuild.json"
    built = json.loads(build_receipt_path.read_text())
    generated = output / "phase2_overlay/S2CPU.erov"
    generated_sha = sha(generated)
    if not built["passed"] or built["package_sha256"] != generated_sha:
        raise ValueError("Phase2 module build receipt does not match its resource")
    if built["sources_sha256"] != configuration["source_sha256"]:
        raise ValueError("Phase2 module source changed after input verification")
    if built["api_review"]["status"] != "BYTE_IDENTICAL":
        raise ValueError("Phase2 module did not verify its resident ABI")
    packaged = ROOT / configuration["packaged_resource"]
    if configuration["packaged_present"] and sha(packaged) != configuration["packaged_sha256"]:
        raise ValueError("Packaged S2CPU.BIN changed during reconstruction")
    matches = configuration["packaged_present"] and generated_sha == configuration["packaged_sha256"]
    if not allow_source_changes and not matches:
        raise ValueError("Rebuilt phase2 module differs from packaged S2CPU.BIN")
    (output / "resources").mkdir()
    target = output / "resources/S2CPU.BIN"
    # Exclusive creation cannot overwrite an existing file or hardlink.
    with generated.open("rb") as source_stream, target.open("xb") as target_stream:
        shutil.copyfileobj(source_stream, target_stream)
    if sha(target) != generated_sha:
        raise ValueError("Copied phase2 resource differs from its generated package")
    receipt["supplementary_resources"] = {"S2CPU.BIN": {
        "name": "S2CPU.BIN", "path": "resources/S2CPU.BIN",
        "bytes": target.stat().st_size, "sha256": generated_sha,
        "build_receipt": {"path": "phase2_overlay/rebuild.json", "sha256": sha(build_receipt_path)},
        "packaged_path": configuration["packaged_resource"],
        "packaged_sha256": configuration["packaged_sha256"],
        "matches_packaged_resource": bool(matches),
        "development_derived_difference": bool(allow_source_changes and not matches),
        "source_files_unchanged": True,
    }}
    save(output / "rebuild_receipt.json", receipt)


def stage_disc_inputs(output, receipt):
    """Stage derived resources directly, never overwrite source-linked files."""
    overrides = {}
    for name, record in receipt.get("supplementary_resources", {}).items():
        if record.get("name", name) != name:
            raise ValueError("Supplementary resource name differs from its receipt key")
        if Path(name).name != name or name.upper() in overrides or name.upper() == "0.BIN":
            raise ValueError("Invalid or duplicate supplementary disc resource name")
        path = output / record["path"]
        if path.is_symlink() or not path.is_file() or not path.resolve().is_relative_to(output):
            raise ValueError("Supplementary resource is not a local build output: " + str(path))
        if path.stat().st_size != record["bytes"] or sha(path) != record["sha256"]:
            raise ValueError("Supplementary resource differs from its build receipt: " + name)
        overrides[name.upper()] = (name, path, record["sha256"])
    for folder in ("cd", "tracks"):
        (output / folder).mkdir()
        for source in sorted((ROOT / "project" / folder).iterdir()):
            if not source.is_file():
                continue
            if folder == "cd" and (source.name.upper() == "0.BIN" or source.name.upper() in overrides):
                continue
            link_or_copy(source, output / folder / source.name)
    # Both destinations are new paths, even if packaged counterparts have
    # existing hardlink aliases elsewhere in the source package.
    shutil.copy2(output / "game.raw", output / "cd/0.bin")
    for name, source, expected_sha in overrides.values():
        target = output / "cd" / name
        with source.open("rb") as source_stream, target.open("xb") as target_stream:
            shutil.copyfileobj(source_stream, target_stream)
        if sha(target) != expected_sha:
            raise ValueError("Staged supplementary resource differs: " + name)


def build_disc(output, env, receipt):
    stage_disc_inputs(output, receipt)
    header = (ROOT / "bootstrap/game.ip.bin").read_bytes()
    header = header.replace(b"ER-SAT-R15V0.150", b"ER-SAT-R17V0.170").replace(b"20261123CD-1/1", b"20261125CD-1/1").replace(b"EDWARD RANDY R15", b"EDWARD RANDY R17")
    (output / "game.ip.bin").write_bytes(header)
    commands = [
        [str(ROOT / "tools/iso/usr/bin/genisoimage"), "-quiet", "-sysid", "SEGA SATURN", "-volid", "SaturnApp",
         "-volset", "SaturnApp", "-publisher", "SEGA ENTERPRISES, LTD.", "-preparer", "SEGA ENTERPRISES, LTD.",
         "-appid", "SaturnApp", "-abstract", "./cd/ABS.TXT", "-copyright", "./cd/CPY.TXT", "-biblio", "./cd/BIB.TXT",
         "-generic-boot", "game.ip.bin", "-full-iso9660-filenames", "-o", "game.iso", "./cd"],
        [str(ROOT / "sdk/Compiler/LINUX/Other Utilities/JoEngineCueMaker"), "game.iso", "tracks"],
        [str(ROOT / "sdk/Compiler/LINUX/Other Utilities/JoEngineIsoToBin"), "game.iso", "game.bin", "game.cue"],
    ]
    for index, command in enumerate(commands):
        run(command, output, "disc_step" + str(index) + ".log", env, receipt)
        if index == 0:
            check_iso_capacity(output, env, receipt)
    spec = importlib.util.spec_from_file_location("local_disc_resources", ROOT / "tools/disc_resources.py")
    reader = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(reader)
    checked = {}
    for resource in sorted((output / "cd").iterdir()):
        content, _ = reader.read_resource(output / "game.bin", resource.name.upper(), resource.stat().st_size)
        if hashlib.sha256(content).hexdigest() != sha(resource):
            raise ValueError("Disc payload differs: " + resource.name)
        checked[resource.name] = sha(resource)
    cue = (output / "game.cue").read_text()
    if 'FILE "game.bin" BINARY' not in cue or cue.count(" AUDIO") != 7 or "TRACK 01 MODE1/2352" not in cue:
        raise ValueError("Unexpected single-BIN, eight-track CUE structure")
    receipt["disc_payloads_verified"] = checked
    spec = importlib.util.spec_from_file_location("local_cdda_readback", ROOT / "tools/verify_cdda17.py")
    cdda = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(cdda)
    receipt["cdda_payloads_verified"] = cdda.verify(output / "game.cue", output / "tracks", output / "game.iso")
    receipt["disc_identity_note"] = "ISO timestamps may vary; payloads are checked. BIN byte identity is not assumed."


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check-only", action="store_true", help="Verify package hashes and object-source coverage; do not compile")
    parser.add_argument("--output", type=Path, help="New build directory, preferably outside this source package")
    parser.add_argument("--disc", action="store_true", help="Also assemble a single BIN/CUE from the rebuilt RAW and the included assets")
    parser.add_argument("--recompile-app", action="store_true", help="Development mode: recompile listed app and 68000 C sources; retain other SDK objects")
    parser.add_argument("--allow-source-changes", action="store_true", help="With --recompile-app only, allow changed project .c/.h/.inc inputs and record their hashes")
    args = parser.parse_args()
    args.recompile_app = True
    if args.allow_source_changes and not args.recompile_app:
        parser.error("--allow-source-changes requires --recompile-app")
    recipe, changed = verify_inputs(args.allow_source_changes)
    fs_capacity = read_fs_capacity()
    phase2_configuration = phase2_overlay_configuration(args.allow_source_changes)
    if args.check_only:
        print(json.dumps({"status": "PACKAGE_INPUTS_VERIFIED", "linked_objects_with_sources": len(recipe["objects"]), "changed_development_sources": changed, "supplementary_source": phase2_configuration}, indent=2))
        return 0
    if platform.system() != "Linux" or platform.machine().lower() not in {"x86_64", "amd64"}:
        parser.error("The included compiler requires Linux x86_64 with glibc")
    output = (args.output or ROOT / "build_r17").resolve()
    protected = ("project", "sdk", "bootstrap", "reference", "tools", "asset_sources", "legacy", "linker", "provenance", "notices")
    if output == ROOT or output in ROOT.parents or any(output.is_relative_to(ROOT / name) for name in protected):
        parser.error("Output must be a new build directory outside the protected source inputs")
    if output.exists():
        parser.error("Output already exists; choose a new directory: " + str(output))
    output.mkdir(parents=True)
    (output / "tmp").mkdir()
    env = tool_environment(output)
    cc, ld, objcopy = [[expand(value, output) for value in command] for command in recipe["commands"]]
    cc = with_fs_capacity(cc, fs_capacity)
    receipt = {
        "format": "edrandy-r17-phase2-rebuild-1", "status": "building",
        "mode": "r17_application_core_and_fs_from_source",
        "fs_capacity": fs_capacity,
        "fs_configuration_sha256": sha(ROOT / "project/fs_capacity.mk"),
        "source_root": str(ROOT), "recipe_sha256": sha(ROOT / "recipe22b.json"),
        "package_manifest_sha256": sha(ROOT / "FILES_R17_SHA256.json"), "changed_development_sources": changed,
        "executed_commands": [], "full_source_rebuild": False,
        "sdk_objects_recompiled": False, "emulator_run": False,
    }
    try:
        rebuild_phase2_overlay(output, env, receipt, args.allow_source_changes, phase2_configuration)
        run(cc, output, "compile_board.log", env, receipt)
        if args.recompile_app:
            for record in recipe["objects"]:
                if not record["source"].startswith("project/") or record["recompiled_by_supported_recipe"]:
                    continue
                source = ROOT / record["source"]
                target = output / "app_objects" / Path(record["source"]).relative_to("project").with_suffix(".o")
                target.parent.mkdir(parents=True, exist_ok=True)
                command = list(cc)
                command[1] = str(source)
                command[command.index("-o") + 1] = str(target)
                command[command.index("-MF") + 1] = str(target.with_suffix(".d"))
                log = "compile_" + str(Path(record["source"]).relative_to("project")).replace("/", "_") + ".log"
                run(command, output, log, env, receipt)
                previous = str(ROOT / record["object"])
                if ld.count(previous) != 1:
                    raise ValueError("Object order mapping is ambiguous: " + record["object"])
                ld[ld.index(previous)] = str(target)
        fs_object = rebuild_fs_object(output, cc, env, receipt)
        previous_fs = str(ROOT / "bootstrap/sdk/jo_engine/fs.o")
        if ld.count(previous_fs) != 1:
            raise ValueError("Expected exactly one bootstrap FS object in link")
        ld[ld.index(previous_fs)] = str(fs_object)
        run(ld, output, "link.log", env, receipt)
        run(objcopy, output, "objcopy.log", env, receipt)
        raw_matches = sha(output / "game.raw") == recipe["expected_raw_sha256"]
        receipt["matches_accepted22b_raw"] = raw_matches
        receipt["expected_raw_sha256"] = recipe["expected_raw_sha256"]
        if not args.recompile_app and not raw_matches:
            raise ValueError("Rebuilt RAW differs from accepted22B. Outputs and logs are preserved for review.")
        if args.disc:
            build_disc(output, env, receipt)
        receipt["artifacts"] = {
            name: {"bytes": (output / name).stat().st_size, "sha256": sha(output / name)}
            for name in ("game.elf", "game.raw", "game.map", "game.bin", "game.cue", "game.iso") if (output / name).is_file()
        }
        receipt["status"] = "R17_BUILD_REQUIRES_NATIVE_VALIDATION" if args.recompile_app else "ACCEPTED22B_RAW_REPRODUCED"
        save(output / "rebuild_receipt.json", receipt)
        print(json.dumps({"status": receipt["status"], "output": str(output), "matches_accepted22b_raw": raw_matches, "artifacts": receipt["artifacts"]}, indent=2))
        return 0
    except Exception as error:
        receipt.update(status="FAILED_OUTPUTS_PRESERVED", error=str(error))
        save(output / "rebuild_receipt.json", receipt)
        raise


if __name__ == "__main__":
    sys.dont_write_bytecode = True
    try:
        raise SystemExit(main())
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print("Rebuild failed: " + str(error), file=sys.stderr)
        raise SystemExit(1)
