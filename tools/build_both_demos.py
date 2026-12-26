#!/usr/bin/env python3
"""Buduje oba dema Aura3D v2.0.7 w formatach .lha, _FSUAE.zip i bootowalny .hdf (9 MB RDSK):
  1. demo_showcase -> Aura3D_Showcase_AGA_<prof>.{lha,zip,hdf}
  2. demo_battle   -> Aura3D_Battle_AGA_<prof>.{lha,zip,hdf}
"""
import argparse
import os
import shutil
import struct
import subprocess
import zipfile


def write_whdload_info(path, tooltypes):
    hdr = struct.pack(">HH", 0xE310, 1)
    gad = struct.pack(">IhhhhHHHIIIIIHI", 0, 0, 0, 32, 16, 4, 3, 1, 1, 0, 0, 0, 0, 0, 0)
    body = struct.pack(">BBIIIIIII", 4, 0, 1, 1, 0x80000000, 0x80000000, 0, 0, 8192)
    img = struct.pack(">hhhhhIBBI", 0, 0, 32, 16, 1, 1, 1, 0, 0) + (bytes((255, 0, 255, 0)) * 16)
    dt = b"WHDLoad\x00"
    dt_blk = struct.pack(">I", len(dt)) + dt
    tt_entries = b"".join(struct.pack(">I", len(e) + 1) + e.encode("ascii") + b"\x00" for e in tooltypes)
    tt_blk = struct.pack(">I", (len(tooltypes) + 1) * 4) + tt_entries
    with open(path, "wb") as f:
        f.write(hdr + gad + body + img + dt_blk + tt_blk)


def write_bootable_hdf(hdf_path, stage_dir, pkg_name, exe_name, vol_name):
    if os.path.exists(hdf_path):
        os.remove(hdf_path)
    part_hdf = hdf_path[:-4] + "_part.hdf"
    if os.path.exists(part_hdf):
        os.remove(part_hdf)
    with open(part_hdf, "wb") as f:
        f.truncate(8 * 1024 * 1024)

    startup_tmp = os.path.join(stage_dir, "_startup_tmp")
    with open(startup_tmp, "w", newline="\n") as f:
        f.write(f"stack 65536\ncd {pkg_name}\n{exe_name}\n")

    try:
        cmds = [
            "xdftool", part_hdf,
            "format", vol_name, "ffs",
            "+", "boot", "install",
            "+", "makedir", "S",
            "+", "write", startup_tmp, "S/startup-sequence",
        ]
        for r_dir, dirs, files in os.walk(stage_dir):
            dirs[:] = [d for d in sorted(dirs) if len(d) <= 30]
            rel_dir = os.path.relpath(r_dir, stage_dir)
            if rel_dir != ".":
                amiga_dir = rel_dir.replace(os.sep, "/")
                if amiga_dir != "S":
                    cmds.extend(["+", "makedir", amiga_dir])
            for fn in sorted(files):
                if fn == "_startup_tmp" or len(fn) > 30:
                    continue
                fp = os.path.join(r_dir, fn)
                amiga_fp = os.path.relpath(fp, stage_dir).replace(os.sep, "/")
                if amiga_fp == "S/startup-sequence":
                    continue
                cmds.extend(["+", "write", fp, amiga_fp])

        subprocess.run(cmds, check=True, stdout=subprocess.DEVNULL)
        subprocess.run(
            ["rdbtool", hdf_path, "create", "size=9Mi", "+", "init", "+",
             "addimg", part_hdf, "bootable=True", "max_transfer=0x1fe00"],
            check=True, stdout=subprocess.DEVNULL,
        )
    finally:
        if os.path.exists(part_hdf):
            os.remove(part_hdf)
        if os.path.exists(startup_tmp):
            os.remove(startup_tmp)


def build_demo(root, src_dir, base_name, exe_name, vol_name, extra_incs, profile):
    rd = os.path.join(root, "releases")
    os.makedirs(rd, exist_ok=True)
    sfx = {"standard": "_020", "thea1200": "_THEA1200", "060": "_060"}[profile]
    cpu = "-m68060" if profile == "060" else ("-m68040" if profile == "thea1200" else "-m68020")
    defs = ["-DFULL_RES"] + (["-DM68060"] if profile == "060" else [])

    stage = os.path.join(rd, f"_stage_{base_name}_{profile}")
    shutil.rmtree(stage, ignore_errors=True)
    pkg_name = f"{base_name}_AGA{sfx}"
    pkg = os.path.join(stage, pkg_name)
    os.makedirs(pkg, exist_ok=True)

    exe = os.path.join(pkg, exe_name)
    slv = os.path.join(pkg, f"{pkg_name}.slave")
    ed = os.path.join(root, "engine")

    inc_flags = ["-I."] + [f"-I{p}" for p in extra_incs]
    subprocess.run(
        ["vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym", *inc_flags, "main.s", "-o", exe],
        cwd=src_dir, check=True,
    )
    subprocess.run(
        ["vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym", "-I.", "whdload_slave.s", "-o", slv],
        cwd=ed, check=True,
    )
    os.chmod(exe, 0o755)

    tt = (f"SLAVE={pkg_name}.slave", "NoMMU")
    write_whdload_info(os.path.join(pkg, f"{pkg_name}.info"), tt)
    write_whdload_info(os.path.join(stage, f"{pkg_name}.info"), tt)
    os.makedirs(os.path.join(stage, "S"), exist_ok=True)
    with open(os.path.join(stage, "S", "startup-sequence"), "w") as f:
        f.write(f"stack 65536\ncd {pkg_name}\n{exe_name}\n")

    lha_bin = shutil.which("lha") or "/usr/bin/lha"
    lha_path = os.path.join(rd, f"{pkg_name}.lha")
    if os.path.exists(lha_path):
        os.remove(lha_path)
    env = os.environ.copy()
    env["TMPDIR"] = "/tmp"
    subprocess.run((lha_bin, "ao1w=/tmp", lha_path, pkg_name, f"{pkg_name}.info", "S"),
                   cwd=stage, env=env, check=True, stdout=subprocess.DEVNULL)

    zip_path = os.path.join(rd, f"{pkg_name}_FSUAE.zip")
    if os.path.exists(zip_path):
        os.remove(zip_path)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for r_dir, dirs, files in os.walk(stage):
            dirs.sort()
            for fn in sorted(files):
                fp = os.path.join(r_dir, fn)
                zf.write(fp, os.path.relpath(fp, stage))

    hdf_path = os.path.join(rd, f"{pkg_name}.hdf")
    write_bootable_hdf(hdf_path, stage, pkg_name, exe_name, vol_name)
    shutil.rmtree(stage, ignore_errors=True)
    print(f"OK [{pkg_name}]: LHA={os.path.getsize(lha_path)//1024}KB | ZIP={os.path.getsize(zip_path)//1024}KB | HDF={os.path.getsize(hdf_path)//1024}KB")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", choices=("standard", "thea1200", "060", "all"), default="thea1200")
    ap.add_argument("--demo", choices=("showcase", "battle", "all"), default="all")
    args = ap.parse_args()

    root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    ed = os.path.join(root, "engine")
    v1 = os.path.join(root, "demo_v1")
    v3 = os.path.join(root, "demo_v3")
    fs2 = "/home/malek69/freespace2-thea1200/fs2_game"

    gen_script = os.path.join(v3, "gen_demo_assets.py")
    if args.demo in ("showcase", "all") and os.path.exists(gen_script):
        subprocess.run(("python3", gen_script), cwd=root, check=True)
    profs = ("standard", "thea1200", "060") if args.profile == "all" else (args.profile,)

    for p in profs:
        if args.demo in ("showcase", "all"):
            build_demo(
                root, os.path.join(root, "demo_showcase"),
                "Aura3D_Showcase", "AURA3D_SHOWCASE", "AuraShowcase",
                [ed, v1, v3], p,
            )
        if args.demo in ("battle", "all"):
            build_demo(
                root, os.path.join(root, "demo_battle"),
                "Aura3D_Battle", "AURA3D_BATTLE", "AuraBattle",
                [ed, v1, fs2], p,
            )


if __name__ == "__main__":
    main()
