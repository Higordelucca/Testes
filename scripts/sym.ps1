param([string]$Exe, [string[]]$Rvas)
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class Dbg {
  [DllImport("dbghelp.dll", SetLastError=true, CharSet=CharSet.Unicode)] public static extern bool SymInitializeW(IntPtr h, string path, bool inv);
  [DllImport("dbghelp.dll", SetLastError=true)] public static extern uint SymSetOptions(uint o);
  [DllImport("dbghelp.dll", SetLastError=true, CharSet=CharSet.Unicode)] public static extern ulong SymLoadModuleExW(IntPtr h, IntPtr f, string img, string mod, ulong b, uint sz, IntPtr d, uint fl);
  [DllImport("dbghelp.dll", SetLastError=true, CharSet=CharSet.Unicode)] public static extern bool SymFromAddrW(IntPtr h, ulong a, out ulong disp, IntPtr sym);
  [DllImport("dbghelp.dll", SetLastError=true, CharSet=CharSet.Unicode)] public static extern bool SymGetLineFromAddrW64(IntPtr h, ulong a, out uint disp, ref IMAGEHLP_LINEW64 l);
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)] public struct IMAGEHLP_LINEW64 { public uint SizeOfStruct; public IntPtr Key; public uint LineNumber; public IntPtr FileName; public ulong Address; }
  public static string Name(IntPtr h, ulong a) {
    int max=1024; IntPtr p = Marshal.AllocHGlobal(88 + max*2);
    for (int i=0;i<88+max*2;i++) Marshal.WriteByte(p,i,0);
    Marshal.WriteInt32(p,0,88); Marshal.WriteInt32(p,80,max);
    ulong d; string r = "?";
    if (SymFromAddrW(h,a,out d,p)) { r = Marshal.PtrToStringUni(IntPtr.Add(p,84)) + "+0x" + d.ToString("x"); }
    var l = new IMAGEHLP_LINEW64(); l.SizeOfStruct=(uint)Marshal.SizeOf(typeof(IMAGEHLP_LINEW64)); uint ld;
    if (SymGetLineFromAddrW64(h,a,out ld,ref l)) { r += "  @ " + Marshal.PtrToStringUni(l.FileName) + ":" + l.LineNumber; }
    Marshal.FreeHGlobal(p); return r;
  }
}
"@
$h = [IntPtr]12345
[Dbg]::SymSetOptions(0x2 -bor 0x10 -bor 0x200) | Out-Null
[Dbg]::SymInitializeW($h, (Split-Path $Exe), $false) | Out-Null
$base = [Dbg]::SymLoadModuleExW($h, [IntPtr]::Zero, $Exe, $null, 0x140000000, 0, [IntPtr]::Zero, 0)
foreach ($r in $Rvas) { $a = 0x140000000 + [Convert]::ToUInt64($r.Replace('0x',''),16); "$r  $([Dbg]::Name($h, $a))" }
