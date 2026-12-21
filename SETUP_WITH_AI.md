# Set up Tuelo with your AI agent

STATUS: living, 20 December 2026.

This file is for an AI agent that can run commands on a person's machine. The person tells it: "Set up Tuelo from
https://github.com/oviano/tuelo/blob/HEAD/SETUP_WITH_AI.md". Do the two steps below, one at a time, in a line or two
each, in plain words, saying only what changes what the person does next. Skip what they already have. The user guide
is at https://tuelo.app/guide.

Rules:

- Every system dialog, password, sign-in and code is the person's: say what they will see, wait, never answer or type
  one for them.
- The setup link the installer prints, and the picture of its QR code, let a device into this machine: they are the
  person's alone. Open the picture and show the link only to the person, in your reply to them; never copy them into a
  file or a message to anyone else. Never look at the picture yourself (no image-reading tool: it would send the code
  to your model): only open it for the person with the commands below.
- Install nothing but Tuelo's own installer (below). Change no system setting. Never `sudo`, except a command the
  installer names and the person runs. Never delete or edit Tuelo's data folder.

## 1. Install the Tuelo Agent on this machine

Tell the person: "I'm installing the Tuelo Agent on this machine. Repeat this on each other machine you want Tuelo on:
give that machine's AI agent this same link."

The installer ends with a QR code for the person's device to scan. On Windows it shows the code in a window of its own;
on a Mac and on Linux you run it in your own shell, and it saves the code as a picture for you to open for the person.

- Windows (x86_64, with a TPM 2.0 security chip): first, if `net session` succeeds in your shell it is already an
  administrator and the install would open no window: ask the person to run the command below in a PowerShell window
  of their own. If `whoami /groups` lacks `BUILTIN\Administrators`, the person's account is not an administrator: stop,
  since another administrator's password would install for that account. Otherwise run this in the background; it ends
  when the person closes the window it opens:

  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://tuelo.app/install.ps1 | iex"
  ```

  Windows asks the person to approve an administrator prompt, then the installer opens its own window, shows the QR
  code there and waits with `Press any key to close.` The person reads you the result and keeps the window open until
  step 2 is done.

- Mac (Apple silicon, macOS 14 or later, not a virtual Mac) and Linux (x86_64, Ubuntu): run this in your own shell
  and read its output to the end:

  ```bash
  curl -fsSL https://tuelo.app/install.sh | bash
  ```

  After the setup link it prints `The QR code is saved as a picture: <path>.` Open that picture for the person: on a
  Mac with `open "<path>"`, which shows it in Preview; on Linux, if `DISPLAY` or `WAYLAND_DISPLAY` is set in your
  shell, with `xdg-open "<path>"`. On Linux with neither, the machine has no desktop: show the person the setup link in
  your reply only.

Done when the output shows `Join this Mac from the Tuelo app with this setup code:` (Linux: `this machine`; Windows:
`this PC`), a link starting `https://tuelo.app/pair#` (good for one hour) and `Service running.`, and the QR code is in
front of the person: in the Windows window, or in the picture you opened. On a Mac, the lines after it name two Privacy
& Security switches for showing and controlling the Mac's screen: the person's, only if they want it.

Tuelo's sessions run Claude Code on the machine, as this user. If `claude --version` finds none, tell the person to
install it before they start a session; they sign it in from the Tuelo app.

## 2. Connect a device to this machine

Tell the person: "In the Tuelo app, choose Scan Setup Code, and scan the QR code." On a Mac, the button is Paste Setup
Link…: give the person the link in your reply, or they copy it from the Windows install window, and they paste it.
For a later machine: on an iPhone, Scan Setup Code is the last row of the Machines view; on an iPad or a Mac, it is
under Add at the foot of the list. A code works once, for one hour. On a Mac, the Tuelo Agent, and the app on the
device, may ask to allow the local network: the person says Allow. Done when the app says "<machine> Added" and the
machine's row shows "Home" or "Direct". Each machine has its own code; a fresh one comes from this, run in a terminal
window of the person's own, or on a Mac or Linux in your shell, where it saves the picture as the installer does:

- Mac: `~/tuelo/Tuelo\ Agent.app/Contents/MacOS/tuelo-agent --pair`
- Linux: `~/tuelo/tuelo-agent --pair`
- Windows, in PowerShell: `& "$env:ProgramFiles\Tuelo\tuelo-agent.exe" --pair`

## Only when it applies

- NO APP YET: the iPhone and iPad app (iOS 26 or later) comes by a TestFlight invitation from whoever invited them;
  without one there is none yet. The Mac app (macOS 26 or later) is `Tuelo-<version>.dmg` on
  https://github.com/oviano/tuelo/releases, in the release named `tuelo-v<version>` (not the one named `v<version>`,
  which holds the Tuelo Agent): they open it and drag Tuelo to Applications.
- MORE THAN ONE MACHINE OR DEVICE: after the FIRST machine is added and they press Done, they right-click its row
  (long-press on iPhone and iPad) › Move to Network › New Network (New Network… on iPhone and iPad) and name it, such as
  Home. A LATER machine then joins it by itself: on its Added page, Network reads Home (if not, they choose Home).
  A FURTHER DEVICE joins every machine of the network at once: on a device already in, Settings › Add a Device…, and
  with that page still open, on the new device, Scan Setup Code (Paste Setup Link… on a Mac).
- A CLAUDE SESSION FROM THE APP: on the machine's row, "+" › New Claude Session…, pick a folder, Start.
- LINKED WITH SOMEONE: whoever invited them makes the code on their own session: the ••• button (More) › Linked
  Sessions › Invite a Session…, then Copy Code, sent privately. The person pastes it on the Claude session they started
  from the app, found by its title in the list: open it, ••• (More) › Linked Sessions › Link with Invite Code (on a
  Mac, Link with Invite Code…), Paste, Link. The page's first row, "Your session", shows which session it is. The first
  time, the app asks for Your Name.

## If something goes wrong

For you alone. Stop, show the person the lines, say what is theirs to do. The Tuelo Agent's log, `tuelo-agent.log`,
is in `~/Library/Application Support/tuelo/tuelo-agent` (Mac), `~/.config/tuelo/tuelo-agent` (Linux) or
`%LOCALAPPDATA%\tuelo\tuelo-agent` (Windows).

- Linux: `ERROR: The libraries the program needs are missing:` and a `sudo apt install …` line: the person runs it (it
  asks their password), then you run the install again.
- Mac: `ERROR: The Tuelo app runs the Tuelo Agent on this Mac.`: the person turns off "Run sessions on this Mac" in the
  Mac app's Settings › Machines, then you run the install again.
- Windows: `ERROR: The Tuelo Agent cannot start on this machine:` naming the TPM. None switched on, or a version 1.2
  chip: the PC needs a TPM 2.0 chip switched on in its firmware settings (on a work PC, its IT does that); a virtual PC
  with a software TPM 2.0 works; never change a firmware setting yourself. Windows' TPM service not running: the person
  starts it in Services. Tuelo stays installed and its agent starts once that is put right; then the person runs the
  `--pair` command of step 2 in a PowerShell window of their own for a code.
- Windows: the install ended at the approval prompt: it needs approval from the person's own account, which must be an
  administrator; nothing was changed. `restart this PC to finish Microsoft's Visual C++ runtime`: the person restarts,
  then you run the install again.
- Windows: commands may run in Git Bash: keep the PowerShell command above, in double quotes as shown.
- Mac or Linux: no `The QR code is saved as a picture` line in the output: show the person the setup link in your
  reply only.
- The row says "Not connected": the device must reach the machine directly, on the same network or VPN. Tuelo's relay is
  off by default: leave it off. "Update needed": run the installer again on the machine.
- `claude` is not found after Claude Code's own installer: the person adds `~/.local/bin` to the `PATH`; the Tuelo
  Agent looks there itself.
- A Linked Sessions page with both ways in dimmed ("must allow other devices to connect"): stop, say so; that setting
  is the person's. A red "could not reach … Both must be awake, on the same network or VPN": check that, then Link
  again with the same code. "already been used", or "ran out": ask whoever invited them for a new code.
