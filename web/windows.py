# 윈도우용 실행 파일 하나로 묶기. 사용(프로젝트 맨 위 폴더에서): python web/windows.py <결과.exe> <작업 폴더>
# 원본 game/은 건드리지 않는다. 시험·도구를 뺀 복사본을 내보내고, 그림과 소리까지 exe 안에 모두 넣는다. 아이콘은 web/icon.ico
import glob, os, re, shutil, subprocess, sys
GODOT = os.environ.get("GODOT") or next((f for f in glob.glob(os.path.expanduser("~/Downloads/Godot_v4*/Godot_v4*_win64.exe")) if os.path.isfile(f)), "godot") # 다른 곳에 있으면 환경 변수 GODOT에 적는다
out, work = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
top = os.path.abspath("game")
if os.path.exists(work) and not os.path.exists(work + "/project.godot"):
    sys.exit("작업 폴더에 다른 것이 들어 있다: " + work)
shutil.rmtree(work, ignore_errors=True)
shutil.copytree(top, work, ignore=lambda d, names: [n for n in names if os.path.abspath(d) == top and n in ("test", "tools", "README.md", "export_presets.cfg")])
shutil.copy("web/icon.ico", work + "/icon.ico")
version = re.search(r'config/version="([^"]+)"', open("game/project.godot", encoding="utf-8").read()).group(1) + ".0"
open(work + "/export_presets.cfg", "w", encoding="utf-8").write('''[preset.0]

name="Windows"
platform="Windows Desktop"
runnable=true
export_filter="all_resources"
include_filter="*.json"
exclude_filter="icon.ico"

[preset.0.options]

binary_format/embed_pck=true
binary_format/architecture="x86_64"
debug/export_console_wrapper=0
texture_format/s3tc_bptc=true
application/modify_resources=true
application/icon="res://icon.ico"
application/file_version="%s"
application/product_version="%s"
application/product_name="니유 : The Eye Slayer"
application/file_description="니유 : The Eye Slayer"
''' % (version, version))
os.makedirs(os.path.dirname(out), exist_ok=True)
for args in (["--import"], ["--export-release", "Windows", out]):
    r = subprocess.run([GODOT, "--headless", "--path", work, *args], capture_output=True, text=True, encoding="utf-8", errors="replace")
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "ERROR" in l or "WARNING" in l]
    print(args[0], r.returncode, *bad[:8], sep="\n")
print("실행 파일 %.1fMB" % (os.path.getsize(out) / 1e6))
