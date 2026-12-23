#Requires AutoHotkey v2.0
#SingleInstance Force
; Window shortcuts of Rectangle (Mac), with the same keys. Option is Alt and Cmd is Win.

; Without this, positions are wrong when the screens have different scaling.
DllCall("SetThreadDpiAwarenessContext", "ptr", -4, "ptr")
SetWinDelay(0)

before := Map()

; "<^<!" is left Ctrl + left Alt. The right Alt stays free because it types accents and symbols.
<^<!Left::SnapSide(-1)
<^<!Right::SnapSide(1)
<^<!Up::Snap(0, 0, 1, 1/2)
<^<!Down::Snap(0, 1/2, 1, 1)

<^<!u::Snap(0, 0, 1/2, 1/2)
<^<!i::Snap(1/2, 0, 1, 1/2)
<^<!j::Snap(0, 1/2, 1/2, 1)
<^<!k::Snap(1/2, 1/2, 1, 1)

<^<!d::Snap(0, 0, 1/3, 1)
<^<!f::Snap(1/3, 0, 2/3, 1)
<^<!g::Snap(2/3, 0, 1, 1)
<^<!e::Snap(0, 0, 2/3, 1)
<^<!r::Snap(1/6, 0, 5/6, 1)
<^<!t::Snap(1/3, 0, 1, 1)

<^<!Enter::Maximize()
<^<!+Up::MaximizeHeight()
<^<!c::Center()
<^<!=::Resize(30)
<^<!-::Resize(-30)
<^<!Backspace::Restore()
<^<!#Left::MoveToScreen(-1)
<^<!#Right::MoveToScreen(1)

; Start and end of the line, like Cmd+arrows on the Mac. Replaces the Windows snap on these keys.
#Left::Send("{Home}")
#Right::Send("{End}")

ActiveWindow() {
    hwnd := WinExist("A")
    if !hwnd || WinGetClass(hwnd) ~= "^(Progman|WorkerW|Shell_TrayWnd|Shell_SecondaryTrayWnd)$"
        return 0
    return hwnd
}

; The visible frame. WinGetPos also counts the invisible borders, which would leave gaps.
GetFrame(hwnd) {
    rect := Buffer(16)
    DllCall("dwmapi\DwmGetWindowAttribute", "ptr", hwnd, "uint", 9, "ptr", rect, "uint", 16, "hresult")
    x := NumGet(rect, 0, "int"), y := NumGet(rect, 4, "int")
    return { x: x, y: y, w: NumGet(rect, 8, "int") - x, h: NumGet(rect, 12, "int") - y }
}

; Screens from left to right, without the taskbar.
Screens() {
    list := []
    loop MonitorGetCount() {
        MonitorGetWorkArea(A_Index, &l, &t, &r, &b)
        at := 1
        while at <= list.Length && list[at].x <= l
            at++
        list.InsertAt(at, { x: l, y: t, w: r - l, h: b - t })
    }
    return list
}

ScreenIndex(frame, list) {
    best := 1, bestArea := -1
    for i, s in list {
        w := Min(frame.x + frame.w, s.x + s.w) - Max(frame.x, s.x)
        h := Min(frame.y + frame.h, s.y + s.h) - Max(frame.y, s.y)
        area := Max(w, 0) * Max(h, 0)
        if area > bestArea
            best := i, bestArea := area
    }
    return best
}

ScreenOf(frame) {
    list := Screens()
    return list[ScreenIndex(frame, list)]
}

Part(s, left, top, right, bottom) {
    x := s.x + Round(s.w * left), y := s.y + Round(s.h * top)
    return { x: x, y: y, w: s.x + Round(s.w * right) - x, h: s.y + Round(s.h * bottom) - y }
}

Same(a, b, slack := 2) {
    return Abs(a.x - b.x) <= slack && Abs(a.y - b.y) <= slack && Abs(a.w - b.w) <= slack && Abs(a.h - b.h) <= slack
}

; Keeps the position from before the first shortcut, unless the window was moved by hand since.
Remember(hwnd) {
    frame := GetFrame(hwnd)
    if !before.Has(hwnd) || !Same(before[hwnd].after, frame)
        before[hwnd] := { frame: frame, maximized: WinGetMinMax(hwnd) = 1, after: frame }
}

Place(hwnd, target) {
    Remember(hwnd)
    Move(hwnd, target)
    before[hwnd].after := GetFrame(hwnd)
}

Move(hwnd, target) {
    if WinGetMinMax(hwnd) != 0
        WinRestore(hwnd)
    if !(WinGetStyle(hwnd) & 0x40000) {
        ; Windows with a fixed size are only centered in the target.
        now := GetFrame(hwnd)
        target := { x: target.x + (target.w - now.w) // 2, y: target.y + (target.h - now.h) // 2, w: now.w, h: now.h }
    }
    ; Twice: moving to a screen with other scaling changes the size of the borders.
    loop 2 {
        now := GetFrame(hwnd)
        if Same(now, target, 0)
            return
        WinGetPos(&x, &y, &w, &h, hwnd)
        WinMove(target.x - (now.x - x), target.y - (now.y - y), target.w + w - now.w, target.h + h - now.h, hwnd)
    }
}

Snap(left, top, right, bottom) {
    if hwnd := ActiveWindow()
        Place(hwnd, Part(ScreenOf(GetFrame(hwnd)), left, top, right, bottom))
}

; Repeating the shortcut continues on the next screen, as set in rectangle.plist.
SnapSide(side) {
    if !hwnd := ActiveWindow()
        return
    list := Screens()
    frame := GetFrame(hwnd)
    i := ScreenIndex(frame, list)
    left := side < 0 ? 0 : 1/2
    if list.Length > 1 && Same(frame, Part(list[i], left, 0, left + 1/2, 1)) {
        i := Mod(i - 1 + side + list.Length, list.Length) + 1
        left := 1/2 - left
    }
    Place(hwnd, Part(list[i], left, 0, left + 1/2, 1))
}

Maximize() {
    if !hwnd := ActiveWindow()
        return
    Remember(hwnd)
    WinMaximize(hwnd)
    before[hwnd].after := GetFrame(hwnd)
}

MaximizeHeight() {
    if !hwnd := ActiveWindow()
        return
    frame := GetFrame(hwnd), s := ScreenOf(frame)
    Place(hwnd, { x: frame.x, y: s.y, w: frame.w, h: s.h })
}

Center() {
    if !hwnd := ActiveWindow()
        return
    frame := GetFrame(hwnd), s := ScreenOf(frame)
    w := Min(frame.w, s.w), h := Min(frame.h, s.h)
    Place(hwnd, { x: s.x + (s.w - w) // 2, y: s.y + (s.h - h) // 2, w: w, h: h })
}

Resize(step) {
    if !hwnd := ActiveWindow()
        return
    frame := GetFrame(hwnd), s := ScreenOf(frame)
    w := Min(Max(frame.w + step, s.w // 4), s.w), h := Min(Max(frame.h + step, s.h // 4), s.h)
    x := Min(Max(frame.x - (w - frame.w) // 2, s.x), s.x + s.w - w)
    y := Min(Max(frame.y - (h - frame.h) // 2, s.y), s.y + s.h - h)
    Place(hwnd, { x: x, y: y, w: w, h: h })
}

Restore() {
    if !(hwnd := ActiveWindow()) || !before.Has(hwnd)
        return
    old := before.Delete(hwnd)
    if old.maximized
        WinMaximize(hwnd)
    else
        Move(hwnd, old.frame)
}

MoveToScreen(side) {
    list := Screens()
    if !(hwnd := ActiveWindow()) || list.Length < 2
        return
    frame := GetFrame(hwnd)
    i := ScreenIndex(frame, list)
    from := list[i], to := list[Mod(i - 1 + side + list.Length, list.Length) + 1]
    Place(hwnd, {
        x: to.x + Round((frame.x - from.x) * to.w / from.w), y: to.y + Round((frame.y - from.y) * to.h / from.h),
        w: Round(frame.w * to.w / from.w), h: Round(frame.h * to.h / from.h)
    })
}
