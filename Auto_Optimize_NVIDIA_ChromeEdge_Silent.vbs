' ==========================================================
' Auto_Optimize_NVIDIA_ChromeEdge_Silent.vbs
' Ẩn hoàn toàn – tự khởi động, tự tối ưu, không ghi log
' ==========================================================

On Error Resume Next
Set WshShell = CreateObject("WScript.Shell")
Set FSO = CreateObject("Scripting.FileSystemObject")

Sub Optimize()
    ' --- Tắt Chrome / Edge ---
    WshShell.Run "cmd /c taskkill /f /im chrome.exe", 0, True
    WshShell.Run "cmd /c taskkill /f /im msedge.exe", 0, True

    ' --- Dọn cache trình duyệt ---
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Google\Chrome\User Data\ShaderCache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Google\Chrome\User Data\GrShaderCache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Microsoft\Edge\User Data\ShaderCache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Microsoft\Edge\User Data\GrShaderCache", 0, True

    ' --- Dọn cache NVIDIA ---
    WshShell.Run "cmd /c del /q /s %ProgramData%\NVIDIA Corporation\NV_Cache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\NVIDIA\DXCache", 0, True
    WshShell.Run "cmd /c del /q /s %AppData%\NVIDIA Corporation\NV_Cache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\D3DSCache", 0, True

    ' --- Ép GPU hiệu suất cao cho Chrome & Edge ---
    WshShell.Run "cmd /c reg add ""HKCU\Software\Microsoft\DirectX\UserGpuPreferences"" /v ""C:\Program Files\Google\Chrome\Application\chrome.exe"" /t REG_SZ /d ""GpuPreference=2;"" /f", 0, True
    WshShell.Run "cmd /c reg add ""HKCU\Software\Microsoft\DirectX\UserGpuPreferences"" /v ""C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"" /t REG_SZ /d ""GpuPreference=2;"" /f", 0, True

    ' --- Tắt background mode & preload ---
    WshShell.Run "cmd /c reg add ""HKCU\Software\Policies\Google\Chrome"" /v ""BackgroundModeEnabled"" /t REG_DWORD /d 0 /f", 0, True
    WshShell.Run "cmd /c reg add ""HKCU\Software\Policies\Microsoft\Edge"" /v ""BackgroundModeEnabled"" /t REG_DWORD /d 0 /f", 0, True
    WshShell.Run "cmd /c reg add ""HKCU\Software\Microsoft\Edge\TabPreloader"" /v ""AllowPreloading"" /t REG_DWORD /d 0 /f", 0, True

    ' --- Khởi động lại NVIDIA Display Container ---
    WshShell.Run "cmd /c net stop NVDisplay.ContainerLocalSystem", 0, True
    WshShell.Run "cmd /c net start NVDisplay.ContainerLocalSystem", 0, True
End Sub

' --- Tự thêm vào Startup (chỉ 1 lần) ---
Dim shellStartup
shellStartup = WshShell.ExpandEnvironmentStrings("%AppData%\Microsoft\Windows\Start Menu\Programs\Startup\Auto_Optimize_NVIDIA_ChromeEdge_Silent.vbs")

If Not FSO.FileExists(shellStartup) Then
    FSO.CopyFile WScript.ScriptFullName, shellStartup, True
End If

' --- Thực thi ngay + lặp lại mỗi 12 tiếng ---
Optimize()
Do
    WScript.Sleep 43200000 ' 12 tiếng (12 * 60 * 60 * 1000)
    Optimize()
Loop
