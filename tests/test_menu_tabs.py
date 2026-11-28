import os, pty, sys, time, select, re
repo = sys.argv[1]
keys = sys.argv[2].encode().decode('unicode_escape').encode('latin1')
installed = sys.argv[3] if len(sys.argv) > 3 else ""
cmd = f'cd {repo}; SCRIPT_DIR={repo}; source lib/registry.sh; source lib/menu.sh; INSTALLED="{installed}"; r=$(interactive_menu 2>/dev/null); echo "RESULT=[$r]"'
pid, fd = pty.fork()
if pid == 0:
    os.execvp("bash", ["bash", "-c", cmd])
out = b""
def drain(t=0.4):
    global out
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try: out += os.read(fd, 65536)
            except OSError: return
drain(0.8)
for k in re.findall(rb'\x1b\[[A-D]|.', keys, re.S):
    os.write(fd, k); drain(0.15)
drain(0.8)
m = re.search(rb'RESULT=\[(.*?)\]', out)
print(m.group(1).decode().strip() if m else "SEM RESULTADO")
