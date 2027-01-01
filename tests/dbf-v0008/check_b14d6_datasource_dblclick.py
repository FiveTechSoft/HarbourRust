"""Windows B14D6: actual list-view mouse-message/modal route, temporary DBF.

The helper's cross-process memory buffer is used only for LVM_GETSUBITEMRECT
on the fixture's own child process; no pointer is sent to another app.
Linux --compile-only verifies PE64; the separate assembly mock runs on Linux.
"""
import argparse
import ctypes as c
from ctypes import wintypes as w
import os
from pathlib import Path
import struct
import subprocess
import tempfile
import time
from check_b14a_browse_grid import normalized
from check_b14d1_datasource_post import make_table

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
OPEN .T.
BIND .T. .T.
ORDER A B
END
"""
FLAGS = [
    "HR_DBF_ONLY", "HR_DBF_BROWSE", "HR_DBF_DATASOURCE_GUI",
    "HR_DBF_DATASOURCE_VIEWS", "HR_DBF_DATASOURCE_CELL_EDIT",
    "HR_DBF_DATASOURCE_DBLCLICK", "HR_DBF_DATASOURCE_CONTROLS",
    "HR_DBF_DATASOURCE_EDIT", "HR_DBF_DATASOURCE_POST",
    "HR_DBF_DATASOURCE_SYNC", "HR_DBF_DATASOURCE_PAGING",
]
TITLE = "B14D6 HarbourRust gate"
MODAL = "Editar celda"

class Driver:
    """Target only windows owned by this test's process id."""
    def __init__(self, proc):
        self.proc = proc
        self.user = c.WinDLL("user32", use_last_error=True)
        self.kernel = c.WinDLL("kernel32", use_last_error=True)
        self.callback = c.WINFUNCTYPE(w.BOOL, w.HWND, w.LPARAM)
        u, k = self.user, self.kernel
        self._sig(u.EnumWindows, [self.callback, w.LPARAM], w.BOOL)
        self._sig(u.EnumChildWindows, [w.HWND, self.callback, w.LPARAM], w.BOOL)
        self._sig(u.GetWindowThreadProcessId, [w.HWND, c.POINTER(w.DWORD)], w.DWORD)
        self._sig(u.IsWindowVisible, [w.HWND], w.BOOL)
        self._sig(u.GetWindowTextW, [w.HWND, w.LPWSTR, c.c_int], c.c_int)
        self._sig(u.GetClassNameW, [w.HWND, w.LPWSTR, c.c_int], c.c_int)
        self._sig(u.GetWindowRect, [w.HWND, c.POINTER(w.RECT)], w.BOOL)
        self._sig(u.PostMessageW, [w.HWND, w.UINT, w.WPARAM, w.LPARAM], w.BOOL)
        self._sig(u.SendMessageTimeoutW, [w.HWND, w.UINT, w.WPARAM, w.LPARAM, w.UINT, w.UINT, c.POINTER(c.c_size_t)], w.LPARAM)
        self._sig(k.OpenProcess, [w.DWORD, w.BOOL, w.DWORD], w.HANDLE)
        self._sig(k.CloseHandle, [w.HANDLE], w.BOOL)
        self._sig(k.VirtualAllocEx, [w.HANDLE, c.c_void_p, c.c_size_t, w.DWORD, w.DWORD], c.c_void_p)
        self._sig(k.VirtualFreeEx, [w.HANDLE, c.c_void_p, c.c_size_t, w.DWORD], w.BOOL)
        self._sig(k.WriteProcessMemory, [w.HANDLE, c.c_void_p, c.c_void_p, c.c_size_t, c.POINTER(c.c_size_t)], w.BOOL)
        self._sig(k.ReadProcessMemory, [w.HANDLE, c.c_void_p, c.c_void_p, c.c_size_t, c.POINTER(c.c_size_t)], w.BOOL)
        self.handle = k.OpenProcess(0x8 | 0x10 | 0x20, False, proc.pid)
        assert self.handle, f"OpenProcess: {c.get_last_error()}"

    @staticmethod
    def _sig(fn, args, result):
        fn.argtypes, fn.restype = args, result

    def close(self):
        self.kernel.CloseHandle(self.handle)

    def owns(self, hwnd):
        pid = w.DWORD()
        self.user.GetWindowThreadProcessId(hwnd, c.byref(pid))
        return pid.value == self.proc.pid

    def windows(self, parent=None):
        result = []
        @self.callback
        def collect(hwnd, _):
            if self.owns(hwnd) and self.user.IsWindowVisible(hwnd):
                result.append(hwnd)
            return True
        if parent is None:
            self.user.EnumWindows(collect, 0)
        else:
            self.user.EnumChildWindows(parent, collect, 0)
        return result

    def text(self, hwnd, child=False):
        buf = c.create_unicode_buffer(256)
        if child:
            # WM_GETTEXT, a system message, marshaled by user32.
            self.send(hwnd, 0xD, len(buf), c.addressof(buf))
        else:
            self.user.GetWindowTextW(hwnd, buf, len(buf))
        return buf.value

    def classname(self, hwnd):
        buf = c.create_unicode_buffer(128)
        self.user.GetClassNameW(hwnd, buf, len(buf))
        return buf.value.lower()

    def form(self, title):
        return next((h for h in self.windows() if self.text(h) == title), None)

    def until(self, predicate, label, timeout=12):
        end = time.monotonic() + timeout
        while time.monotonic() < end:
            assert self.proc.poll() is None, f"fixture terminated before {label}"
            value = predicate()
            if value:
                return value
            time.sleep(.05)
        raise AssertionError(f"timeout waiting for {label}")

    def send(self, hwnd, msg, wp=0, lp=0):
        assert self.owns(hwnd)
        out = c.c_size_t()
        assert self.user.SendMessageTimeoutW(hwnd, msg, wp, lp, 2, 3000, c.byref(out)), (
            f"SendMessageTimeoutW {msg:#x}", c.get_last_error()
        )
        return out.value

    def post(self, hwnd, msg, wp=0, lp=0):
        assert self.owns(hwnd)
        assert self.user.PostMessageW(hwnd, msg, wp, lp), (msg, c.get_last_error())

    def x(self, hwnd):
        rect = w.RECT()
        assert self.user.GetWindowRect(hwnd, c.byref(rect))
        return rect.left

    def dblclick(self, hwnd, row, col):
        assert col > 0  # LVM_GETSUBITEMRECT for an actual nonprimary subitem
        k = self.kernel
        rect = w.RECT(0, col, 0, 0)  # left=LVIR_BOUNDS; top=subitem
        n = c.sizeof(rect)
        adr = k.VirtualAllocEx(self.handle, None, n, 0x3000, 4)
        assert adr
        try:
            got = c.c_size_t()
            assert k.WriteProcessMemory(self.handle, adr, c.byref(rect), n, c.byref(got)) and got.value == n
            assert self.send(hwnd, 0x1000 + 56, row, adr)  # LVM_GETSUBITEMRECT
            assert k.ReadProcessMemory(self.handle, adr, c.byref(rect), n, c.byref(got)) and got.value == n
        finally:
            assert k.VirtualFreeEx(self.handle, adr, 0, 0x8000)
        x, y = (rect.left + rect.right) // 2, (rect.top + rect.bottom) // 2
        assert 0 <= x < 32768 and 0 <= y < 32768 and rect.right > rect.left and rect.bottom > rect.top
        lp = x | y << 16
        # Real ListView mouse messages; not a fake WM_NOTIFY pointer.
        for msg, wp in [(0x201, 1), (0x202, 0), (0x203, 1), (0x202, 0)]:
            self.post(hwnd, msg, wp, lp)

    def edit(self, hwnd, row, col, previous, replacement=None, views=()):
        self.dblclick(hwnd, row, col)
        self.finish_edit(previous, replacement, row, views)

    def finish_edit(self, previous, replacement=None, row=None, views=()):
        modal = self.until(lambda: self.form(MODAL), "cell editor")
        # The hit row, not the formerly selected one, must be synchronized
        # in both real ListViews before the editor can change any DBF byte.
        for view in views:
            selected = self.send(view, 0x1000 + 12, -1, 2)  # LVM_GETNEXTITEM / LVNI_SELECTED
            assert selected == row, ("modal opened on unsynchronized row", selected, row)
        children = self.windows(modal)
        edit, = [h for h in children if self.classname(h) == "edit"]
        assert self.text(edit, child=True).strip() == previous
        action = "Cancelar" if replacement is None else "Guardar"
        button, = [h for h in children if self.classname(h) == "button" and self.text(h, child=True) == action]
        if replacement is not None:
            buf = c.create_unicode_buffer(replacement)
            assert self.send(edit, 0xC, 0, c.addressof(buf))  # WM_SETTEXT
        self.post(button, 0xF5)  # BM_CLICK, asynchronous because it closes modal
        self.until(lambda: not self.form(MODAL), "editor close")

    def run(self, probe_direct=False):
        form = self.until(lambda: self.form(TITLE), "main form")
        def lists():
            visible = [h for h in self.windows(form) if self.classname(h) == "syslistview32"]
            return visible if len(visible) == 2 else None
        controls = self.until(lists, "both lists")
        browse, grid = sorted(controls, key=self.x)
        if probe_direct:
            button, = [h for h in self.windows(form) if self.classname(h) == "button"
                       and self.text(h, child=True) == "Probar editor directo"]
            self.post(button, 0xF5)
            self.finish_edit("TWO", "EDIT")
            self.post(form, 0x10)
            return
        self.edit(browse, 0, 1, "TWO", "EDIT", views=(browse, grid))  # indexed A -> physical row 2
        self.edit(grid, 1, 2, "Si", "No", views=(browse, grid))       # indexed B -> physical row 3
        self.edit(browse, 2, 1, "OLD", views=(browse, grid))          # cancel; preserve C -> physical row 1
        self.post(form, 0x10)                   # WM_CLOSE

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    p.add_argument("--mingw-bin", type=Path)
    p.add_argument("--compile-only", action="store_true")
    p.add_argument("--manual", action="store_true")
    p.add_argument("--trace", action="store_true",
                   help="Enable step markers in the original DataSource class")
    p.add_argument("--probe-direct", action="store_true",
                   help="Isolate the modal editor using a test button instead of NM_DBLCLK")
    a = p.parse_args()
    if os.name != "nt" and not a.compile_only:
        p.error("Windows native GUI gate needs Windows")
    env = os.environ.copy()
    if a.mingw_bin:
        m = a.mingw_bin.resolve()
        env["PATH"] = str(m) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(m / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14d6-") as tmp:
        d = Path(tmp)
        original = make_table([("C","OLD",True,30),("A","TWO",False,10),("B","NEW",True,20)])
        (d / "work.dbf").write_bytes(original)
        exe = d / "dblclick.exe"
        cmd = [str(a.compiler.resolve()), str(HERE / "b14d6_datasource_dblclick.prg"), str(exe), "--target=windows",
               "-I" + str(ROOT / "gui"), *["-D" + f for f in FLAGS]]
        cmd += ["--with=" + str(ROOT / "gui" / (m + ".prg")) for m in ("adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse")]
        if a.trace:
            cmd.append("-DHR_DBF_B14D6_TRACE")
        if a.probe_direct:
            cmd.append("-DHR_DBF_B14D6_PROBE_DIRECT")
        b = subprocess.run(cmd, cwd=d, env=env, capture_output=True, text=True, timeout=180)
        assert b.returncode == 0 and exe.is_file(), (b.stdout, b.stderr)
        pe = exe.read_bytes()
        off, = struct.unpack_from("<I", pe, 60)
        assert pe[:2] == b"MZ" and pe[off:off+6] == b"PE\0\0\x64\x86"
        if a.compile_only:
            print("PASS B14D6 PE64 compilation (Windows UI execution pending)")
            return
        if a.manual:
            if a.probe_direct:
                print("Click Probar editor directo; save/cancel. Close the main form.", flush=True)
            else:
                print("Double-click a nonprimary C/L cell in either view; save/cancel. Close the main form to finish.", flush=True)
            subprocess.run([str(exe)], cwd=d, env=env, check=True)
            print("Manual B14D6 session ended (results not automatically asserted).")
            return
        pr = subprocess.Popen([str(exe)], cwd=d, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        driver = None
        out = err = None
        try:
            driver = Driver(pr)
            driver.run(a.probe_direct)
            out, err = pr.communicate(timeout=12)
            assert pr.returncode == 0 and not err, (pr.returncode,out,err)
            if a.trace:
                print(out, end="")
            actual = "\n".join(line for line in out.splitlines()
                               if not line.strip().startswith("TRACE B14D6"))
            assert normalized(actual) == normalized(EXPECTED), out
            raw = (d / "work.dbf").read_bytes()
            expected = make_table([("C","OLD",True,30),("A","EDIT",False,10),
                                   ("B","NEW",a.probe_direct,20)])
            count, header, width = struct.unpack_from("<IHH", raw, 4)
            assert (count, header, width) == (3, 161, 13)
            assert raw[32:header] == original[32:header]
            assert raw[header:header+count*width] == expected[header:header+count*width], (
                raw[header:], expected[header:]
            )
        except Exception:
            # Capture before the temporary directory is deleted. Distinguish
            # a native exception/normal exit from a live modal timeout.
            rc = pr.poll()
            if rc is None:
                print("B14D6 diagnostic: fixture still active at failure; terminating for cleanup", flush=True)
                pr.kill()
            else:
                print(f"B14D6 diagnostic: native exit {rc} (0x{rc & 0xffffffff:08X})", flush=True)
            if out is None:
                out, err = pr.communicate(timeout=12)
            print("B14D6 stdout:", repr(out), flush=True)
            print("B14D6 stderr:", repr(err), flush=True)
            raise
        finally:
            if driver:
                driver.close()
            if pr.poll() is None:
                pr.kill()
                pr.communicate()
        if a.probe_direct:
            print("PASS B14D6 direct editor probe only (not a double-click approval)")
        else:
            print("PASS B14D6 native GUI (Browse C edit, Grid L edit, indexed maps, cancel, persisted bytes)")

if __name__ == "__main__":
    main()
