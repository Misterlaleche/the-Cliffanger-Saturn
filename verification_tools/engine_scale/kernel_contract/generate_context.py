#!/usr/bin/env python3
"""Derive the trusted-install context from unchanged R06 sources.

No project imports, compiler, SDK, ROM, or fixed workspace path is required.
The output is a new small tree containing only the derived include and receipt.
"""
import argparse
import hashlib
import json
from pathlib import Path

SOURCE_PIN='9d0293255f759e2ef538429827c405714d16f093'
INPUT='project/logic/overlay_cpu.inc'
INPUT_SHA256='59a4ee6a0dd228fe8eadde18ca0fe0a63ce31655ce0d6bfdd086a7549b01af48'
OUTPUT='phase567/cpu/er_scale_overlay_context.inc'

def digest(data):return hashlib.sha256(data).hexdigest()

def derive(data):
    if digest(data)!=INPUT_SHA256:
        raise ValueError('The original overlay context differs from the pinned R06 source')
    text=data.decode('utf-8')
    install='void board_overlay_install(Er13OverlayEntry entry)\n{'
    assert text.count(install)==1
    text=text.replace(install,'''#ifdef ER_SCALE_RESIDENT_KERNELS
/* The original assets publisher alone grants this private promise after its
 * loader validates the factory image. Public API calls always revoke it. */
static Er13OverlayEntry er_scale_trusted_executor;
#endif
void board_overlay_install(Er13OverlayEntry entry)
{
#ifdef ER_SCALE_RESIDENT_KERNELS
 er_scale_trusted_executor=0;
#endif''',1)
    uninstall='void board_overlay_uninstall(void)\n{'
    assert text.count(uninstall)==1
    text=text.replace(uninstall,'''void board_overlay_uninstall(void)
{
#ifdef ER_SCALE_RESIDENT_KERNELS
 er_scale_trusted_executor=0;
#endif''',1)
    text+='''
#ifdef ER_SCALE_RESIDENT_KERNELS
static inline int er_scale_resident_enabled(void)
{return er13_overlay_executor && er13_overlay_executor==er_scale_trusted_executor;}
/* The original assets caller has joined the worker before publication/release.
 * The builder remaps only its validated install call to this private hook. */
void er_scale_install_trusted(Er13OverlayEntry entry)
{
 board_overlay_install(entry);
 __asm__ volatile("" ::: "memory");
 er_scale_trusted_executor=entry;
}
#endif
'''
    return text.encode('utf-8')

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();source=a.source.resolve();output=a.output.resolve()
    if output.exists():raise ValueError('Output must be a new directory')
    original=source/INPUT;data=original.read_bytes();generated=derive(data)
    output.mkdir(parents=True);target=output/OUTPUT;target.parent.mkdir(parents=True)
    target.write_bytes(generated)
    if original.read_bytes()!=data:raise ValueError('Input changed during generation')
    receipt={'source_pin':SOURCE_PIN,'input':INPUT,'input_sha256':digest(data),
             'output':OUTPUT,'output_sha256':digest(generated),'source_unchanged':True,
             'canonical_overlay_copies':False,'requires_build_opt_in':'ER_SCALE_RESIDENT_KERNELS'}
    (output/'generation.json').write_text(json.dumps(receipt,indent=2)+'\n')
    print(json.dumps(receipt,indent=2))

if __name__=='__main__':main()
