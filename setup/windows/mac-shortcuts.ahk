#Requires AutoHotkey v2.0
#SingleInstance Force
; Mac shortcuts with left Alt as Cmd. Search is on left Ctrl+Space. Alt+Tab is already native in Windows.
; The right Alt stays free because it types accents and symbols.

; In a terminal, Ctrl+C stops the running program, so copy and the others need Shift.
#HotIf WinActive("ahk_exe WindowsTerminal.exe")
<!c::Send("^+c")
<!a::Send("^+a")
<!f::Send("^+f")
<!t::Send("^+t")
<!w::Send("^+w")
; Claude Code pastes images with Alt+V, so that key passes through when there is no text to paste.
$<!v::Send(DllCall("IsClipboardFormatAvailable", "uint", 13) ? "^+v" : "!v")

#HotIf !WinActive("ahk_exe WindowsTerminal.exe")
<!c::Send("^c")
<!v::Send("^v")
<!x::Send("^x")
<!z::Send("^z")
<!+z::Send("^y")
<!a::Send("^a")
<!s::Send("^s")
<!f::Send("^f")
<!t::Send("^t")
<!w::Send("^w")
<!Left::Send("{Home}")
<!Right::Send("{End}")
<!+Left::Send("+{Home}")
<!+Right::Send("+{End}")
#HotIf

<^Space::Send("#s")
<!q::CloseActive()

; Closing the desktop or the taskbar would open the shutdown dialog.
CloseActive() {
    hwnd := WinExist("A")
    if hwnd && !(WinGetClass(hwnd) ~= "^(Progman|WorkerW|Shell_TrayWnd|Shell_SecondaryTrayWnd)$")
        WinClose(hwnd)
}
