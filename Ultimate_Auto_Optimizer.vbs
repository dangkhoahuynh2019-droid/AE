' ==========================================================
' Ultimate_Auto_Optimizer.vbs
' All-in-One Chrome / Edge / NVIDIA Optimizer
' Silent background + auto-start + 12h interval + notifications
' ==========================================================

On Error Resume Next
Set WshShell = CreateObject("WScript.Shell")
Set FSO = CreateObject("Scripting.FileSystemObject")

Dim hotTemp, checkInterval
hotTemp = 80          ' Nhiệt độ cảnh báo (°C)
checkInterval = 43200000 ' 12 tiếng (ms)

' === Thêm vào Startup nếu chưa có ===
Dim startupPath
startupPath = WshShell.ExpandEnvironmentStrings("%AppData%\Microsoft\Windows\Start Menu\Programs\Startup\Ultimate_Auto_Optimizer.vbs")
If Not FSO.FileExists(startupPath) Then
    FSO.CopyFile WScript.ScriptFullName, startupPath, True
End If

Sub Notify(msg)
    WshShell.Run "powershell -command """ & _
        "[Windows.UI.Notifications.ToastNotificationManager,Windows.UI.Notifications,ContentType=WindowsRuntime];" & _
        "$template=[Windows.UI.Notifications.ToastTemplateType]::ToastText02;" & _
        "$xml=[Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent($template);" & _
        "$text=$xml.GetElementsByTagName('text');" & _
        "$text.Item(0).AppendChild($xml.CreateTextNode('Tối ưu NVIDIA / Chrome / Edge')) > $null;" & _
        "$text.Item(1).AppendChild($xml.CreateTextNode('" & msg & "')) > $null;" & _
        "$toast=[Windows.UI.Notifications.ToastNotification]::new($xml);" & _
        "[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('Windows Script Host').Show($toast);" & _
        """", 0, False
End Sub

Function GetGPUTemp()
    On Error Resume Next
    Dim exec, output, temp
    Set exec = WshShell.Exec("cmd /c nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits")
    output = exec.StdOut.ReadAll
    temp = Trim(output)
    If temp = "" Then temp = "N/A"
    GetGPUTemp = temp
End Function

Sub Optimize()
    ' --- Tắt Chrome / Edge ---
    WshShell.Run "cmd /c taskkill /f /im chrome.exe", 0, True
    WshShell.Run "cmd /c taskkill /f /im msedge.exe", 0, True

    ' --- Dọn cache Chrome / Edge ---
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Google\Chrome\User Data\ShaderCache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Google\Chrome\User Data\GrShaderCache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Microsoft\Edge\User Data\ShaderCache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\Microsoft\Edge\User Data\GrShaderCache", 0, True

    ' --- Dọn cache NVIDIA ---
    WshShell.Run "cmd /c del /q /s %ProgramData%\NVIDIA Corporation\NV_Cache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\NVIDIA\DXCache", 0, True
    WshShell.Run "cmd /c del /q /s %AppData%\NVIDIA Corporation\NV_Cache", 0, True
    WshShell.Run "cmd /c del /q /s %LocalAppData%\D3DSCache", 0, True

    ' --- Ép GPU hiệu suất cao cho Chrome / Edge ---
    WshShell.Run "cmd /c reg add ""HKCU\Software\Microsoft\DirectX\UserGpuPreferences"" /v ""C:\Program Files\Google\Chrome\Application\chrome.exe"" /t REG_SZ /d ""GpuPreference=2;"" /f", 0, True
    WshShell.Run "cmd /c reg add ""HKCU\Software\Microsoft\DirectX\UserGpuPreferences"" /v ""C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"" /t REG_SZ /d ""GpuPreference=2;"" /f", 0, True

    ' --- Tắt background mode & preload ---
    WshShell.Run "cmd /c reg add ""HKCU\Software\Policies\Google\Chrome"" /v ""BackgroundModeEnabled"" /t REG_DWORD /d 0 /f", 0, True
    WshShell.Run "cmd /c reg add ""HKCU\Software\Policies\Microsoft\Edge"" /v ""BackgroundModeEnabled"" /t REG_DWORD /d 0 /f", 0, True
    WshShell.Run "cmd /c reg add ""HKCU\Software\Microsoft\Edge\TabPreloader"" /v ""AllowPreloading"" /t REG_DWORD /d 0 /f", 0, True

    ' --- Khởi động lại NVIDIA Service ---
    WshShell.Run "cmd /c net stop NVDisplay.ContainerLocalSystem", 0, True
    WshShell.Run "cmd /c net start NVDisplay.ContainerLocalSystem", 0, True

    ' --- Kiểm tra nhiệt độ & thông báo ---
    Dim temp
    temp = GetGPUTemp()
    If IsNumeric(temp) Then
        If CInt(temp) >= hotTemp Then
            Notify "⚠ Nhiệt độ GPU hiện tại: " & temp & "°C (cao)"
        Else
            Notify "✅ Đã tối ưu xong. Nhiệt độ GPU: " & temp & "°C"
        End If
    Else
        Notify "✅ Đã tối ưu Chrome / Edge / NVIDIA thành công!"
    End If
End Sub

' --- Thực thi ngay + lặp lại mỗi 12 tiếng ---
Optimize()
Do
    WScript.Sleep checkInterval
    Optimize()
Loop
