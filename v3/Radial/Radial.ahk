; Radial 3.1 | AutoHotkey v1.1.33+ Unicode
#SingleInstance Force
#Include %A_LineFile%\..\Vector.ahk
#If
SC029 & r::
    RWToggle()
    KeyWait, r
return
SC029 & s::
    RWClose()
    RWTimer()
    KeyWait, s
return
#If RWActive()
$Esc::RWClose()
$RButton::RWClose()
$LButton::RWClick()
$WheelUp::RWScroll(1)
$WheelDown::RWScroll(-1)
#If
RWLoop:
    RWTick()
return

RWActive() {
    global RW
    return IsObject(RW)
}
RWTimer() {
    SplitPath, A_LineFile,, dir
    static starting := 0
    Critical
    ; FindWindow includes hidden top-level windows, independent of title match mode.
    id := DllCall("FindWindowW","WStr","AutoHotkeyGUI","WStr","GoldenRatio Timer v3","Ptr")
    if id {
        previous := A_DetectHiddenWindows
        DetectHiddenWindows, On
        PostMessage, 0x8051,0,0,, ahk_id %id%
        DetectHiddenWindows, %previous%
        starting := 0
        return
    }
    now := DllCall("GetTickCount64","Int64")
    if (now<starting)
        return
    starting := now+1500
    if (A_IsCompiled || !FileExist(dir "\Timer.ahk")) {
        MsgBox, 48, Radial, Run the uncompiled Radial.ahk with Timer.ahk beside it.
        return
    }
    Run, "%A_AhkPath%" "%dir%\Timer.ahk", %dir%, UseErrorLevel
    if ErrorLevel
        MsgBox, 48, Radial, Could not start Timer.ahk.
}
RWToggle() {
    global RW
    Critical
    if RWActive()
        return RWClose()
    target := WinExist("A")
    WinGet, app, ProcessName, ahk_id %target%
    SplitPath, A_LineFile,, dir
    ini := dir "\Radial.ini"
    CoordMode, Mouse, Screen
    MouseGetPos, mx, my
    w := RVSurface(704,"GoldenRatio Radial v3")
    ; Fit only the visible wheel and the side used by the rotating Paste fan.
    RVPlace(w,mx,my,251)
    w.target := target, w.app := app, w.ini := ini
    for key,def in {Gesture:1,FadeIn:180,FadeOut:180,FanFade:155,Dwell:260,Opacity:255,Rotation:0,StepDegrees:45,RotateMs:200} {
        IniRead, value, %ini%, Display, %key%, %def%
        w[key] := Max(0,value+0)
    }
    w.Rotation := Mod(w.Rotation,8)
    w.goal := w.angle := w.Rotation*45
    w.StepDegrees := Min(90,Max(1,w.StepDegrees))
    RWFit(w,mx,my)
    w.layers := [["Timer","Copy","Paste","","Save","Undo","Zoom","Settings"],["Print","Duplicate","Lock","","Hide","Group","Align","Export"],["Find","Replace","SelectAll","","End","Home","Next","Previous"]]
    w.icons := [[0xE916,0xE8C8,0xE77F,0,0xE74E,0xE7A7,0xE71E,0xE713],[0xE749,0xE8C8,0xE72E,0,0xED1A,0xE902,0xE8E4,0xEDE1],[0xE721,0xE8AB,0xE8B3,0,0xE74B,0xE80F,0xE76C,0xE76B]]
    w.pastes := ["Plain","Formatted","InPlace","AsLink"]
    w.layer := 1, w.dots := [1,0,0], w.start := A_TickCount
    w.armed := RVPoint(w).r<94, w.over := 0, w.fan := 0, w.alpha := 0
    RW := w
    SetTimer, RWLoop, 16
    RWTick()
}
RWFit(w,mx,my) {
    ; Allow the transparent part of the window to extend beyond the monitor.
    angle := w.Rotation*45
    SysGet, monitors, MonitorCount
    Loop, %monitors% {
        SysGet, m, MonitorWorkArea, %A_Index%
        if (mx<mLeft || mx>=mRight || my<mTop || my>=mBottom)
            continue
        Loop, 121 {
            a := angle+A_Index-61
            dx := Round(340*RVC(a)), dy := Round(340*RVS(a))
            w.x := Max(mLeft-352-dx,Min(mRight-352-dx,w.x))
            w.y := Max(mTop-352-dy,Min(mBottom-352-dy,w.y))
        }
        break
    }
}
RWHit(w) {
    h := RVPoint(w)
    rel := Mod(h.a+720-Mod(w.angle,360),360)
    h.slot := Mod(Floor((rel+112.5)/45),8)+1
    h.main := h.r>=94 && h.r<=226 ? h.slot : 0
    t := Mod(rel+180,360)-180
    h.sub := (h.r>226 && Abs(t)<60) ? Floor((t+60)/30)+1 : 0
    return h
}
RWAnimate(w) {
    if !w.moving
        return
    elapsed := DllCall("GetTickCount64","Int64")-w.motionStart
    t := Min(1,elapsed/Max(1,w.RotateMs))
    ease := 1-(1-t)**3
    w.angle := w.origin+(w.goal-w.origin)*ease
    w.x := Round(w.x0+(w.x1-w.x0)*ease)
    w.y := Round(w.y0+(w.y1-w.y0)*ease)
    if (t>=1) {
        w.moving := 0
        w.angle := w.goal := w.Rotation*45
    }
}
RWScroll(dir) {
    global RW
    Critical
    w := RW
    if (!IsObject(w) || w.closing)
        return
    h := RWHit(w)
    if (h.r<94) {
        ; Keep the destination unwrapped so a 315 -> 0 turn continues clockwise.
        w.origin := w.angle, w.goal += dir*w.StepDegrees
        w.Rotation := Mod(Mod(w.goal,360)+360,360)/45
        w.x0 := w.x, w.y0 := w.y
        RVPlace(w,w.x+352,w.y+352,251)
        RWFit(w,h.mx,h.my)
        w.x1 := w.x, w.y1 := w.y
        w.x := w.x0, w.y := w.y0
        w.motionStart := DllCall("GetTickCount64","Int64"), w.moving := 1
        ini := w.ini
        IniWrite, % w.Rotation, %ini%, Display, Rotation
        if ErrorLevel
            SoundBeep, 420, 80
    } else if (h.main=4) {
        w.layer := Mod(w.layer-1+dir+3,3)+1
    } else
        return
    w.fan := 0, w.over := 0, w.armed := h.r<94
    RWTick()
}
RWFan(w) {
    w.fan := 1, w.fanStart := A_TickCount
}
RWClick() {
    global RW
    Critical
    w := RW
    if (!IsObject(w) || w.closing)
        return
    h := RWHit(w)
    if (w.fan && h.sub && h.r<=340)
        return RWClose(w.pastes[h.sub])
    if (h.main=4)
        return
    if !h.main
        return RWClose()
    action := w.layers[w.layer][h.main]
    if (action="Paste")
        RWFan(w)
    else
        RWClose(action)
}
RWTick() {
    global RW
    Critical
    w := RW
    if !IsObject(w)
        return
    now := A_TickCount
    if w.closing {
        w.alpha := Max(0,w.from*(1-(now-w.closed)/Max(1,w.FadeOut)))
        if (w.alpha<=0) {
            SetTimer, RWLoop, Off
            RW := ""
            RVFree(w)
            RWSend(w)
        } else
            RVShow(w,w.alpha)
        return
    }
    if !WinActive("ahk_id " w.target)
        return RWClose()
    RWAnimate(w)
    h := RWHit(w)
    if (h.r<94)
        w.fan := 0, w.armed := 1
    if (h.main && h.main!=3)
        w.fan := 0
    if (w.over!=h.main)
        w.over := h.main, w.entered := now
    if (w.layer=1 && h.main=3 && !w.fan && now-w.entered>=w.Dwell)
        RWFan(w)
    if (w.armed && w.Gesture && h.r>226) {
        if w.fan {
            if (h.sub && h.r>=340)
                return RWClose(w.pastes[h.sub])
        } else if (h.slot!=4) {
            action := w.layers[w.layer][h.slot]
            if (action="Paste")
                RWFan(w)
            else
                return RWClose(action)
        }
    }
    if (h.r>226 && !w.fan)
        w.armed := 0
    w.alpha := Round(Min(255,w.Opacity)*Min(1,(now-w.start)/Max(1,w.FadeIn)))
    hot := h.main=4 ? 0 : h.main
    sub := w.fan ? h.sub : 0
    fade := w.fan ? Min(1,(now-w.fanStart)/Max(1,w.FanFade)) : 0
    level := hot ? Min(1,(now-w.entered)/120) : 0
    sig := w.layer "|" w.angle "|" w.x "|" w.y "|" hot "|" sub "|" fade "|" level
    Loop, 3 {
        i := A_Index
        w.dots[i] := i=w.layer ? Min(1,w.dots[i]+0.11) : Max(0,w.dots[i]-0.11)
        sig .= "|" w.dots[i]
    }
    if (sig!=w.sig) {
        w.sig := sig
        RWPaint(w,hot,sub,fade,level)
    } else if (w.previous=w.alpha)
        return
    w.previous := w.alpha
    RVShow(w,w.alpha)
}
RWPaint(w,hot,sub,fade,level) {
    DllCall("gdiplus\GdipGraphicsClear","Ptr",w.g,"UInt",0)
    rot := w.angle
    RVDot(w,0,0,188,0x64000000)
    RVArc(w,160,rot+67.5,315,132,0x73000000)
    RVArc(w,226,rot+67.5,315,1.2,0xDFFFFFFF)
    RVArc(w,94,0,360,1,0x99FFFFFF)
    RVText(w,0,0,Chr(0xE72C),24,"Segoe MDL2 Assets")
    Loop, 8 {
        i := A_Index, a := rot-90+(i-1)*45
        RVLine(w,a-22.5,94,226)
        if (i=4)
            continue
        z := hot=i ? level : 0
        if z
            RVArc(w,225,a-22,44,1+3*z)
        x := 159*RVC(a), y := 159*RVS(a)
        RVText(w,x,y-9,Chr(w.icons[w.layer][i]),19+Round(4*z),"Segoe MDL2 Assets")
        txt := w.layers[w.layer][i]
        StringUpper, txt, txt
        RVText(w,x,y+14,txt,11,"Segoe UI Semibold")
    }
    Loop, 3 {
        a := -135+(A_Index-2)*7
        z := w.dots[A_Index]
        RVDot(w,244*RVC(a),244*RVS(a),4+6*z,(Round(128+127*z)<<24)|0xFFFFFF)
    }
    if !w.fan
        return
    ink := (Round(255*fade)<<24)|0xFFFFFF
    RVArc(w,287,rot-60,120,98,Round(190*fade)<<24)
    RVArc(w,336,rot-60,120,1,ink)
    Loop, 5
        RVLine(w,rot-60+(A_Index-1)*30,238,336,1,ink)
    for i,txt in ["PLAIN TEXT","FORMATTED","IN PLACE","AS LINK"] {
        a := rot-45+(i-1)*30
        if (sub=i)
            RVArc(w,335,a-15,30,4,ink)
        RVText(w,287*RVC(a),287*RVS(a),txt,sub=i ? 12 : 10,"Segoe UI Semibold",ink)
    }
}
RWClose(action:="") {
    global RW
    Critical
    if (!IsObject(RW) || RW.closing)
        return
    RW.closing := 1, RW.closed := A_TickCount, RW.from := RW.alpha, RW.action := action
}
RWSend(w) {
    action := w.action
    if (action="" || !WinActive("ahk_id " w.target))
        return
    ini := w.ini
    if (action="Timer")
        return RWTimer()
    if (action="Settings") {
        Run, notepad.exe "%ini%"
        return
    }
    app := w.app
    IniRead, keys, %ini%, Default, %action%, DISABLED
    IniRead, keys, %ini%, %app%, %action%, %keys%
    if (keys="DISABLED" || keys="")
        return
    if (keys="PLAIN") {
        if !DllCall("IsClipboardFormatAvailable","UInt",13) {
            SoundBeep, 500, 60
            return
        }
        txt := Clipboard
        if WinActive("ahk_id " w.target)
            SendInput, {Text}%txt%
    } else {
        if WinActive("ahk_id " w.target)
            SendInput, %keys%
    }
}
