<div align="center">

<img src="src/fd_logo.png" alt="Logo" width="64" />

# wallboxHMI

**Touchscreen interface for EV charging stations, built with Qt 5 and QML**

[![Build](https://github.com/fevz10/wallboxHMI/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/fevz10/wallboxHMI/actions/workflows/build.yml)
[![License: GPL v3](https://img.shields.io/badge/license-GPLv3-blue.svg)](LICENSE)
![Qt 5](https://img.shields.io/badge/Qt-5-41CD52?logo=qt&logoColor=white)
![C++11](https://img.shields.io/badge/C%2B%2B-11-00599C?logo=cplusplus&logoColor=white)
![Platform: Linux](https://img.shields.io/badge/platform-Linux-lightgrey)

[Features](#features) · [Screens](#screens) · [Getting started](#getting-started) · [Configuration](#configuration) · [On the display](#on-the-display) · [Interfaces](#interfaces) · [Testing](#testing)

</div>

<div align="center">

![A charging session on the screen: the car arrives, the CCS-2 plug goes in, energy runs through the cable and a check mark ends the session](docs/images/demo.gif)

</div>

wallboxHMI is the driver-facing screen of an EV charging station. It guides the driver through a charging session,
shows live charging data and sends the start and stop commands to the charge controller over CAN. It runs on the
800 × 480 DWIN **DMT80480T050_36WTC** Linux display.

Together with [ocpp_client](https://github.com/fevz10/ocpp_client), the station can also be managed by an
OCPP 1.6J server. Without it, the HMI works on its own with a local list of RFID cards.

## Features

- **One thing per screen.** Plug in, identify, charge, unplug: a step indicator at the top always shows where the
  driver is, and every screen has one task and one main button.
- **A scene that tells the story.** The station, its cable and the car stay on the screen for the whole session. The
  car arrives, the CCS-2 plug goes in, blue light runs through the cable while energy flows, and a check mark ends
  the session.
- **Live data that can be read from a step away.** The state of charge is the largest thing on the screen. Power,
  energy and time follow, voltage and current are there for those who look for them.
- **Four languages.** Turkish, English, German and Russian. The driver changes the language with one tap; a minute
  later the station is back in its own language for the next driver.
- **Dark and light theme**, chosen in the admin panel.
- **Several ways to start:** RFID card, remote start from the OCPP server (for example after scanning the QR code),
  or automatically when the cable is plugged in.
- **Station status:** the screen says when the OCPP server has reserved the station or taken it out of service, and
  the status bar shows the network and the connection to the server.
- **Admin panel:** network information, OCPP server settings, QR code text, RFID cards (stored in SQLite), default
  language, theme and animations.
- **Made for a display without a GPU.** Everything is drawn by the CPU and runs smoothly on the display above.
  Animations can be turned off.

## Screens

| Plug in | Identify |
| :-----: | :------: |
| ![Home screen: the CCS-2 plug waits at the station](docs/images/home.png) | ![QR code and the request to scan a card](docs/images/start.png) |
| **Charge** | **Unplug** |
| ![State of charge, power, energy and time while energy runs through the cable](docs/images/charging.png) | ![Summary of the session with a check mark](docs/images/done.png) |
| **Language** | **Light theme** |
| ![Sheet with the four languages](docs/images/language.png) | ![Charging screen in the light theme](docs/images/light.png) |

<details>
<summary>Admin panel</summary>

![Admin panel: default language, theme and animations](docs/images/settings.png)

</details>

## How it works

```mermaid
flowchart LR
    Server["OCPP 1.6J server"] <-->|WebSocket| Client["ocpp_client"]
    Client -->|"/tmp/myfifo<br/>/tmp/ocpp_status"| HMI["wallboxHMI"]
    HMI -->|"CAN 0x400<br/>start / stop"| Controller["Charge controller"]
    Controller -->|"CAN status and<br/>measurements"| HMI
    Controller -->|CAN| Client
    Reader["RFID reader"] -->|CAN| HMI
    Reader -->|CAN| Client
```

Only the HMI sends commands to the charge controller. ocpp_client reads the CAN bus and asks the HMI to start or stop.

## Getting started

### Requirements

- Linux with a SocketCAN interface named `can0`
- Qt 5 with Qt Quick Controls 2, Serial Bus, SQL (SQLite), SVG and Virtual Keyboard. CI builds with the Qt 5 packages of
  Ubuntu 24.04. Qt 6 is not supported.
- A C++11 compiler and `make`

On Ubuntu 24.04:

```bash
sudo apt update
sudo apt install g++ make qtbase5-dev qtdeclarative5-dev libqt5serialbus5-dev libqt5serialbus5-plugins \
  libqt5sql5-sqlite libqt5svg5 libqt5virtualkeyboard5-dev qtvirtualkeyboard-plugin qml-module-qtqml \
  qml-module-qtquick2 qml-module-qtquick-window2 qml-module-qtquick-controls2 qml-module-qtquick-layouts \
  qml-module-qtquick-virtualkeyboard qml-module-qt-labs-folderlistmodel
```

### Build

```bash
git clone https://github.com/fevz10/wallboxHMI.git
cd wallboxHMI
mkdir build && cd build
qmake ..
make
```

To build for the display, see [On the display](#on-the-display).

### Run

1. Create `/root/config.json` as described under [Configuration](#configuration).
2. Bring up `can0` with the bit rate of your charge controller.
3. Start the HMI from the build directory as a user that can access `/root`, `can0` and the buzzer on `/dev/ttyS1`:

```bash
./wallboxHMI
```

`sudo make install` copies the program to `/opt/wallboxHMI/bin`.

## Configuration

The HMI and ocpp_client share `/root/config.json`. This example has the keys the HMI uses. ocpp_client needs
[some more](https://github.com/fevz10/ocpp_client#configuration).

```json
{
    "OCPP_Server_Host": "ocpp.example.com",
    "OCPP_Server_Port": 8010,
    "OCPP_Server_Path": "/ocpp/",
    "CP_ID": "CP001",
    "CP_QRtext": "https://example.com/CP001",
    "AdminPassword": "<4 digits>",
    "AutoCharge": false,
    "Use_Card_Id": false,
    "Language": "tr",
    "Theme": "dark",
    "Animations": true
}
```

| Key | Admin panel | Meaning |
| --- | :---------: | ------- |
| `OCPP_Server_Host` | ✓ | Host name of the OCPP server |
| `OCPP_Server_Port` | ✓ | Port of the OCPP server |
| `OCPP_Server_Path` | ✓ | Path up to the charge point id |
| `CP_ID` | ✓ | Charge point id |
| `CP_QRtext` | ✓ | Content of the QR code |
| `AdminPassword` | | Password of the admin panel: 1 to 4 digits, in quotes. Without it, the panel cannot be opened |
| `AutoCharge` | | `true` starts charging without a card as soon as the cable is plugged in |
| `Language` | ✓ | Language of the screen after the start and between two drivers: `tr` (default), `en`, `de` or `ru` |
| `Theme` | ✓ | `dark` (default) or `light` |
| `Animations` | ✓ | `true` (default). `false` for a display that is too slow for them |
| `Use_Card_Id` | | `true` lets ocpp_client decide about cards. While it is not running, the local list is used |

> [!IMPORTANT]
> `/root/config.json` contains the admin password as plain text, so let only root read it. Never commit the
> configuration of a real station.

### Admin panel

Tap the logo at the top of the home screen at least four times within a second, then enter the password. ocpp_client
reads its configuration only at the start, so restart it after changing the server settings.

The panel has five pages: information about the station and its network, the OCPP server, RFID cards, the display
(default language, theme, animations) and about.

RFID cards are stored in `/root/rfid_database.db`.

## On the display

The display is an Allwinner T113 (32-bit ARM) with Buildroot and Qt 5.12.5. It has no GPU: Qt draws into the frame
buffer with the `linuxfb` platform.

### Build

Use the SDK of the display. Its setup script must be sourced, not executed, so that the compiler is in the `PATH`:

```bash
source <sdk>/env-setup.sh
mkdir build-dwin && cd build-dwin
qmake ../wallboxHMI.pro CONFIG+=release
make -j"$(nproc)"
arm-linux-gnueabi-strip wallboxHMI
```

`file wallboxHMI` must say `ELF 32-bit LSB executable, ARM`. Images, fonts and texts are inside the program, so this
one file is all the display needs.

### Install

The SSH server of the display has no SFTP, so `scp` needs its old protocol (`-O`):

```bash
scp -O wallboxHMI <user>@<display>:/root/wallboxHMI
```

On the display, Qt needs these variables before the program starts (the start script of the display is the place
for them):

```sh
export LD_LIBRARY_PATH=/usr/local/Qt_5.12.5/lib:$LD_LIBRARY_PATH
export QT_PLUGIN_PATH=/usr/local/Qt_5.12.5/plugins
export QT_QPA_FONTDIR=/usr/local/Qt_5.12.5/fonts
export QT_QPA_PLATFORM_PLUGIN_PATH=$QT_PLUGIN_PATH/platforms
export QT_QPA_PLATFORM="linuxfb:fb=/dev/fb0:size=800x480:mmsize=108x65"
export QML2_IMPORT_PATH=/usr/local/Qt_5.12.5/qml
export QT_QPA_GENERIC_PLUGINS=tslib
/root/wallboxHMI &
```

Qt's SVG plugin (`plugins/imageformats/libqsvg.so`) must be on the display: the icons and the drawings of the scene
are SVG.

### Try a session without a charge controller

With `can0` in loopback mode the display receives what it sends itself, so `cansend` can play the charge
controller. Stop the HMI, then:

```sh
ip link set can0 down
ip link set can0 type can bitrate 250000 loopback on
ip link set can0 up
```

Start the HMI again and send, each in a loop of 100 ms:

| Step | Frames |
| ---- | ------ |
| Cable plugged in | `cansend can0 600#0000001000000000` |
| Charging at 64 %, 400 V and 100 A | `cansend can0 600#0E00001800000000`<br/>`cansend can0 601#A00FF82A00000000`<br/>`cansend can0 602#56040000DA2F0000`<br/>`cansend can0 15110007#0000400000000000` |
| Charging has ended | `cansend can0 600#0500001000000000` |
| Cable removed | `cansend can0 600#0000000800000000` |

For example:

```sh
while true; do cansend can0 600#0000001000000000; sleep 0.1; done
```

Turn the loopback off again (or restart the display) before the charge controller is connected.

## Interfaces

### Charge controller (CAN)

The HMI sends one message on `can0` every 100 ms. Its only byte is the current command:

| ID | Byte 0 | Meaning |
| -- | :----: | ------- |
| `0x400` | `0` | No session |
| | `1` | Start. Stays until the session ends |
| | `2` | Stop. Stays until the cable is removed |

It receives these messages. Values of several bytes are little-endian:

| ID | Bytes | Content |
| -- | ----- | ------- |
| `0x001` | 0–4 | Id of the RFID card. All zero: no card |
| `0x600` | 0 | Charge state. `14`: charging |
| | 3, bits 3–5 | Plug state. `2` or `3`: cable connected |
| `0x601` | 0–1 | Voltage in 0.1 V |
| | 2–3 | Current in 0.1 A with an offset of −1000 A |
| `0x602` | 0–3 | Elapsed time in seconds |
| | 4–7 | Delivered energy in Wh |
| `0x15110007` (29-bit) | 2 | State of charge in % |

### ocpp_client

| File | Direction | Content |
| ---- | --------- | ------- |
| `/tmp/myfifo` | ocpp_client → HMI | `RemoteStart`, `RemoteStop` or `CardRefused`. The HMI creates the FIFO |
| `/tmp/ocpp_status` | ocpp_client → HMI | Status of the connector and of the connection, for example `Reserved Online`. Ignored when older than 10 seconds |

> [!NOTE]
> Update wallboxHMI and ocpp_client together. An older version of one may not understand the other.

## Testing

The tests run the real screens with Qt's virtual CAN bus and play the charge controller, the card reader and
ocpp_client. They need no hardware:

```bash
mkdir build-test && cd build-test
qmake ../tests/tests.pro
make
./test_hmi
```

Without a display, set `QT_QPA_PLATFORM=offscreen`. GitHub Actions builds the project and runs the tests on every pull
request and every push to `main`.

The tests do not replace a trial on the real station. Check start, stop and unplugging with your charge controller
before you put it into operation.

## Project structure

| Path | Content |
| ---- | ------- |
| `main.cpp`, `main.qml` | Entry point, main window, theme and texts |
| `wallboxcharger.cpp`, `wallboxcharger.h` | Backend: CAN, ocpp_client, configuration, RFID list and buzzer |
| `HomePage.qml`, `PlugConnect.qml` | Screens before a session |
| `ChargeStartProcess.qml`, `ChargePreparing.qml` | Authorization and start |
| `Charging.qml`, `HomePageCharging.qml` | Running session |
| `ChargeStopProcess.qml`, `PlugDisconnect.qml` | Stop, summary and unplugging |
| `Admin*.qml` | Admin panel |
| `ChargeScene.qml`, `Artwork.js` | The animated scene and its drawings |
| `AppScreen.qml`, `StatusBar.qml`, `Steps.qml` | Frame of every screen, status bar and step indicator |
| `AppButton.qml`, `AppText.qml`, `Metric.qml`, ... | Shared components |
| `Translations.js` | Texts in all languages |
| `Icons.js` | Icons |
| `src/` | Logo and fonts |
| `tests/` | Tests |

### Add a language

Add the language to `languages` in `Translations.js` and give every text its translation. A text without one is
shown in English, and the test `changesLanguage` fails until all texts have all languages.

## Contributing

Bug reports and suggestions are welcome as [issues](https://github.com/fevz10/wallboxHMI/issues). For a pull request,
please keep the tests green and add one for new behaviour.

## Third-party software

- [Qt](https://www.qt.io/)
- [qrcode-svg](https://github.com/papnkukn/qrcode-svg) (MIT), included as `qrcode.min.js`
- [Lucide](https://lucide.dev/) icons (ISC), included in `Icons.js`
- [Ubuntu font](https://design.ubuntu.com/font) (Ubuntu Font Licence 1.0), see `src/Ubuntu-LICENCE.txt`

## License

wallboxHMI is licensed under the [GNU General Public License v3.0](LICENSE). The third-party software above keeps its
own licenses.
