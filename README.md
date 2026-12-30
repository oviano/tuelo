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
  stands first with a red mark, and its notification can come through your Focus. An outcome you were waiting on waits
  there too, under To read. Open it and the Chief of Staff explains it, with nothing asked of you. The work you have
  decided on stands on the same list: waiting, being worked on, done. A change or pictures put up for you to review open
  with "View the change" or "View the pictures" on the question or notice about them.
- **Only you answer.** A worker's question or permission request goes to its lead, which passes it up to you. Neither
  Tuelo nor another session answers one for you.
- **Sessions that run on.** When its conversation grows long, a session can start itself afresh with a recap of where
  it stands, keeping its lead, its workers, its Work list and the prompts it has timed for itself. One you killed has
  its workers, its Work list and its timed prompts back when you resume its conversation.

[![The Chief of Staff's page in Tuelo, with the sessions it leads under its row](pictures/lead.png)](pictures/lead.png)

*The Chief of Staff, with its workers under it.*

[![The Chief of Staff's Work list in Tuelo, with two questions waiting under To decide](pictures/work.png)](pictures/work.png)

*The Chief of Staff's Work list: questions wait for you while the team works on.*

How you run the team is yours: Tuelo gives the sessions the tools and leaves the method to you. The Chief of Staff
runs in orchestration mode: it brings you a question card only in a turn your pick of an item opened; everything else
waits on your Work list. Claude Code is supported today; Gemini and Codex are planned.

Each session is an ordinary session of its tool. It runs with your own settings, which Tuelo never changes, and its
conversation is kept where the tool keeps it, so you can resume it there without Tuelo; only Tuelo's own tools are
missing there. A small program on each machine, the Tuelo Agent, keeps your sessions, and the Tuelo app on your devices
connects to it. The app also opens a terminal on any of your machines, and shows and controls a machine's screen.

## AI sessions

How to do each thing in the app is in the [user guide](user-guide/).

Start one on any of your machines, in a folder of your choice
([Start a Claude session](user-guide/sessions.md#start-a-claude-session)). The conversation lives on the machine and
keeps running while no device is connected; every device of yours sees the same conversation, can send prompts, and
answers its questions and permission requests. A worker stands under its lead's row.

You can send a message while Claude is working: it waits for Claude to take it in, and Claude replies briefly at once
([Write while Claude works](user-guide/conversation.md#write-while-claude-works)).

### Linked sessions

You can link a session of yours with another person's, so that the two can exchange messages, by an invite code one of
you sends the other
([Make a linked-session invite](user-guide/workers-and-linked-sessions.md#make-a-linked-session-invite)). Only messages
pass between the two, either of you can unlink, and each machine must allow other devices to connect. On the Linked
Sessions page you can also give the other session a name of your own, which the other person never sees
([Name a linked session](user-guide/workers-and-linked-sessions.md#name-a-linked-session)).

### Claude Code on the machine

Claude sessions run the machine's own Claude Code, as the user the Tuelo Agent runs as. Install it for that user first.
On a Mac or Linux the Tuelo Agent finds it in `~/.local/bin`, `/opt/homebrew/bin` or `/usr/local/bin`, else on the
`PATH`; on Windows, in `.local\bin` of the user's folder, else on the `PATH`, one installed with npm last.

Sign it in from the app
([Add an account, sign in or renew](user-guide/accounts-and-usage.md#add-an-account-sign-in-or-renew)), or on the
machine itself, with `claude`. A machine can hold several accounts, and switching moves every session on it, running and
new, to the one you choose ([Switch account](user-guide/accounts-and-usage.md#switch-account)).

## Terminals and screens

- **Terminals:** a shell on the machine. It keeps running across disconnects, and reconnecting from any device picks it
  up where you left off ([Open a terminal](user-guide/terminal-and-screen.md#open-a-terminal)).
- **Screens:** the app shows a Mac, a Windows PC or a Linux desktop (X11), to control with keyboard and mouse; a Mac's
  while its user is signed in. Only a device on your list, joined with a setup code, can open one. The picture and sound
  go only to the device viewing, encrypted on the way, and are not recorded
  ([View a machine's screen](user-guide/terminal-and-screen.md#view-a-machines-screen)).

## What you need

- **On each machine:** the Tuelo Agent (below), and [Claude Code](https://docs.claude.com/en/docs/claude-code)
  installed for the same user, for its AI sessions. Claude Code can be signed in from the app.
- **Machines:** a Mac with Apple silicon (macOS 14 or later), not a virtual Mac: the Tuelo Agent keeps its key in the
  Mac's Secure Enclave, which a virtual Mac does not have; Linux on x86_64 (built for Ubuntu); Windows on x86_64, with a
  TPM 2.0 security chip, where the Tuelo Agent keeps the PC's key.
- **Devices:** the Tuelo app on iPhone or iPad (iOS 26 or later), or on a Mac with Apple silicon (macOS 26 or later).
  The iPhone and iPad app is in beta through TestFlight, by invitation; the Mac app is a disk image on the
  [releases page](https://github.com/oviano/tuelo/releases): take the newest one not marked "Pre-release". One marked
  "Pre-release" is a beta.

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

This installs the release that is out for everyone. On a machine that has a higher one, a beta, it says so in one line
and installs everyone's in its place. To install a particular release, add its version:

```bash
curl -fsSL https://tuelo.app/install.sh | bash -s -- --version <version>
```

The app and the machines go together as one release: the app lists a machine of an older release as "Update needed"
until it is updated from the app.

What the installer does:

- **Mac:** puts the Tuelo Agent app in `~/tuelo` and starts it at login. No administrator is needed; do not use
  `sudo`. A Tuelo Agent already in `/Applications` is updated there; the installer asks for an administrator's
  password only where that app belongs to the whole Mac, not to you, and updates from the app ask for none. At a first
  install on macOS 15 or later, macOS asks whether Tuelo Agent may find devices on your local network: choose Allow.
  Next macOS asks whether Tuelo Agent may see this Mac's screen: choose Open System Settings and turn on Tuelo Agent
  there. On macOS 15 or later one more window follows, about its private window picker: choose Allow. The installer
  waits for each answer; to go on without one, click its window and press Return. Last comes controlling this Mac from
  your other devices: the installer says how many presses it takes and gives you ten seconds to leave it out, then says
  each step. If you left it out, open this Mac's screen in the app on another device later and tap, click or type
  there: this Mac then shows where to switch it on, and the device says the steps. Updates keep all of these.
- **Linux:** puts the Tuelo Agent in `~/tuelo` and runs it as a systemd user service. No `sudo` is needed for the
  install itself; if the machine lacks a library it needs, the installer stops and names the `sudo apt install` command
  to run first. It also says whether this machine's screen can be shown.
- **Windows:** asks once for an administrator's approval, then puts Tuelo in `C:\Program Files\Tuelo`. A service,
  Tuelo Screen Service, starts with the PC and keeps the Tuelo Agent running for you. The installer may install
  Microsoft's Visual C++ runtime (Windows may ask for a restart) and Tuelo's virtual display and mouse, and lists Tuelo
  Agent in Settings › Apps.

Each installer ends with **"Service running."** and a **setup code**: a QR code and its link, good for one hour. The QR
code is drawn where the installer runs in a terminal wide enough for it; anywhere else (an AI agent's shell, say) it is
saved as a picture instead, and the installer names the picture's file. The picture is for you alone, and it is removed
with its code.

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
# Mac (/Applications/Tuelo\ Agent.app/... where the app is there)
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

A device you already use shows a code that lets the new one in to a network
([Add an iPhone, iPad or another Mac](user-guide/machines-networks-devices.md#add-an-iphone-ipad-or-another-mac)). With
the code's page still up, the first device to join by it is let in at once; one that joins later waits, let in to none
of your machines, until you answer
([Approve a new device](user-guide/machines-networks-devices.md#approve-a-new-device)). Once let in, a device has all
your machines, and reaches them locally or over a VPN, and from anywhere if their relay is on, each machine telling
where it is; add a machine that cannot reach the relay at all with its own setup code (see the relay's known gap below).
A device you no longer have is removed in the app ([Remove a device](user-guide/networks.md#remove-a-device)).

## The app's lock

The app is locked when it opens, and Face ID, Touch ID or the device's passcode (a Mac's password) opens it. When it
locks and how to turn it off: [Lock](user-guide/lock.md).

## Notifications

The app notifies you when a session needs you (a question, a permission request, or a turn that ends waiting for your
decision), when a session finishes or has news for you after working by itself, when one reaches its usage limit and when
it carries on after the reset, and when a terminal rings its bell or sends its own notification (OSC 9 or OSC 777).
Nothing is sent for a session you are looking at. It also tells you when a new device wants to join with your setup
code, when one has joined, and when a Claude sign-in is about to end or has ended
([Notifications](user-guide/notifications.md)).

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

## Installing with an AI agent

Tell your AI agent on the machine "Set up Tuelo from
https://github.com/oviano/tuelo/blob/HEAD/SETUP_WITH_AI.md": it installs the Tuelo Agent and takes you through
connecting a device, step by step. What you do by hand:

- On a Mac, and on Linux with a desktop, the AI agent opens a picture of the QR code for you. On Linux with no
  desktop, it shows you the setup link instead.
- On Windows, approve the administrator prompt the installer raises; keep the install window open until the device has
  joined.
- Allow the local network when the Mac or the app asks.
- Scan the QR code with Scan Setup Code on your iPhone or iPad, or paste the link with Paste Setup Link on a Mac.
- Sign Claude Code in: in the app (Add Account…) or with `claude` on the machine; the browser step is yours.
- On a Mac, answer macOS's questions on its screen as the installer explains them, controlling the Mac last. If you left
  that out, open the Mac's screen in the app on another device later and tap, click or type there: the Mac then shows
  where to switch it on, and the device says the steps.
- Use `sudo` or an administrator prompt where a step needs one.

## Updating

When a release is out, the machine's row in the app says "Update available"; update it from the app
([Update a machine](user-guide/updating.md#update-a-machine)).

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
| `allow_other_devices` | `true` | Let your other devices and machines reach this one. `false`: only the Tuelo app on this machine reaches it, by any route, and its sessions work with no other machine; notifications still arrive |
| `bind_port` | `8025` | The port the Tuelo Agent listens on, TCP and UDP |
| `bind_address` | all addresses | The address it listens on, while other devices are allowed |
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

On Linux the Tuelo Agent stops and no longer starts at login; its files and data stay, to delete by hand. On a Mac it
stops the Tuelo Agent and removes the app, from `~/tuelo` or `/Applications`. An app in `/Applications` that belongs to
the whole Mac needs an administrator's password, and stays while another user of the Mac runs it. Its data stays, to
delete by hand. On Windows its files and data are removed, and the PC's key from its security chip, so a PC installed
again is a new machine to your devices.

## Troubleshooting

- **The app cannot reach the machine:** with the relay off, the device must reach the machine locally, or over a VPN
  or Tailscale. Port 8025 must be open for TCP and UDP. On a Mac, macOS must also allow Tuelo Agent its local network:
  the Mac's page in the app says when it hasn't, and what to do there.
- **After a restart on macOS 15, the local network is gone:** the Mac's terminals and screen don't show on your devices,
  even where its page still says Home, and commands in its sessions that go to your local network say "No route to
  host", although Tuelo Agent is switched on under Local Network. In System Settings › Privacy & Security › Local
  Network, turn **Tuelo Agent** off, then on again. This cuts connections that commands have open, and they have to be
  made again. The local network works again at once, sessions already open included. It can happen again after a later
  restart.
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

The Tuelo Agent is released under the [MIT License](LICENSE). The app names the open-source software in it, with its
licences, under **Acknowledgements**: in the **Help** menu on a Mac, at the bottom of Settings on iPhone and iPad.
