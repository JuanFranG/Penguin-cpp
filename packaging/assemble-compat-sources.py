#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Verify collected source inputs and assemble the reviewed source/notice bundle.

This implements a recorded inventory; it does not infer licenses from filenames.
The component decisions and exclusions are documented in Compat/REDISTRIBUTION.md.
"""
import argparse,gzip,hashlib,json,re,runpy,shutil,tarfile
from pathlib import Path

def sha(path):
    h=hashlib.sha256()
    with path.open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
    return h.hexdigest()

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--inputs',type=Path,required=True)
    p.add_argument('--out',type=Path,required=True)
    a=p.parse_args();repo=Path(__file__).resolve().parent.parent
    engine=runpy.run_path(str(repo/'packaging/prepare-windows-runtime.py'))
    if a.out.exists():p.error('Choose a new output directory')
    git=json.loads((a.inputs/'git-sources.json').read_text())
    deps=json.loads((a.inputs/'dependency-sources.json').read_text())
    if git['errors'] or deps['errors']:p.error('Source collection is incomplete')
    records=[dict(x,component=x['repository'],kind='git') for x in git['sources']]
    records += [dict(x,archive=x['filename'],kind='dependency') for x in deps['sources']]
    archives=a.out/'archives';archives.mkdir(parents=True);notices=a.out/'NOTICES';notices.mkdir()
    for x in records:
        src=a.inputs/'archives'/x['archive'];dest=archives/x['archive']
        if not src.is_file() or sha(src)!=x['sha256']:p.error('Invalid source input: '+str(src))
        if not dest.exists():shutil.copy2(src,dest)
    notice_index=[]
    for path in sorted(archives.iterdir()):
        if path.suffix=='.zip':continue # build files for Meson, no notices
        directory=notices/re.sub(r'\.(tar\.(gz|xz|bz2)|tgz)$','',path.name)
        directory.mkdir()
        with tarfile.open(path,'r:*') as t:
            for m in t.getmembers():
                parts=Path(m.name).parts[1:]
                base=Path(m.name).name.lower()
                is_notice=('licen' in base or base.startswith(('copying','copyright','notice')) or base in ('authors','authors.txt','ftl.txt','gplv2.txt')
                           or any(x.lower()=='licenses' for x in parts[:-1]))
                # Preserve NVIDIA's header copyright/permission notices as well.
                if path.name.startswith('NVIDIA--nvapi--') and base.endswith('.h'):is_notice=True
                if not (m.isfile() and is_notice):continue
                if m.size>8*1024*1024:raise ValueError('Unexpectedly large notice: '+m.name)
                if '..' in parts or Path(m.name).is_absolute():raise ValueError('Unsafe archive notice path')
                dst=directory.joinpath(*parts);dst.parent.mkdir(parents=True,exist_ok=True)
                dst.write_bytes(t.extractfile(m).read())
                notice_index.append({'archive':path.name,'source_path':m.name,'notice':str(dst.relative_to(a.out)),'sha256':sha(dst)})
    (a.out/'fpc-generated-revision.patch').write_text(FPC_REVISION)
    build=a.out/'penguin-packaging';build.mkdir()
    for file in ['prepare-windows-runtime.py','build-compat-make.sh','build-macos-pkg.py','collect-runtime-sources.py',
                 'assemble-compat-sources.py','runtime-sources.json','bootstrap-macos-ci.sh','install-macos.sh']:
        shutil.copy2(repo/'packaging'/file,build/file)
    shutil.copy2(repo/'Compat/REDISTRIBUTION.md',a.out/'REDISTRIBUTION.md')
    inventory={'schema':1,'profile':'penguin-windows-foss-2','upstream_runtime_sha256':engine['SHA256'],'sources':records,'notices':notice_index,
               'binary_exclusions':engine['EXCLUDE']}
    (a.out/'SOURCE-INDEX.json').write_text(json.dumps(inventory,indent=2)+'\n')
    (a.out/'README.md').write_text(README)
    (a.out/'SHA256SUMS').write_text(''.join(sha(x)+'  archives/'+x.name+'\n' for x in sorted(archives.iterdir())))
    # The lock names the archive, whose bytes do not depend on who makes it or when
    bundle=a.out.with_name(a.out.name+'.tar.gz')
    def plain(m):
        m.uid=m.gid=m.mtime=0;m.uname=m.gname='';return m
    with bundle.open('wb') as raw,gzip.GzipFile(filename='',mode='wb',fileobj=raw,compresslevel=1,mtime=0) as packed,\
         tarfile.open(fileobj=packed,mode='w') as t:
        t.add(a.out,a.out.name,filter=plain)
    release='v'+re.search(r'(\d+\.\d+\.\d+)',a.out.name).group(1)
    lock={'schema':1,'profile':inventory['profile'],'source_archive':bundle.name,'source_archive_sha256':sha(bundle),
          'source_index_sha256':sha(a.out/'SOURCE-INDEX.json'),'source_records':len(records),'notice_files':len(notice_index),
          'upstream_runtime_sha256':engine['SHA256'],'source_release':release,
          'source_url':'https://github.com/JuanFranG/Penguin-cpp/releases/download/'+release+'/'+bundle.name}
    (repo/'Compat/redistribution-lock.json').write_text(json.dumps(lock,indent=2)+'\n')
    print('Verified source records:',len(records),'unique archives:',len(list(archives.iterdir())),'notice files:',len(notice_index),flush=True)

FPC_REVISION='''diff --git a/utils/fpcm/revision.inc b/utils/fpcm/revision.inc
index c429afc4..e75b4f12 100644
--- a/utils/fpcm/revision.inc
+++ b/utils/fpcm/revision.inc
@@ -1 +1 @@
-'2025-11-26 hash d58cd12963'
+'2026-08-26 hash 2a105860'
'''
README='''# Penguin cpp - corresponding sources of the Windows environment (macOS)

This archive accompanies the COMPLETE macOS packages. SOURCE-INDEX.json lists
its archives with their exact revisions, checksums and original locations; every
checksum was verified before assembly. NOTICES/ preserves the license, copyright
and attribution files; each component retains its own license.

Penguin's own source is the tag of the release that you downloaded, on
https://github.com/JuanFranG/Penguin-cpp. It is built with Lazarus 3.8 and
FPC 3.2.4 rc2, both here; the only change to FPC's tree is its generated revision
string, fpc-generated-revision.patch.

## Layout and building

For each git entry, extract its archive, without its top directory, into its
`location` in a fresh directory. The engine is MetalSharp Wine 17.0
(Wine 12.0-rc1): its tree has the recipes in scripts/ (build-all.sh and the ones
that it runs) and docs/BUILDING.md. The Wine, FEX, Mullion, WineMetalGL,
WFDXCompat and MetalVulkan trees already contain their changes. MetalVulkan's
scripts/fetch-sources.sh says which of its patches go on VKD3D-Proton, dxil-spirv,
MoltenVK, SPIRV-Cross, DXVK's dxbc-spirv and DirectXShaderCompiler. MetalSharp
Wine's patches/mesa go on Mesa, for KosmicKrisp and Zink, which also takes zlib
1.3.1 through Mesa's wrap; patches/gst-plugins-bad go on that plugin set.
MetalCL's scripts build it with the LLVM 23.1.7, SPIRV-LLVM-Translator and
SPIRV-Headers that are here. The libraries are built by scripts/build-deps.sh,
which finds its downloads as downloads/<component>-<name>.

The LLVM-MinGW 20261104 builder and its MinGW-w64 cover the compiler that Penguin
includes. CMake, Meson, Ninja, Rust, zsh and Apple's SDK are build tools.

Do not run the upstream download and staging scripts without looking: that
project also offers proprietary components. packaging/prepare-windows-runtime.py
says what Penguin leaves out: Microsoft's installers and shader compilers, Mono,
Gecko and WebView2, Apple's Metal Shader Converter and D3DMetal with its cache,
the Linux engine for anticheat, and virtual reality. The packager renews the ad hoc
signatures. You may rebuild and replace any of these components: Penguin asks for no
vendor signature. The one exception is of NVIDIA's making: its DLSS library loads only
an NGX core (nvngx.dll) signed with a key that it is told to trust, which the
projects' ngx/signing folders explain how to change.

This is an experimental Windows x64 development environment, not full Windows or
game compatibility.
'''

if __name__=='__main__':main()
