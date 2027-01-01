; Native 32-bit premultiplied surface, reused while the overlay is open.
RVSurface(n, title, guiName:="RV") {
    static token := 0
    if !token {
        DllCall("LoadLibrary","Str","gdiplus.dll","Ptr")
        VarSetCapacity(si,24,0)
        NumPut(1,si,0,"UInt")
        if DllCall("gdiplus\GdiplusStartup","PtrP",token,"Ptr",&si,"Ptr",0)
            throw Exception("GDI+ startup failed")
    }
    Gui, %guiName%:New, +AlwaysOnTop -Caption +ToolWindow +E0x8080000 -DPIScale +Hwndhw
    if (guiName="RV")
        Gui, RV:+E0x20
    Gui, %guiName%:Show, % "NA x0 y0 w" n " h" n, %title%
    VarSetCapacity(info,40,0)
    NumPut(40,info,0,"UInt")
    NumPut(n,info,4,"Int")
    NumPut(-n,info,8,"Int")
    NumPut(1,info,12,"UShort")
    NumPut(32,info,14,"UShort")
    dc := DllCall("gdi32\CreateCompatibleDC","Ptr",0,"Ptr")
    bmp := DllCall("gdi32\CreateDIBSection","Ptr",dc,"Ptr",&info,"UInt",0,"PtrP",bits,"Ptr",0,"UInt",0,"Ptr")
    old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
    DllCall("gdiplus\GdipCreateBitmapFromScan0","Int",n,"Int",n,"Int",4*n,"Int",0xE200B,"Ptr",bits,"PtrP",img)
    DllCall("gdiplus\GdipGetImageGraphicsContext","Ptr",img,"PtrP",g)
    DllCall("gdiplus\GdipSetSmoothingMode","Ptr",g,"Int",4)
    DllCall("gdiplus\GdipSetTextRenderingHint","Ptr",g,"Int",4)
    DllCall("gdiplus\GdipStringFormatGetGenericDefault","PtrP",fmt)
    DllCall("gdiplus\GdipSetStringFormatAlign","Ptr",fmt,"Int",1)
    DllCall("gdiplus\GdipSetStringFormatLineAlign","Ptr",fmt,"Int",1)
    return {guiName:guiName,hw:hw,n:n,dc:dc,bmp:bmp,old:old,img:img,g:g,fmt:fmt,fonts:{}}
}
RVFree(s) {
    name := s.guiName
    Gui, %name%:Destroy
    for k,f in s.fonts
        DllCall("gdiplus\GdipDeleteFont","Ptr",f)
    DllCall("gdiplus\GdipDeleteStringFormat","Ptr",s.fmt)
    DllCall("gdiplus\GdipDeleteGraphics","Ptr",s.g)
    DllCall("gdiplus\GdipDisposeImage","Ptr",s.img)
    DllCall("gdi32\SelectObject","Ptr",s.dc,"Ptr",s.old)
    DllCall("gdi32\DeleteObject","Ptr",s.bmp)
    DllCall("gdi32\DeleteDC","Ptr",s.dc)
}
RVShow(s,alpha:=255) {
    pos := ((s.y & 0xFFFFFFFF)<<32) | (s.x & 0xFFFFFFFF)
    size := (s.n<<32) | s.n
    blend := 0x1000000 | (Round(alpha)<<16)
    zero := 0
    DllCall("gdiplus\GdipFlush","Ptr",s.g,"Int",1)
    DllCall("UpdateLayeredWindow","Ptr",s.hw,"Ptr",0,"Int64P",pos,"Int64P",size,"Ptr",s.dc,"Int64P",zero,"UInt",0,"UIntP",blend,"UInt",2)
}
RVPoint(s) {
    CoordMode, Mouse, Screen
    MouseGetPos, mx, my
    x := mx-s.x-s.n/2, y := my-s.y-s.n/2
    a := DllCall("msvcrt\atan2","Double",y,"Double",x,"Double")*57.295779513
    return {r:Sqrt(x*x+y*y),a:a,mx:mx,my:my}
}
RVPlace(s,mx,my,pad) {
    SysGet, count, MonitorCount
    Loop, %count% {
        SysGet, m, MonitorWorkArea, %A_Index%
        if (mx>=mLeft && mx<mRight && my>=mTop && my<mBottom)
            break
    }
    s.x := Round(Max(mLeft+pad,Min(mRight-pad,mx))-s.n/2)
    s.y := Round(Max(mTop+pad,Min(mBottom-pad,my))-s.n/2)
}
RVC(a) {
    return Cos(a*0.017453292519943)
}
RVS(a) {
    return Sin(a*0.017453292519943)
}
RVArc(s,r,a,span,width,color:=0xFFFFFFFF) {
    DllCall("gdiplus\GdipCreatePen1","UInt",color,"Float",width,"Int",2,"PtrP",p)
    DllCall("gdiplus\GdipDrawArc","Ptr",s.g,"Ptr",p,"Float",s.n/2-r,"Float",s.n/2-r,"Float",2*r,"Float",2*r,"Float",a,"Float",span)
    DllCall("gdiplus\GdipDeletePen","Ptr",p)
}
RVLine(s,a,r1,r2,width:=1,color:=0xA0FFFFFF) {
    c := s.n/2, x := RVC(a), y := RVS(a)
    DllCall("gdiplus\GdipCreatePen1","UInt",color,"Float",width,"Int",2,"PtrP",p)
    DllCall("gdiplus\GdipDrawLine","Ptr",s.g,"Ptr",p,"Float",c+x*r1,"Float",c+y*r1,"Float",c+x*r2,"Float",c+y*r2)
    DllCall("gdiplus\GdipDeletePen","Ptr",p)
}
RVDot(s,x,y,d,color) {
    DllCall("gdiplus\GdipCreateSolidFill","UInt",color,"PtrP",b)
    DllCall("gdiplus\GdipFillEllipse","Ptr",s.g,"Ptr",b,"Float",s.n/2+x-d/2,"Float",s.n/2+y-d/2,"Float",d,"Float",d)
    DllCall("gdiplus\GdipDeleteBrush","Ptr",b)
}
RVText(s,x,y,t,px,name:="Segoe UI",color:=0xFFFFFFFF) {
    k := name px
    if !s.fonts.HasKey(k) {
        DllCall("gdiplus\GdipCreateFontFamilyFromName","WStr",name,"Ptr",0,"PtrP",fam)
        DllCall("gdiplus\GdipCreateFont","Ptr",fam,"Float",px,"Int",0,"Int",2,"PtrP",font)
        DllCall("gdiplus\GdipDeleteFontFamily","Ptr",fam)
        s.fonts[k] := font
    }
    VarSetCapacity(rect,16,0)
    NumPut(s.n/2+x-145,rect,0,"Float")
    NumPut(s.n/2+y-50,rect,4,"Float")
    NumPut(290,rect,8,"Float")
    NumPut(100,rect,12,"Float")
    DllCall("gdiplus\GdipCreateSolidFill","UInt",color,"PtrP",b)
    DllCall("gdiplus\GdipDrawString","Ptr",s.g,"WStr",t,"Int",-1,"Ptr",s.fonts[k],"Ptr",&rect,"Ptr",s.fmt,"Ptr",b)
    DllCall("gdiplus\GdipDeleteBrush","Ptr",b)
}
