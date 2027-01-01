#Requires AutoHotkey v1.1.33+
#SingleInstance Ignore
#Persistent
#NoEnv
#Include %A_ScriptDir%\Vector.ahk
SetBatchLines, -1
CoordMode, Mouse, Screen
MouseGetPos, tx, ty
RT := RVSurface(360,"GoldenRatio Timer v3")
RVPlace(RT,tx,ty,180)
RT.left := 1500000, RT.running := 0, RT.shown := 1
RT.delay := DllCall("GetDoubleClickTime")
OnMessage(0x8051,"RTToggle")
SetTimer, RTLoop, 60
RTDraw()
return

#If RTHit()
$WheelUp::RTAdjust(1)
$WheelDown::RTAdjust(-1)
$RButton::RTReset()
$LButton::RTPress()
#If
RTLoop:
    RTDraw()
return
RTSingle:
    RTPlay()
return

RTNow() {
    return DllCall("GetTickCount64","Int64")
}
RTHit() {
    global RT
    if (!RT.shown || RT.editing || WinExist("GoldenRatio Radial v3 ahk_class AutoHotkeyGUI"))
        return 0
    return RVPoint(RT).r<=168
}
RTToggle(wParam,lParam,msg,hwnd) {
    global RT
    if (hwnd!=RT.hw || RT.editing)
        return
    RT.shown := !RT.shown
    RT.pending := 0
    SetTimer, RTSingle, Off
    if !RT.shown
        Gui, RV:Hide
    else {
        Gui, RV:Show, NA, GoldenRatio Timer v3
        RT.sig := ""
        RTDraw()
    }
    return 0
}
RTLeft() {
    global RT
    return RT.running ? Max(0,RT.deadline-RTNow()) : RT.left
}
RTSet(ms) {
    global RT
    RT.left := Max(0,Min(359999000,ms))
    RT.deadline := RTNow()+RT.left
    if !RT.left
        RT.running := 0
    RT.done := 0
    RTDraw()
}
RTAdjust(d) {
    global RT
    if (RVPoint(RT).r>115)
        return
    RT.pending := 0
    SetTimer, RTSingle, Off
    RTSet(RTLeft()+60000*d)
}
RTReset() {
    global RT
    RT.pending := 0, RT.running := 0
    SetTimer, RTSingle, Off
    RTSet(0)
}
RTPress() {
    global RT
    h := RVPoint(RT)
    if (h.r>115) {
        RT.drag := 1, RT.dx := h.mx-RT.x, RT.dy := h.my-RT.y
        return
    }
    if RT.pending {
        RT.pending := 0
        SetTimer, RTSingle, Off
        RTEdit()
    } else {
        RT.pending := 1
        SetTimer, RTSingle, % -RT.delay
    }
}
RTPlay() {
    global RT
    if !RT.pending
        return
    RT.pending := 0
    ms := RTLeft()
    if !ms
        return
    RT.running := !RT.running
    RTSet(ms)
}
RTEdit() {
    global RT
    RT.editing := 1
    Loop {
        InputBox, val, Timer, Enter minutes or MM:SS or HH:MM:SS,, 340,140
        if ErrorLevel
            break
        val := Trim(val)
        if RegExMatch(val,"^(\d{1,4})$",m)
            sec := m1*60
        else if RegExMatch(val,"^(\d{1,4}):([0-5]\d)$",m)
            sec := m1*60+m2
        else if RegExMatch(val,"^(\d{1,2}):([0-5]\d):([0-5]\d)$",m)
            sec := m1*3600+m2*60+m3
        else
            continue
        if (sec>359999)
            continue
        RT.running := 0
        RTSet(sec*1000)
        break
    }
    RT.editing := 0
}
RTDraw() {
    global RT
    Critical
    s := RT, ms := RTLeft()
    if (s.running && !ms) {
        s.running := 0, s.left := 0, s.done := 1, s.shown := 1
        Gui, RV:Show, NA, GoldenRatio Timer v3
        SoundPlay, *64
    }
    if !s.shown
        return
    h := RVPoint(s)
    if s.drag {
        if GetKeyState("LButton","P")
            s.x := h.mx-s.dx, s.y := h.my-s.dy
        else
            s.drag := 0
    }
    alpha := h.r<=168 || s.done ? 255 : 185
    sec := Ceil(ms/1000)
    sig := sec "|" s.running "|" s.done "|" s.x "|" s.y "|" alpha
    if (sig=s.sig)
        return
    s.sig := sig
    DllCall("gdiplus\GdipGraphicsClear","Ptr",s.g,"UInt",0)
    RVDot(s,0,0,336,0x77000000)
    RVArc(s,167,0,360,1,0xABFFFFFF)
    Loop, 60 {
        big := Mod(A_Index,5)=0
        RVLine(s,A_Index*6, big ? 140 : 151,159,big ? 2.8 : 1,0xFFFFFFFF)
    }
    angle := Mod(sec,3600)/10
    if (sec && !angle)
        angle := 360
    if sec {
        RVArc(s,165,-90,angle,5)
        RVLine(s,angle-90,108,161,1.3,0xFFFFFFFF)
    }
    txt := Format("{:02}:{:02}",Mod(sec//60,60),Mod(sec,60))
    if (sec>=3600)
        txt := Format("{:02}:",sec//3600) txt
    RVText(s,0,0,txt,sec>=3600 ? 44 : 68,"Segoe UI Light")
    if s.done
        RVText(s,0,60,"T I M E   U P",12)
    RVShow(s,alpha)
}
