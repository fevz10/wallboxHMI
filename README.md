<div align="center">

<img src="src/fd_logo.png" alt="Logo" width="64" />

# wallboxHMI

**Touchscreen interface for EV charging stations, built with Qt 5 and QML**

[![Build](https://github.com/fevz10/wallboxHMI/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/fevz10/wallboxHMI/actions/workflows/build.yml)
![Qt 5](https://img.shields.io/badge/Qt-5-41CD52?logo=qt&logoColor=white)
![C++11](https://img.shields.io/badge/C%2B%2B-11-00599C?logo=cplusplus&logoColor=white)
![Platform: Linux](https://img.shields.io/badge/platform-Linux-lightgrey)

[Features](#features) · [Getting started](#getting-started) · [Configuration](#configuration) · [Interfaces](#interfaces) · [Testing](#testing)

</div>

wallboxHMI is the driver-facing screen of an EV charging station. It guides the driver through a charging session,
shows live charging data and sends the start and stop commands to the charge controller over CAN. It runs on the
800 × 480 DWIN **DMT80480T050_36WTC** Linux display.

Together with [ocpp_client](https://github.com/fevz10/ocpp_client), the station can also be managed by an
OCPP 1.6J server. Without it, the HMI works on its own with a local list of RFID cards.

| Home | Start of a session |
| :--: | :----------------: |
| ![Home screen asking the driver to plug in the cable](docs/images/home.png) | ![Screen with a QR code and the request to scan a card](docs/images/start.png) |
| **Charging** | **Admin panel** |
| ![Live state of charge, voltage, current, energy, time and power](docs/images/charging.png) | ![Admin panel with the OCPP server settings](docs/images/settings.png) |

## Features

- **Guided charging session:** plug in, authorize, charge, stop and unplug, each with its own screen.
- **Live data:** state of charge, voltage, current, power, energy and elapsed time.
- **Several ways to start:** RFID card, remote start from the OCPP server (for example after scanning the QR code),
  or automatically when the cable is plugged in.
- **Local RFID list:** cards are added and removed in the admin panel and stored in SQLite.
- **Admin panel:** network information, OCPP server settings, QR code text and RFID cards.
- **Station status:** shows when the OCPP server has reserved the station or taken it out of service.
- **Turkish and English:** the driver can switch the language on the screen. Some labels exist in one language only.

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
- Qt 5 with Qt Quick Controls 2, Serial Bus, SQL (SQLite) and Virtual Keyboard. CI builds with the Qt 5 packages of
  Ubuntu 24.04. Qt 6 is not supported.
- A C++11 compiler and `make`

On Ubuntu 24.04:

```bash
sudo apt update
sudo apt install g++ make qtbase5-dev qtdeclarative5-dev libqt5serialbus5-dev libqt5serialbus5-plugins \
  libqt5sql5-sqlite libqt5virtualkeyboard5-dev qtvirtualkeyboard-plugin qml-module-qtqml \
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

To build for the display, use the `qmake` of its cross-compilation toolchain.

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
    "Use_Card_Id": false
}
```

| Key | Admin panel | Meaning |
| --- | :---------: | ------- |
| `OCPP_Server_Host` | ✓ | Host name of the OCPP server |
| `OCPP_Server_Port` | ✓ | Port of the OCPP server |
| `OCPP_Server_Path` | ✓ | Path up to the charge point id |
| `CP_ID` | ✓ | Charge point id |
| `CP_QRtext` | ✓ | Content of the QR code |
| `AdminPassword` | | Password of the admin panel, up to 4 digits |
| `AutoCharge` | | `true` starts charging without a card as soon as the cable is plugged in |
| `Use_Card_Id` | | `true` lets ocpp_client decide about cards. While it is not running, the local list is used |

> [!IMPORTANT]
> Always set `AdminPassword`. Without it, the admin panel opens with an empty password. The HMI also writes the
> password to its debug output, so protect the logs. Never commit the configuration of a real station.

### Admin panel

Tap the logo at the top of the home screen at least four times within a second, then enter the password. ocpp_client
reads its configuration only at the start, so restart it after changing the server settings.

RFID cards are stored in `/root/rfid_database.db`.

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
| `main.cpp`, `main.qml` | Entry point and main window |
| `wallboxcharger.cpp`, `wallboxcharger.h` | Backend: CAN, ocpp_client, configuration, RFID list and buzzer |
| `HomePage.qml`, `PlugConnect.qml` | Screens before a session |
| `ChargeStartProcess.qml`, `ChargePreparing.qml` | Authorization and start |
| `Charging.qml`, `HomePageCharging.qml` | Running session |
| `ChargeStopProcess.qml`, `PlugDisconnect.qml` | Stop and unplugging |
| `Admin*.qml` | Admin panel |
| `src/` | Images and font |
| `tests/` | Tests |

## Contributing

Bug reports and suggestions are welcome as [issues](https://github.com/fevz10/wallboxHMI/issues). For a pull request,
please keep the tests green and add one for new behaviour.

## Third-party software

- [Qt](https://www.qt.io/)
- [qrcode-svg](https://github.com/papnkukn/qrcode-svg) (MIT), included as `qrcode.min.js`
