' OpenJarvis silent autostart launcher
' start-jarvis.sh'i Git Bash uzerinden, konsol penceresi gostermeden calistirir.
'
' Depo yolu sabit kodlanmaz: betik kendi bulundugu klasoru kullanir, yani
' OpenJarvis klonu nerede olursa olsun calisir. Git Bash varsayilan konumda
' degilse GIT_BASH ortam degiskeniyle yolunu ver.

Set fso = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")

scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)

' Windows yolunu ("C:\...\OpenJarvis") Git Bash'in bekledigi bicime
' ("/c/.../OpenJarvis") cevir.
bashDir = Replace(scriptDir, "\", "/")
If Mid(bashDir, 2, 1) = ":" Then
    bashDir = "/" & LCase(Left(bashDir, 1)) & Mid(bashDir, 3)
End If
' Yolda kesme isareti olabilir (ornek: C:\Users\O'Brien\...). Asagida bash'in
' tek tirnakli dizgisine gomuldugu icin POSIX kacisiyla ('\'') escape et,
' yoksa tirnak erken kapanir ve bash sozdizimi hatasi verir.
bashDir = Replace(bashDir, "'", "'\''")

bashExe = shell.ExpandEnvironmentStrings("%GIT_BASH%")
If bashExe = "%GIT_BASH%" Or bashExe = "" Then
    bashExe = "C:\Program Files\Git\bin\bash.exe"
End If

If Not fso.FileExists(bashExe) Then
    MsgBox "Git Bash bulunamadi:" & vbCrLf & bashExe & vbCrLf & vbCrLf & _
           "Git for Windows kurun ya da GIT_BASH ortam degiskenine bash.exe yolunu yazin.", _
           vbExclamation, "OpenJarvis autostart"
    WScript.Quit 1
End If

cmd = """" & bashExe & """ -c ""cd '" & bashDir & "' && ./start-jarvis.sh >> autostart.log 2>&1"""
shell.Run cmd, 0, False
