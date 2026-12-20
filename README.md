# Tuelo

Let a Chief of Staff take care of the work, and answer its questions in your own time while the team works. Tuelo runs
a team of AI sessions on the Macs, Linux and Windows machines you own, and you talk to one of them, the Chief of Staff,
from your iPhone, iPad or Mac.

- **A Chief of Staff and its workers.** The Chief of Staff starts worker sessions on its own machine or on another of
  its network, gives them work, reads them and stops them. One of them can be a Team Lead, with workers of its own one
  level further down. Each reports back to its lead soon after it comes to rest, so its lead hears how the work went
  without you passing it on.
- **Questions on a Work list.** The Chief of Staff keeps a Work list of the questions it has for you, and carries on.
  You pick one when it suits you, and the Chief of Staff takes it up. A question that cannot wait is marked urgent: it
  stands first with a red mark, and its notification can come through your Focus. An outcome you were waiting on waits there too,
  To read: open it and the Chief of Staff explains it, with nothing asked of you. The work you have decided on stands on the same
  list: waiting, being worked on, done. A change or pictures to review come to you as a link in the conversation.
- **Only you answer.** A worker's question or permission request goes to its lead, which passes it up to you. Neither
  Tuelo nor another session answers one for you.
- **Sessions that run on.** When its conversation grows long, a session can start itself afresh with a recap of where
  it stands, keeping its lead, its workers, its Work list and the prompts it has timed for itself. One you killed has
  its workers, its Work list and its timed prompts back when you resume its conversation.

[![The Chief of Staff's page in Tuelo, with the sessions it leads under its row](pictures/lead.png)](pictures/lead.png)

*The Chief of Staff, with its workers under it.*

[![The Chief of Staff's Work list in Tuelo, with two questions waiting under To decide](pictures/work.png)](pictures/work.png)

*The Chief of Staff's Work list: questions wait for you while the team works on.*

How you run the team is yours: Tuelo gives the sessions the tools and leaves the method to you. To start from one, ask
a session to set up an orchestration: it asks you a few questions, each with the answer it recommends, then writes the
files the Chief of Staff works by, yours to change. The Chief of Staff runs in orchestration mode: it brings you a
question card only in a turn your pick of an item opened; everything else waits on
your Work list. Claude Code is supported today; Gemini and Codex are planned.

Each session is an ordinary session of its tool. It runs with your own settings, which Tuelo never changes, and its
conversation is kept where the tool keeps it, so you can resume it there without Tuelo; only Tuelo's own tools are
missing there. A small program on each machine, the Tuelo Agent, keeps your sessions, and the Tuelo app on your devices
connects to it. The app also opens a terminal on any of your machines, and shows and controls a machine's screen.

## AI sessions

Start one with a machine's "+" › New Claude Session…, in a folder of your choice. The conversation lives on the
machine and keeps running while no device is connected; every device of yours sees the same conversation, can send
prompts, and answers its questions and permission requests. A worker stands under its lead's row.

Send a message while Claude is working and it waits in the box above the field, and stands on the page where you sent
it, in a dashed outline. Within a few seconds Claude's short reply stands under it. When Claude takes the message in,
the outline turns solid where it stands. Each reply uses a little of your allowance: **Settings › Quick replies while
Claude works** turns them off.

### Linked sessions

You can link a session of yours with another person's, so that the two can exchange messages: choose **Linked
Sessions** in the session's menu, send them an invite code, or use one they sent you. Only messages pass between the
two, either of you can unlink, and each machine must allow other devices to connect.

### Claude Code on the machine

Claude sessions run the machine's own Claude Code, as the user the Tuelo Agent runs as. Install it for that user first.
On a Mac or Linux the Tuelo Agent finds it in `~/.local/bin`, `/opt/homebrew/bin` or `/usr/local/bin`, else on the
`PATH`; on Windows, on the `PATH`.

To sign it in from the app, tap the usage meters on the machine's row (or choose Claude Account… from a session's
menu), then **Add Account…**. The app opens Claude's sign-in page; sign in there, and paste the code it shows back into
the app. A machine can hold several accounts, each signed in there once: tapping another, then **Switch**, moves every
session on that machine to it, running and new. One marked "Not signed in" has its own **Sign In** button. You can also
sign in on the machine itself, with `claude`.

## Terminals and screens

- **Terminals:** "+" › New Terminal opens a shell on the machine. It keeps running across disconnects, and reconnecting
  from any device picks it up where you left off.
- **Screens:** "+" › New Screen shows a Mac, a Windows PC or a Linux desktop (X11), to control with keyboard and
  mouse; a Mac's while its user is signed in. Only a device on your list, joined with a setup code, can open one. The
  picture and sound go only to the device viewing, encrypted on the way, and are not recorded. In the Mac app, copied
  text is shared both ways while you view (Edit › Use Shared Clipboard).

## What you need

- **On each machine:** the Tuelo Agent (below), and [Claude Code](https://docs.claude.com/en/docs/claude-code)
  installed for the same user, for its AI sessions. Claude Code can be signed in from the app.
- **Machines:** a Mac with Apple silicon (macOS 14 or later), not a virtual Mac: the Tuelo Agent keeps its key in the
  Mac's Secure Enclave, which a virtual Mac does not have; Linux on x86_64 (built for Ubuntu); Windows on x86_64, with a
  TPM 2.0 security chip, where the Tuelo Agent keeps the PC's key.
- **Devices:** the Tuelo app on iPhone or iPad (iOS 26 or later), or on a Mac with Apple silicon (macOS 26 or later).
  The iPhone and iPad app is in beta through TestFlight, by invitation; the Mac app is a disk image on the
  [releases page](https://github.com/oviano/tuelo/releases).

## Install the Tuelo Agent

On the machine, as the user whose sessions it will run:

```bash
# macOS or Linux
curl -fsSL https://tuelo.app/install.sh | bash
```

```powershell
# Windows, in PowerShell
irm https://tuelo.app/install.ps1 | iex
```

```cmd
:: Windows, in CMD
curl -fsSL https://tuelo.app/install.cmd -o install.cmd && install.cmd && del install.cmd
```

To install a particular release, add its version:

```bash
curl -fsSL https://tuelo.app/install.sh | bash -s -- --version <version>
```

The app and the machines go together as one release: the app lists a machine of an older release as "Update needed"
until it is updated (from the app, or by running the installer again).

What the installer does:

- **Mac:** puts the Tuelo Agent app in `~/tuelo` and starts it at login. No administrator is needed; do not use
  `sudo`. To let Tuelo show and control this Mac's screen, turn on Tuelo Agent once in System Settings › Privacy &
  Security › Screen & System Audio Recording, and again under Accessibility. Updates keep both.
- **Linux:** puts the Tuelo Agent in `~/tuelo` and runs it as a systemd user service. No `sudo` is needed for the
  install itself; if the machine lacks a library it needs, the installer stops and names the `sudo apt install` command
  to run first. It also says whether this machine's screen can be shown.
- **Windows:** asks once for an administrator's approval, then puts Tuelo in `C:\Program Files\Tuelo`. A service,
  Tuelo Screen Service, starts with the PC and keeps the Tuelo Agent running for you. The installer may install
  Microsoft's Visual C++ runtime (Windows may ask for a restart) and Tuelo's virtual display and mouse, and lists Tuelo
  Agent in Settings › Apps.

Each installer ends with **"Service running."** and a **setup code**: a QR code and its link, good for one hour. The QR
code is drawn only where the installer runs in a terminal wide enough for it; otherwise the link is shown alone.

## Add a machine to the app

- **iPhone or iPad:** choose **Scan Setup Code** (on the first page; later, among the rows at the foot of the machines
  list on iPhone, or Add at the foot of the list on iPad) and scan the QR code. Or copy the link and use the **Paste**
  button under Paste Link on the same page.
- **Mac:** choose **Paste Setup Link…** (on the first page; later, Add at the foot of the machines list) and paste the
  link.

There is nothing to type: no address and no digits. The app says the machine was added ("ubuntu-dev Added", for a
machine named ubuntu-dev), and it appears in your list with its sessions. This device reaches it locally or over a VPN,
and from anywhere if its relay is on. Its row says how it is reached: "Home" (by its name on the local network) or
"Direct", with the round trip in milliseconds, "Relay", or "Not connected".

A setup code works once, lasts an hour, and stops working after 20 wrong attempts. Anyone who can run commands as the
user the Tuelo Agent runs as can make one, so show it only to a device that is yours. With the relay off (the default,
see below) the device must reach the machine directly while it joins: locally, or over a VPN or Tailscale.

### A fresh setup code

Run this on the machine, as the same user:

```bash
# Mac
~/tuelo/Tuelo\ Agent.app/Contents/MacOS/tuelo-agent --pair

# Linux
~/tuelo/tuelo-agent --pair
```

```powershell
# Windows (PowerShell, as yourself, not as another administrator)
& "$env:ProgramFiles\Tuelo\tuelo-agent.exe" --pair
```

It shows the QR code and link, and "Good for one hour." Run over SSH from the device that will scan it, it draws the
QR code in that terminal. At most four codes can be on show at once.

## Add another of your devices

In the app, your machines can be grouped under a heading called a network. The machines of one network work together
and share one list of your devices, so a device let in to a network is let in to each of its machines.

Add a Device lets a new device in to a network with a code shown on a device you already use, so it needs a network:
right-click a machine (long-press on iPhone and iPad) and choose Move to Network › New Network.

1. On a device already in, open **Settings › Add a Device…** (or a machine's Edit Machine › Devices › Add a Device…).
   It shows a QR code headed with the network it adds to ("Adding to Home", for a network named Home), with Copy
   Link and Share Link.
2. On the new device, choose Scan Setup Code, or Paste Setup Link on a Mac.

With the code's page still up, the first device to join by it is let in at once. Once let in, a device has all your
machines, and reaches them locally or over a VPN, and from anywhere if their relay is on, each machine telling where it
is; add a machine that cannot reach the relay at all with its own setup code (see the relay's known gap below).

If a device joins with that code after you have left its page, or after the app locked with the page up (with the lock
off: after the app went behind), it waits outside, let in to none of your machines, until you answer. The app asks you,
with a notification if you are not in it, and both devices show the same number. Check that the two match, then choose
**Add** to let the device in to the network, or **Don't Add** (**Cancel** on a Mac) to keep it out. With no answer in
ten minutes the wait ends, and nothing is let in.

That code works once, for ten minutes. A device you no longer have is removed from a machine's Edit Machine page,
under Devices.

## The app's lock

The app is locked when it opens, and again when you have been away from it for a minute on iPhone and iPad. On a Mac it
locks only when the Mac does: at once when the Mac or its screen sleeps, or you switch to another user, never while
you are reading it. Face ID, Touch ID or the device's passcode (a Mac's password) opens it. Sessions keep running while
it is locked. To turn it off: **Settings › Security**.

With the lock on, a device with no passcode must be given one before the app opens.

## Notifications

The app notifies you when a session needs you (a question, a permission request, or a turn that ends waiting for your
decision), when a session finishes or has news for you after working by itself, when one reaches its usage limit and when
it carries on after the reset, and when a terminal rings its bell or sends its own notification (OSC 9 or OSC 777).
Nothing is sent for a session you are looking at. A question kept on a Work list arrives quietly, in Notification Centre
alone; an urgent one is Time Sensitive, so it can come through a Focus (turn that off for Tuelo in the device's
notification settings). It also tells you when a new device wants to join with your setup
code, when one has joined, and when a Claude sign-in is about to end or has ended.

Notifications always go through Tuelo's relay, whatever the relay setting below: the machine needs outbound HTTPS to
`relay.tuelo.app` on port 443, and the app needs notification permission.

## The relay

Every machine is reached **directly**: locally, or over a VPN or Tailscale. Tuelo's relay can also
carry a device's connection to a machine from anywhere, but **it is off by default on every machine**.

With the relay off, a machine:

- is reached only directly, and is joined only directly;
- still sends its notifications through the relay;
- cannot be reached from elsewhere to act on a notification (an answer from the lock screen or a Watch);
- hears that you removed a device only when one of your devices, or another of your machines, next connects to it
  directly; until then the removed device still gets its notifications.

**Known gap with the relay off:** a device let in by Add a Device does not reach a machine that cannot reach the relay at
all, not even for its notifications. Scan that machine's own setup code on that device (a fresh one, above; paste its
setup link on a Mac): the app says the machine is already added ("ubuntu-dev Already Added"), and from then on reaches
it locally or over a VPN.

### Turning the relay on

It is a setting for the machine's administrator, made with the system's own tool, and read when the Tuelo Agent starts:

```bash
# Linux
sudo install -d -m 755 /etc/tuelo
echo '{"RelayRoute": true}' | sudo tee /etc/tuelo/policy.json
systemctl --user restart tuelo-agent

# Mac
sudo defaults write /Library/Preferences/app.tuelo.agent RelayRoute -bool true
launchctl kill SIGUSR1 gui/$(id -u)/app.tuelo.agent
```

```cmd
:: Windows, in an administrator's command prompt
reg add "HKLM\SOFTWARE\Policies\Tuelo" /v RelayRoute /t REG_DWORD /d 1 /f
```

On Windows, then end `tuelo-agent` in Task Manager: the Tuelo Screen Service starts it again. To turn the relay off,
remove the setting (or set it to `false`, or `0` on Windows) and restart the Tuelo Agent the same way.

The Tuelo Agent says which way it started in its log, `tuelo-agent.log` in its data folder (below):
`The relay route is on (...)`, or `The relay route is off (...)` with the reason. A setting that ordinary users could
change is ignored, and the relay stays off.

## Installing with Claude

A person's own Claude Code can do most of this on the machine. Steps it can run:

1. Check Claude Code is installed for this user: `claude --version`.
2. Run the installer for the system (above) and read its output to the end: it should say "Service running." and show
   a setup code.
3. On Linux, if the installer names missing libraries, run the `sudo apt install` command it gives (with the person's
   approval), then the installer again.
4. Give the person the setup link from the output. It is a secret: give it only to them.
5. To turn the relay on, run the commands above for the system, only if the person wants it.

What the person does by hand:

- On Windows, approve the administrator prompt the installer raises.
- Scan the QR code with Scan Setup Code on their iPhone or iPad, or paste the link with Paste Setup Link on a Mac.
- Sign Claude Code in: in the app (Add Account…) or with `claude` on the machine; the browser step is theirs.
- On a Mac, for the screen, turn on Tuelo Agent in Screen & System Audio Recording and Accessibility.
- Use `sudo` or an administrator prompt where a step needs one.

## Updating

When a release is out, the machine's row in the app says "Update available"; update it from the row's "+" or from the
machine's page. Or run the installer again on the machine.

## Running the Tuelo Agent

To restart the Tuelo Agent and follow its log:

```bash
# Mac
launchctl kill SIGUSR1 gui/$(id -u)/app.tuelo.agent
tail -f ~/Library/Logs/tuelo-agent/stderr.log

# Linux
systemctl --user restart tuelo-agent
journalctl --user -u tuelo-agent -f
```

On Windows, end `tuelo-agent` in Task Manager: the Tuelo Screen Service starts it again. Its log is
`tuelo-agent.log` in its data folder.

The Tuelo Agent's data folder holds its `settings.json` and its log, `tuelo-agent.log`:

| System | Data folder |
|---|---|
| Mac | `~/Library/Application Support/tuelo/tuelo-agent` |
| Linux | `~/.config/tuelo/tuelo-agent` |
| Windows | `%LOCALAPPDATA%\tuelo\tuelo-agent` |

On Windows the folder belongs to the PC, so a roaming profile never carries it to another. Earlier releases kept it in
`%APPDATA%\tuelo\tuelo-agent`: the Tuelo Agent moves it across by itself, at a start when no session of it is still
running, keeping the PC's pairings and sessions; until then it goes on using the earlier folder.

Settings you may change, then restart the Tuelo Agent:

| Setting | Default | What it does |
|---|---|---|
| `bind_port` | `8025` | The port the Tuelo Agent listens on, TCP and UDP |
| `bind_address` | all addresses | The address it listens on |
| `push_notifications.enabled` | `true` | Send notifications |

## Uninstall

```bash
# Linux
~/tuelo/install-ubuntu.sh --uninstall

# Mac: the installer inside the release's archive, tuelo-agent-<version>-macos-multi.tar.gz from
# https://github.com/oviano/tuelo/releases, unpacked
./install-macos.sh --uninstall
```

On Windows: Settings › Apps › Installed apps › Tuelo Agent › Uninstall, or in PowerShell
`irm https://tuelo.app/uninstall.ps1 | iex`.

On a Mac or Linux the Tuelo Agent stops and no longer starts at login; its files and data stay, to delete by hand. On
Windows its files and data are removed, and the PC's key from its security chip, so a PC installed again is a new
machine to your devices.

## Troubleshooting

- **The app cannot reach the machine:** with the relay off, the device must reach the machine locally, or over a VPN
  or Tailscale. Port 8025 must be open for TCP and UDP.
- **No setup code:** `--pair` says why: this machine cannot keep its key (it names what to put right; the install ends
  failed), the Tuelo Agent was not ready within 30 seconds (check its log; the install ends failed), or the codes on
  show are at their cap (each runs out within the hour; the install ends with a warning).
- **A session will not start:** Claude Code must be installed for the Tuelo Agent's user, and signed in.
- **No notifications:** allow notifications for Tuelo in the device's settings, and check that the machine can reach
  `relay.tuelo.app` over HTTPS.

## Security

- Every connection is encrypted. A device's first connection, its join, is bound to the machine's own certificate by
  the setup code's exchange; every later connection is pinned to that certificate.
- A device joins by a setup code, proved by SPAKE2+ (RFC 9383): the code is used once and lasts an hour at most.
- Each device has its own key, kept in its Secure Enclave or Keychain.
- Letting a device in, or removing one, is signed only under your Face ID, Touch ID or passcode check.
- A device you let in can do everything the Tuelo Agent's user can do on the machine, including running commands. Show a
  setup code only to a device that is yours.

## License

The Tuelo Agent is released under the [MIT License](LICENSE).
