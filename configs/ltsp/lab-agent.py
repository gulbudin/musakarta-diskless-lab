#!/usr/bin/env python3
"""
Diskless Lab Client Control Agent
SMP Muhammadiyah 1 Jakarta
Handles: Remote launch SPMB & MyCBT, Screen Lock / Unlock, Close, Reboot, Poweroff, Live Screen Capture
"""

import http.server
import socketserver
import subprocess
import json
import os
import glob
import time
from PIL import Image, ImageDraw, ImageFont

PORT = 9898

def find_user_and_env():
    uname = "tamu-lab"
    uid = "1002"
    xauth = None
    bus = None

    for uid_dir in glob.glob('/run/user/[0-9]*'):
        candidate_uid = os.path.basename(uid_dir)
        if candidate_uid in ('0', '123'):
            continue
        candidate_bus = os.path.join(uid_dir, 'bus')
        if os.path.exists(candidate_bus):
            uid = candidate_uid
            bus = candidate_bus
            try:
                import pwd
                uname = pwd.getpwuid(int(uid)).pw_name
            except Exception:
                pass
            break

    candidates = (
        glob.glob(f'/run/user/{uid}/.mutter-Xwaylandauth.*') +
        glob.glob(f'/run/user/{uid}/gdm/Xauthority') +
        glob.glob(f'/run/user/{uid}/.Xauthority') +
        glob.glob(f'/home/{uname}/.Xauthority') +
        glob.glob('/var/run/gdm3/*') +
        glob.glob('/tmp/serverauth.*')
    )
    for c in candidates:
        if os.path.exists(c) and os.path.getsize(c) > 0:
            xauth = c
            break

    env = {
        'DISPLAY': ':0',
        'XDG_RUNTIME_DIR': f'/run/user/{uid}',
    }
    if bus:
        env['DBUS_SESSION_BUS_ADDRESS'] = f'unix:path={bus}'
    if xauth:
        env['XAUTHORITY'] = xauth

    return uname, uid, env

def capture_screen():
    screen_file = '/tmp/lab_screen.png'
    raw_xwd = '/tmp/lab_screen.xwd'
    uname, uid, env_vars = find_user_and_env()

    env_str = " ".join([f"{k}='{v}'" for k, v in env_vars.items()])

    # Method 1: xwd capture
    for run_cmd in [
        f"xwd -root -display :0 -silent -out {raw_xwd}",
        f"sudo -u {uname} env {env_str} xwd -root -silent -out {raw_xwd}"
    ]:
        try:
            if os.path.exists(raw_xwd):
                os.remove(raw_xwd)
            subprocess.run(run_cmd, shell=True, timeout=2)
            if os.path.exists(raw_xwd) and os.path.getsize(raw_xwd) > 1000:
                im = Image.open(raw_xwd)
                im = im.convert('RGB')
                im.thumbnail((640, 360))
                im.save(screen_file, 'PNG', optimize=True)
                os.remove(raw_xwd)
                return screen_file
        except Exception:
            pass

    # Method 2: gdbus GNOME Shell Screenshot
    try:
        if os.path.exists(screen_file):
            os.remove(screen_file)
        cmd = (
            f"sudo -u {uname} env {env_str} "
            f"gdbus call --session --dest org.gnome.Shell.Screenshot "
            f"--object-path /org/gnome/Shell/Screenshot "
            f"--method org.gnome.Shell.Screenshot.Screenshot false false {screen_file}"
        )
        subprocess.run(cmd, shell=True, timeout=2)
        if os.path.exists(screen_file) and os.path.getsize(screen_file) > 1000:
            im = Image.open(screen_file)
            im.thumbnail((640, 360))
            im.save(screen_file, 'PNG', optimize=True)
            return screen_file
    except Exception:
        pass

    # Method 3: Fallback real-time status card
    try:
        img = Image.new('RGB', (640, 360), color=(15, 23, 42))
        draw = ImageDraw.Draw(img)
        draw.rectangle([(0, 0), (640, 48)], fill=(30, 41, 59))
        draw.text((20, 16), "SMP MUHAMMADIYAH 1 JAKARTA - LAB DISKLESS", fill=(255, 255, 255))
        
        app_name = get_running_app()
        host = os.uname().nodename
        
        draw.text((40, 100), f"Host: {host}", fill=(148, 163, 184))
        draw.text((40, 140), f"User: {uname}", fill=(148, 163, 184))
        draw.text((40, 180), f"Aplikasi Aktif: {app_name}", fill=(56, 189, 248))
        draw.text((40, 240), f"Status: Sesi Aktif ({time.strftime('%H:%M:%S')})", fill=(74, 222, 128))
        
        img.save(screen_file, 'PNG')
        return screen_file
    except Exception:
        return None

def get_running_app():
    ps_out = subprocess.getoutput('ps aux')
    if 'musakarta-lockscreen' in ps_out:
        return 'Layar Terkunci (Locked)'
    elif 'musakarta-exambrowser --mode=spmb' in ps_out or 'cbtspmb' in ps_out:
        return 'ExamBrowser SPMB'
    elif 'musakarta-exambrowser --mode=mycbt' in ps_out or 'mycbt' in ps_out:
        return 'ExamBrowser MyCBT'
    elif 'musakarta-exambrowser' in ps_out:
        return 'ExamBrowser Aktif'
    elif 'chrome' in ps_out:
        return 'Google Chrome'
    return 'Desktop (Idle)'

class LabAgentHandler(http.server.BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def send_cors(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_cors()
        self.end_headers()

    def do_GET(self):
        try:
            if self.path == '/ping':
                self.send_response(200)
                self.send_cors()
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                data = {'status': 'ok', 'hostname': os.uname().nodename}
                self.wfile.write(json.dumps(data).encode())

            elif self.path == '/status':
                self.send_response(200)
                self.send_cors()
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                uname, _, _ = find_user_and_env()
                data = {
                    'hostname': os.uname().nodename,
                    'app': get_running_app(),
                    'user': uname
                }
                self.wfile.write(json.dumps(data).encode())

            elif self.path == '/screenshot':
                screen_file = capture_screen()
                if screen_file and os.path.exists(screen_file):
                    self.send_response(200)
                    self.send_cors()
                    self.send_header('Content-Type', 'image/png')
                    self.send_header('Cache-Control', 'no-cache, no-store, must-revalidate')
                    self.end_headers()
                    with open(screen_file, 'rb') as f:
                        self.wfile.write(f.read())
                else:
                    self.send_response(404)
                    self.send_cors()
                    self.end_headers()
            else:
                self.send_response(404)
                self.send_cors()
                self.end_headers()
        except (BrokenPipeError, ConnectionResetError):
            pass

    def do_POST(self):
        try:
            self.send_response(200)
            self.send_cors()
            self.send_header('Content-Type', 'application/json')
            self.end_headers()

            res = {'status': 'ok'}
            uname, uid, env_vars = find_user_and_env()
            env_str = " ".join([f"{k}='{v}'" for k, v in env_vars.items()])

            if self.path == '/lock':
                lock_script = "/usr/local/bin/musakarta-lockscreen.py"
                if not os.path.exists(lock_script):
                    lock_script = "/etc/ltsp/musakarta-lockscreen.py"
                cmd = (
                    f"pkill -u {uname} -9 -f musakarta-lockscreen 2>/dev/null; "
                    f"sudo -u {uname} env {env_str} nohup python3 {lock_script} >/tmp/lock.log 2>&1 &"
                )
                subprocess.Popen(cmd, shell=True)
                res['action'] = 'locked'

            elif self.path == '/unlock':
                cmd = (
                    f"pkill -u {uname} -9 -f musakarta-lockscreen 2>/dev/null; "
                    f"pkill -9 -f musakarta-lockscreen 2>/dev/null"
                )
                subprocess.run(cmd, shell=True)
                res['action'] = 'unlocked'

            elif self.path == '/open/spmb':
                cmd = (
                    f"pkill -u {uname} -f chrome 2>/dev/null; "
                    f"pkill -u {uname} -f musakarta-exambrowser 2>/dev/null; "
                    f"sudo -u {uname} env {env_str} nohup /opt/musakarta-exambrowser/musakarta-exambrowser --mode=spmb >/tmp/exambro_spmb.log 2>&1 &"
                )
                subprocess.Popen(cmd, shell=True)
                res['action'] = 'opened_spmb'

            elif self.path == '/open/mycbt':
                cmd = (
                    f"pkill -u {uname} -f chrome 2>/dev/null; "
                    f"pkill -u {uname} -f musakarta-exambrowser 2>/dev/null; "
                    f"sudo -u {uname} env {env_str} nohup /opt/musakarta-exambrowser/musakarta-exambrowser --mode=mycbt >/tmp/exambro_mycbt.log 2>&1 &"
                )
                subprocess.Popen(cmd, shell=True)
                res['action'] = 'opened_mycbt'

            elif self.path == '/close':
                cmd = (
                    f"pkill -u {uname} -9 -f chrome 2>/dev/null; "
                    f"pkill -u {uname} -9 -f musakarta-exambrowser 2>/dev/null; "
                    f"pkill -u {uname} -9 -f zenity 2>/dev/null; "
                    f"pkill -u {uname} -9 -f musakarta-lockscreen 2>/dev/null"
                )
                subprocess.run(cmd, shell=True)
                res['action'] = 'closed'

            elif self.path == '/restart':
                subprocess.Popen("sleep 1 && systemctl reboot", shell=True)
                res['action'] = 'restarting'

            elif self.path == '/exec':
                try:
                    content_len = int(self.headers.get('Content-Length', 0))
                    post_body = self.rfile.read(content_len)
                    payload = json.loads(post_body.decode('utf-8'))
                    exec_cmd = payload.get('cmd', '')
                    out = subprocess.getoutput(exec_cmd)
                    res['action'] = 'executed'
                    res['output'] = out
                except Exception as e:
                    res['error'] = str(e)

            elif self.path == '/shutdown':
                subprocess.Popen("sleep 1 && systemctl poweroff", shell=True)
                res['action'] = 'shutting_down'

            self.wfile.write(json.dumps(res).encode())
        except (BrokenPipeError, ConnectionResetError):
            pass

class ThreadedHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True

if __name__ == '__main__':
    server = ThreadedHTTPServer(("", PORT), LabAgentHandler)
    server.serve_forever()
