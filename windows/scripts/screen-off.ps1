Start-Sleep -Milliseconds 800
(Add-Type '[DllImport("user32.dll")]public static extern bool PostMessage(int a,int b,int c,int d);' -Name a -Pas)::PostMessage(0xFFFF,0x0112,0xF170,2)
