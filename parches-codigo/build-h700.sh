#!/bin/bash
# Build H700 aarch64 de Sega Rally 2 PC Recomp. Requiere antes:
#  - scripts/setup.py --only system,venv,sr2-patcher,sdl3,pcrecomp,game
#    con los discos europeos en games/ISO (o games/Raw_Comparison ya creado
#    desde el exe/DLL parcheados del taller) -> generated/ + extern/
#  - libSDL3.so.0 propio (dummy+evdev orden SDL2+ALSA) en package/segarally2/libs.aarch64
# Uso: bash h700/build-h700.sh
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$ROOT/Sega_Rally_2_PC_Recomp"
SDLINC="${SDLINC:-$HOME/workspace/portmaster-opencmr2/work/build2/_deps/sdl3-src/include}"
SDLLIB="$ROOT/package/segarally2/libs.aarch64"
[ -d "$REPO/generated/pcrecomp/lift" ] || { echo "Falta generated/: levanta primero desde los discos (setup.py + build.py)"; exit 1; }
[ -d "$REPO/extern/pcrecomp" ] || { echo "Falta extern/pcrecomp: setup.py --only ...,pcrecomp,..."; exit 1; }
[ -s "$SDLLIB/libSDL3.so.0" ] || { echo "Falta libSDL3.so.0 propio en $SDLLIB"; exit 1; }
# stub GLESv2 para enlazar (en la RG lo da el blob Mali / Mesa)
mkdir -p "$ROOT/h700/stub"
if [ ! -s "$ROOT/h700/stub/libGLESv2.so" ]; then
  cat > "$ROOT/h700/stub/gles2_stub.c" <<'EOF'
/* Solo simbolos para enlazar; en la consola manda libGLESv2.so.2 real. */
#define S(n) void n(void){}
S(glBindTexture) S(glTexImage2D) S(glDisable) S(glEnable) S(glViewport)
S(glScissor) S(glClear) S(glClearColor) S(glClearDepthf) S(glDepthMask)
S(glDepthFunc) S(glBlendFunc) S(glCullFace) S(glFrontFace) S(glColorMask)
S(glDrawArrays) S(glDrawElements) S(glGenTextures) S(glDeleteTextures)
S(glTexParameteri) S(glTexParameterf) S(glTexSubImage2D) S(glReadPixels)
S(glPixelStorei) S(glGetString) S(glGetIntegerv) S(glGetFloatv)
S(glGetError) S(glFinish) S(glFlush) S(glActiveTexture) S(glBindBuffer)
S(glBufferData) S(glBufferSubData) S(glDeleteBuffers) S(glGenBuffers)
S(glVertexAttribPointer) S(glEnableVertexAttribArray) S(glDisableVertexAttribArray)
S(glCreateShader) S(glShaderSource) S(glCompileShader) S(glGetShaderiv)
S(glGetShaderInfoLog) S(glCreateProgram) S(glAttachShader) S(glBindAttribLocation)
S(glLinkProgram) S(glGetProgramiv) S(glGetProgramInfoLog) S(glUseProgram)
S(glGetUniformLocation) S(glUniform1i) S(glUniform1f) S(glUniform2f)
S(glUniform4f) S(glUniform4fv) S(glUniformMatrix4fv) S(glGenFramebuffers)
S(glBindFramebuffer) S(glFramebufferTexture2D) S(glGenRenderbuffers)
S(glBindRenderbuffer) S(glRenderbufferStorage) S(glFramebufferRenderbuffer)
S(glCheckFramebufferStatus) S(glBlendFuncSeparate) S(glDeleteFramebuffers)
S(glDeleteRenderbuffers) S(glDeleteProgram) S(glDeleteShader)
S(glTexParameteriv) S(glGenerateMipmap) S(glCompressedTexImage2D)
S(glCopyTexImage2D) S(glIsEnabled) S(glLineWidth) S(glPolygonOffset)
S(glSampleCoverage) S(glStencilFunc) S(glStencilMask) S(glStencilOp)
S(glClearStencil) S(glDepthRangef) S(glGetBooleanv) S(glGetTexParameteriv)
S(glGetFramebufferAttachmentParameteriv) S(glGetRenderbufferParameteriv)
S(glGetActiveUniform) S(glGetActiveAttrib) S(glGetAttribLocation)
S(glGetUniformfv) S(glGetUniformiv) S(glGetVertexAttribfv)
S(glGetVertexAttribiv) S(glGetVertexAttribPointerv) S(glIsBuffer)
S(glIsFramebuffer) S(glIsProgram) S(glIsRenderbuffer) S(glIsShader)
S(glIsTexture) S(glReleaseShaderCompiler) S(glShaderBinary)
S(glGetShaderPrecisionFormat) S(glUniform1iv) S(glUniform2iv)
S(glUniform3iv) S(glUniform4iv) S(glUniform1fv) S(glUniform2fv)
S(glUniform3fv) S(glUniformMatrix2fv) S(glUniformMatrix3fv)
S(glValidateProgram) S(glDetachShader) S(glGetAttachedShaders)
EOF
  aarch64-linux-gnu-gcc -shared -fPIC -Wl,-soname,libGLESv2.so.2 \
    -o "$ROOT/h700/stub/libGLESv2.so" "$ROOT/h700/stub/gles2_stub.c"
fi
cp "$ROOT/h700/hal_sdl3.c" "$REPO/platform/linux/hal_sdl3.c"
aarch64-linux-gnu-gcc -std=gnu11 -O1 -c "$ROOT/h700/glibc-compat.c" -o "$ROOT/h700/glibc-compat.o"
make -C "$REPO/platform/linux" -j"$(nproc)" \
  CC=aarch64-linux-gnu-gcc \
  OUT="$REPO/build/h700" \
  FAST=1 GAMEHLE=1 ENHANCED=0 CORRECTED=1 HOSTOPT="-O1 -DSR2_H700_GLES -Dfmod=sr2_fmod_compat" LIFTDEF="-DRECOMP_LOOKUP_INLINE -Dfmod=sr2_fmod_compat" \
  GUEST="-DRECOMP_GUEST_WINDOW=0x8000000u" \
  SDL="-I$SDLINC" \
  LIBS="$ROOT/h700/glibc-compat.o -L$SDLLIB -l:libSDL3.so.0 -L$ROOT/h700/stub -lGLESv2 -lpthread -lm -ldl -Wl,--allow-shlib-undefined -Wl,-rpath,'\$\$ORIGIN/libs.aarch64'"
cp "$REPO/build/h700/sr2" "$ROOT/package/segarally2/sr2.aarch64"
mkdir -p "$ROOT/package/segarally2/mods"
cp "$REPO"/build/h700/mods/*.so "$ROOT/package/segarally2/mods/"
aarch64-linux-gnu-strip "$ROOT/package/segarally2/sr2.aarch64" "$ROOT"/package/segarally2/mods/*.so
echo "OK: package/segarally2/sr2.aarch64 + mods/"
aarch64-linux-gnu-readelf -d "$ROOT/package/segarally2/sr2.aarch64" | grep -E "NEEDED|RPATH|RUNPATH"
