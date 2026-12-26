; GoldenRatio | Radial 2.0 | AutoHotkey v1.1.33+ Unicode
; Run standalone OR include once at the bottom of GoldenRatio.
#If
SC029 & r::
    GRWheelToggle()
    KeyWait, r
return

#If GRWheelActive()
$LButton::
    GRWheelClick()
    KeyWait, LButton
return
$RButton::
    GRWheelCancel()
    KeyWait, RButton
return
Esc::GRWheelCancel()
#If

GRWheelTimer:
    GRWheelTick()
return

GRWheelActive() {
    global GRW
    return IsObject(GRW) && GRW.live
}

GRWheelToggle() {
    global GRW
    Critical
    if GRWheelActive() {
        GRWheelCancel()
        return
    }
    CoordMode, Mouse, Screen
    MouseGetPos, mx, my
    target := WinExist("A")
    WinGet, app, ProcessName, ahk_id %target%
    dir := A_ScriptDir . "\Radial"
    if !FileExist(dir . "\Flight.dat")
        dir := A_ScriptDir
    ini := dir . "\Radial.ini"
    file := FileOpen(dir . "\Flight.dat", "r")
    if (!IsObject(file) || file.Length != 122167392 || !FileExist(ini)) {
        MsgBox, 48, Radial, Keep Flight.dat and Radial.ini together next to the script or in its Radial subfolder.
        return
    }
    file.Pos := 0
    GRW := {live:0, target:target, app:app, ini:ini, images:[], fan:0, amount:0, over:0, sub:0, visited:0, closing:0, blocked:0, lastDraw:"", action:""}
    w := GRW
    for key, def in {FadeIn:180, FadeOut:220, FanFade:155, Dwell:260, Opacity:245} {
        IniRead, n, %ini%, Display, %key%, %def%
        w[key] := Max(1, Min(3000, n+0))
    }
    w.Opacity := Min(255,w.Opacity)
    SysGet, count, MonitorCount
    Loop, %count% {
        SysGet, area, MonitorWorkArea, %A_Index%
        if (mx>=areaLeft && mx<areaRight && my>=areaTop && my<areaBottom)
            break
    }
    w.x := Max(areaLeft,Min(mx-248,areaRight-768))
    w.y := Max(areaTop,Min(my-342,areaBottom-684))
    w.px := mx-w.x-248
    w.py := my-w.y-342
    w.armed := (w.px*w.px+w.py*w.py<11025)
    w.level := 0
    w.stream := file
    IniRead, gesture, %ini%, Display, Gesture, 1
    w.gesture := gesture+0
    Loop, 5 {
        b := GRWheelSurface(A_Index=5 ? 320 : 768,A_Index=5 ? 320 : 684)
        w.images.Push(b)
        if (!b.bits || !b.old || (A_Index<3 && file.RawRead(b.bits+0,2101248)!=2101248)) {
            GRWheelFree()
            MsgBox, 48, Radial, Could not load the drawing surfaces.
            return
        }
    }

    Gui, GRRadial:New, +AlwaysOnTop -Caption +ToolWindow +E0x8080020 -DPIScale +Hwndhw
    w.hw := hw
    Gui, GRRadial:Show, % "NA x" w.x " y" w.y " w768 h684", GoldenRatio Radial
    w.live := 1
    w.start := w.last := A_TickCount
    w.alpha := 0
    SetTimer, GRWheelTimer, 15
}

GRWheelSurface(width,height) {
    VarSetCapacity(info,40,0)
    NumPut(40,info,0,"UInt")
    NumPut(width,info,4,"Int")
    NumPut(-height,info,8,"Int")
    NumPut(1,info,12,"UShort")
    NumPut(32,info,14,"UShort")
    dc := DllCall("gdi32\CreateCompatibleDC","Ptr",0,"Ptr")
    bits := 0
    bmp := DllCall("gdi32\CreateDIBSection","Ptr",dc,"Ptr",&info,"UInt",0,"PtrP",bits,"Ptr",0,"UInt",0,"Ptr")
    old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
    return {dc:dc,bmp:bmp,bits:bits,old:old}
}

GRWheelFree() {
    global GRW
    SetTimer, GRWheelTimer, Off
    GRW.live := 0
    GRW.stream.Close()
    Gui, GRRadial:Destroy
    for i, b in GRW.images {
        DllCall("gdi32\SelectObject","Ptr",b.dc,"Ptr",b.old)
        DllCall("gdi32\DeleteObject","Ptr",b.bmp)
        DllCall("gdi32\DeleteDC","Ptr",b.dc)
    }
    GRW.images := []
}

GRWheelHit(w) {
    CoordMode, Mouse, Screen
    MouseGetPos, px, py
    x := px-w.x-248
    y := py-w.y-342
    return GRWheelAt(x,y)
}

GRWheelAt(x,y) {
    r := Sqrt(x*x+y*y)
    a := DllCall("msvcrt\atan2","Double",y,"Double",x,"Double")*57.295779513
    main := (r>=105 && r<=226) ? Mod(Floor((a+472.5)/45),8)+1 : 0
    x -= 160
    d := Sqrt(x*x+y*y)
    t := DllCall("msvcrt\atan2","Double",y,"Double",x,"Double")*57.295779513
    sub := (d>=135 && d<=324 && Abs(t)<80) ? Floor((t+80)/40)+1 : 0
    return {x:x+160,y:y,r:r,d:d,a:a,t:t,main:main, sub:sub, back:(d<135 && x>0 && Abs(t)<80), center:(r<105)}
}

GRWheelTrack(w,h) {
    dx := h.x-w.px
    dy := h.y-w.py
    steps := Max(1,Ceil(Sqrt(dx*dx+dy*dy)/5))
    ox := w.px
    oy := w.py
    w.px := h.x
    w.py := h.y
    if !w.gesture
        return
    Loop, %steps% {
        q := GRWheelAt(ox+dx*A_Index/steps,oy+dy*A_Index/steps)
        if w.fan {
            if (q.d<135) {
                w.armed := 1
                if (q.center || (w.visited && (q.back || q.main=3))) {
                    w.fan := 0
                    w.blocked := 1
                    w.armed := q.center
                    w.sub := 0
                    return
                }
            }
            if q.sub
                w.visited := 1
            if (q.d>324 && w.armed) {
                w.armed := 0
                if (Abs(q.t)>=79.6 || Mod(q.t+80,40)<0.4 || Mod(q.t+80,40)>39.6)
                    return
                w.sub := Floor((q.t+80)/40)+1
                w.level := 23
                w.amount := 1
                actions := ["Plain","Formatted","InPlace","AsLink"]
                GRWheelCancel(actions[w.sub])
                return
            }
        } else {
            if q.center
                w.armed := 1
            if (q.r>226 && w.armed) {
                w.armed := 0
                part := Mod(q.a+472.5,45)
                if (part<0.45 || part>44.55)
                    return
                w.over := Mod(Floor((q.a+472.5)/45),8)+1
                w.level := 23
                if (w.over=3) {
                    w.fan := 1
                    w.visited := 0
                    w.armed := 1
                    w.blocked := 0
                    continue
                }
                actions := ["Open","Copy","","Cut","Save","Undo","Zoom","Settings"]
                GRWheelCancel(actions[w.over])
                return
            }
        }
    }
}

GRWheelTick() {
    global GRW
    Critical
    w := GRW
    if !w.live
        return
    now := A_TickCount
    dt := now-w.last
    w.last := now
    if (!WinActive("ahk_id " w.target)) {
        GRWheelFree()
        return
    }
    if w.closing {
        u := Min(1,(now-w.start)/w.FadeOut)
        w.alpha := Round(w.from*(1-u*u*(3-2*u)))
        if (u>=1) {
            GRWheelFree()
            Critical, Off
            GRWheelSend(w)
            return
        }
    } else {
        u := Min(1,(now-w.start)/w.FadeIn)
        w.alpha := Round(w.Opacity*u*u*(3-2*u))
        h := GRWheelHit(w)
        GRWheelTrack(w,h)
        if w.closing {
            w.alpha := w.from := w.Opacity
            GRWheelDraw(w)
            return
        }
        if w.fan {
            w.sub := h.sub
            if h.sub
                w.visited := 1
            if (h.center || (w.visited && (h.back || h.main=3))) {
                w.fan := 0
                w.blocked := 1
                w.armed := h.center
                w.sub := 0
            }
        }
        if !w.fan {
            if (h.main!=3) {
                w.blocked := 0
                w.since := now
            } else if (w.over!=3)
                w.since := now
            w.over := h.main
            if (h.main=3 && !w.blocked && now-w.since>=w.Dwell) {
                w.fan := 1
                w.visited := 0
                w.armed := 1
            }
        }
        ratio := w.fan ? (h.d-135)/189 : (h.r-105)/121
        w.level := (w.armed || !w.gesture) ? Round(23*Max(0,Min(1,ratio))) : 0
        w.amount := Max(0,Min(1,w.amount+(w.fan ? dt : -dt)/w.FanFade))
    }
    if !GRWheelDraw(w) {
        GRWheelFree()
        MsgBox, 48, Radial, Windows could not display the transparent menu.
    }
}

GRWheelLayer(w,dst,fan,item,level) {
    base := w.images[1+fan]
    DllCall("gdi32\GdiFlush")
    DllCall("ntdll\RtlMoveMemory","Ptr",dst.bits,"Ptr",base.bits,"UPtr",2101248)
    if !item
        return true
    file := w.stream
    file.Pos := 4202496+(fan*8+item-1)*9830408
    x := file.ReadInt()
    y := file.ReadInt()
    file.Pos := file.Pos+level*409600
    tile := w.images[5]
    if (file.RawRead(tile.bits+0,409600)!=409600)
        return false
    return DllCall("gdi32\BitBlt","Ptr",dst.dc,"Int",x,"Int",y,"Int",320,"Int",320,"Ptr",tile.dc,"Int",0,"Int",0,"UInt",0xCC0020)
}

GRWheelDraw(w) {
    a := w.amount
    opacity := Round(255*a*a*(3-2*a))
    id := w.fan ? 3 : w.over
    sig := w.level "|" id "|" w.sub "|" opacity "|" w.alpha
    if (sig=w.lastDraw)
        return true
    w.lastDraw := sig
    dst := w.images[3]
    if !GRWheelLayer(w,dst,0,id,w.fan ? 12 : w.level)
        return false
    if (opacity>0) {
        fan := w.images[4]
        if !GRWheelLayer(w,fan,1,w.sub,w.level)
            return false
        DllCall("msimg32\AlphaBlend","Ptr",dst.dc,"Int",0,"Int",0,"Int",768,"Int",684,"Ptr",fan.dc,"Int",0,"Int",0,"Int",768,"Int",684,"UInt",0x1000000+opacity*65536)
    }
    VarSetCapacity(sz,8,0)
    NumPut(768,sz,0,"Int")
    NumPut(684,sz,4,"Int")
    VarSetCapacity(pt,8,0)
    VarSetCapacity(bl,4,0)
    NumPut(w.alpha,bl,2,"UChar")
    NumPut(1,bl,3,"UChar")
    return DllCall("user32\UpdateLayeredWindow","Ptr",w.hw,"Ptr",0,"Ptr",0,"Ptr",&sz,"Ptr",dst.dc,"Ptr",&pt,"UInt",0,"Ptr",&bl,"UInt",2)
}

GRWheelClick() {
    global GRW
    Critical
    w := GRW
    if (!w.live || w.closing)
        return
    h := GRWheelHit(w)
    if w.fan {
        if h.sub {
            actions := ["Plain","Formatted","InPlace","AsLink"]
            GRWheelCancel(actions[h.sub])
        } else if (h.main=3 && !w.visited) {
            return
        } else if (h.back || h.main=3 || h.center) {
            w.fan := 0
            w.blocked := 1
            w.armed := h.center
            w.sub := 0
        } else
            GRWheelCancel()
        return
    }
    if (h.main=3) {
        w.fan := 1
        w.over := 3
        w.armed := 1
        w.visited := 0
        return
    }
    actions := ["Open","Copy","","Cut","Save","Undo","Zoom","Settings"]
    GRWheelCancel(h.main ? actions[h.main] : "")
}

GRWheelCancel(action:="") {
    global GRW
    Critical
    if (!GRW.live || GRW.closing)
        return
    GRW.closing := 1
    GRW.action := action
    GRW.from := GRW.alpha
    GRW.start := A_TickCount
}

GRWheelSend(w) {
    action := w.action
    if (action="" || !WinActive("ahk_id " w.target))
        return
    ini := w.ini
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
