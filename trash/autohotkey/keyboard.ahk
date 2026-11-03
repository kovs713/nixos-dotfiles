#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook

; Switch input language with Alt+Space.
!Space::PostMessage(0x0050, 0, 1, , "A")

; Use Caps Lock as Escape, including modifier combinations.
SetCapsLockState "AlwaysOff"
CapsLock::Esc

; Hide the Windows taskbar while Zebar is running. Win+Ctrl+B toggles it.
global NativeTaskbarAllowed := false
global SavedTaskbarState := -1
OnExit(RestoreNativeTaskbar)
SetTimer(UpdateNativeTaskbar, 500)
UpdateNativeTaskbar()

^#b:: {
    global NativeTaskbarAllowed
    NativeTaskbarAllowed := !NativeTaskbarAllowed
    UpdateNativeTaskbar()
}

TaskbarState(message, state := 0) {
    data := Buffer(A_PtrSize = 8 ? 48 : 36, 0)
    NumPut("UInt", data.Size, data, 0)
    NumPut("UPtr", state, data, A_PtrSize = 8 ? 40 : 32)
    return DllCall("Shell32\SHAppBarMessage", "UInt", message, "Ptr", data, "UPtr")
}

UpdateNativeTaskbar() {
    global NativeTaskbarAllowed, SavedTaskbarState
    shouldHide := ProcessExist("zebar.exe") && !NativeTaskbarAllowed
    if shouldHide {
        if SavedTaskbarState = -1 {
            SavedTaskbarState := TaskbarState(4)
            TaskbarState(10, SavedTaskbarState | 1)
        }
        DetectHiddenWindows true
        for cls in ["Shell_TrayWnd", "Shell_SecondaryTrayWnd"] {
            for hwnd in WinGetList("ahk_class " cls " ahk_exe explorer.exe")
                try WinHide("ahk_id " hwnd)
        }
    } else {
        RestoreNativeTaskbar()
    }
}

RestoreNativeTaskbar(*) {
    global SavedTaskbarState
    if SavedTaskbarState = -1
        return
    TaskbarState(10, SavedTaskbarState)
    DetectHiddenWindows true
    for cls in ["Shell_TrayWnd", "Shell_SecondaryTrayWnd"] {
        for hwnd in WinGetList("ahk_class " cls " ahk_exe explorer.exe")
            try WinShow("ahk_id " hwnd)
    }
    SavedTaskbarState := -1
}

; Win+Space launches Flow via its private Ctrl+Alt+F12 hotkey.
#Space::Send "^!{F12}"
