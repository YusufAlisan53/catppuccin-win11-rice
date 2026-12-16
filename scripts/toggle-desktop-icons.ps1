<#
.SYNOPSIS
    Instant Show / Hide Desktop Icons (0.0 MB resident RAM, no Explorer restart)
.DESCRIPTION
    Sends WM_COMMAND (0x0111) + 0x7402 directly to Windows' native SHELLDLL_DefView.
    Works seamlessly on Windows 11 without restarting explorer.exe or flickering Rainmeter.
#>

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class DesktopIconsToggle {
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);
    [DllImport("user32.dll", CharSet = CharSet.Auto)] public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);
    [DllImport("user32.dll", CharSet = CharSet.Auto)] public static extern IntPtr FindWindowEx(IntPtr parentHandle, IntPtr childAfter, string className, string windowTitle);
    [DllImport("user32.dll", CharSet = CharSet.Auto)] public static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);

    public static bool Toggle() {
        IntPtr defView = IntPtr.Zero;
        IntPtr progman = FindWindow("Progman", null);
        if (progman != IntPtr.Zero) {
            defView = FindWindowEx(progman, IntPtr.Zero, "SHELLDLL_DefView", null);
        }
        if (defView == IntPtr.Zero) {
            EnumWindows((hWnd, lParam) => {
                IntPtr p = FindWindowEx(hWnd, IntPtr.Zero, "SHELLDLL_DefView", null);
                if (p != IntPtr.Zero) { defView = p; return false; }
                return true;
            }, IntPtr.Zero);
        }
        if (defView != IntPtr.Zero) {
            SendMessage(defView, 0x0111, (IntPtr)0x7402, IntPtr.Zero);
            return true;
        }
        return false;
    }
}
"@

[DesktopIconsToggle]::Toggle() | Out-Null
