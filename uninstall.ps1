#
# Uninstall the Tuelo agent on Windows as Windows' Apps list does: the command the machine's own install's entry there
# names as its uninstall (install-windows.ps1's Set-AppsEntry), run whole, which runs the install's uninstaller
# (uninstall-windows.ps1 in its own folder beside the install folder, install-windows.ps1's Set-Uninstaller), with no
# settings. A named install, in a folder of its own, is removed from Windows' Apps list, whose entry holds its settings.
#
# Usage:
#   irm https://tuelo.app/uninstall.ps1 | iex
#
# TRUST IS BY THE ENTRY'S KEY: the machine's Uninstall key, which administrators alone can write, so the command it
# names is an administrator's
#

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# A COMMAND LINE RUN WHOLE AS WINDOWS READS ONE: CreateProcess with no program named, so the line's first word is its
# program by Windows' own rule, in this console, waited for, its exit code returned; Windows' refusal to start it
# thrown in Windows' own words
Add-Type -Namespace TueloUninstall -Name CommandLine -MemberDefinition @'
[StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
public struct STARTUPINFO {
    public int cb; public string lpReserved; public string lpDesktop; public string lpTitle;
    public int dwX; public int dwY; public int dwXSize; public int dwYSize; public int dwXCountChars;
    public int dwYCountChars; public int dwFillAttribute; public int dwFlags; public short wShowWindow;
    public short cbReserved2; public IntPtr lpReserved2; public IntPtr hStdInput; public IntPtr hStdOutput;
    public IntPtr hStdError;
}
[StructLayout(LayoutKind.Sequential)]
public struct PROCESS_INFORMATION {
    public IntPtr hProcess; public IntPtr hThread; public int dwProcessId; public int dwThreadId;
}
[DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
static extern bool CreateProcessW(string application, System.Text.StringBuilder line, IntPtr process, IntPtr thread,
                                  bool inherit, uint flags, IntPtr environment, string folder, ref STARTUPINFO start,
                                  out PROCESS_INFORMATION started);
[DllImport("kernel32.dll", SetLastError = true)]
static extern uint WaitForSingleObject(IntPtr handle, uint milliseconds);
[DllImport("kernel32.dll", SetLastError = true)]
static extern bool GetExitCodeProcess(IntPtr process, out uint code);
[DllImport("kernel32.dll")]
static extern bool CloseHandle(IntPtr handle);
public static int Run(string line) {
    var start = new STARTUPINFO();
    start.cb = Marshal.SizeOf(start);
    PROCESS_INFORMATION started;
    if (!CreateProcessW(null, new System.Text.StringBuilder(line), IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero,
                        null, ref start, out started)) {
        throw new System.ComponentModel.Win32Exception();
    }
    try {
        WaitForSingleObject(started.hProcess, 0xFFFFFFFF);
        uint code;
        GetExitCodeProcess(started.hProcess, out code);
        return (int)code;
    } finally {
        CloseHandle(started.hThread);
        CloseHandle(started.hProcess);
    }
}
'@

# THE HAND-OVER to the command the install's entry in Windows' Apps list (`Entry`, its key, opened by the caller) names
# as its uninstall (UninstallString): run whole (TueloUninstall.CommandLine), started in this window (from a window that
# is no administrator's the uninstall asks Windows for approval itself, and its lines follow in the window Windows opens
# for it), its exit code returned; refused in words, nothing run, when there is no entry or it names no command (no
# install, or one from before Tuelo listed itself in Windows' Apps list: updated first), or when Windows cannot start
# it (uninstall_handover_check.py runs it on entries of its own)
function Invoke-EntryUninstall($Entry) {
    $refused = "ERROR: The Tuelo uninstaller could not be run:"
    $command = if ($Entry) { [string]$Entry.GetValue("UninstallString") }
    if (-not $command) {
        Write-Host ("$refused Windows' Apps list has no Tuelo Agent; a Tuelo installed before it was listed there is " +
                    "updated first, then uninstalled.")
        return 1
    }
    $version = [string]$Entry.GetValue("DisplayVersion")
    Write-Host "Uninstalling Tuelo Agent $(if ($version) { "$version " })by its entry in Windows' Apps list."
    try {
        return [TueloUninstall.CommandLine]::Run($command)
    } catch {
        Write-Host "Windows said: $($_.Exception.GetBaseException().Message)"
        Write-Host "$refused Windows could not start the uninstall its Apps list names."
        return 1
    }
}

# THE MACHINE'S OWN INSTALL'S ENTRY IN WINDOWS' APPS LIST, opened to be read: its key under HKLM's Uninstall key, named
# for the machine's service (TueloScreen), in the registry's 64-bit view, which every PowerShell reads alike (a 32-bit
# PowerShell's own view is the 32-bit one). Nothing when there is none
function Open-AppsEntry {
    $machine = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine,
                                                         [Microsoft.Win32.RegistryView]::Registry64)
    try {
        return $machine.OpenSubKey("SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\TueloScreen")
    } finally {
        $machine.Dispose()
    }
}

$entry = Open-AppsEntry
try {
    $code = Invoke-EntryUninstall $entry
} finally {
    if ($entry) {
        $entry.Dispose()
    }
}

# Only `exit` when run as a script file (uninstall.cmd's -File), where it merely ends the script. Under `irm ... | iex`
# the body runs in the caller's own window, which a top-level `exit` would close before its words are read
if ($PSCommandPath) {
    exit $code
}
