<table style="margin: 0px auto;border: 0;">
  <tr>
    <td><h1>Wallbox Charging Station HMI SW</h1></td>
    <td><img src="https://fevzidereli.com/fd_logo.png" width="50" height="50" /></td>
  </tr>
</table>


**In this repo, the user interface software of a wallbox charging station was developed using the DMT80480T050_36WTC Linux LCD module by DWIN company.**

## Compile & Run

Clone the project

```bash
  git clone https://github.com/fevz10/wallboxHMI.git
```

Go to the project directory

```bash
  cd wallboxHMI
```

Compile the project with qmake & make

```bash
  mkdir build && cd build
  qmake -r ..
  make
```

Run the GUI

```bash
  ./wallboxHMI
```

## Configuration

The HMI and [ocpp_client](https://github.com/fevz10/ocpp_client) share `/root/config.json`. The HMI uses these keys:

| Key | Meaning |
| --- | ------- |
| `OCPP_Server_Host`, `OCPP_Server_Port`, `OCPP_Server_Path`, `CP_ID`, `CP_QRtext` | Can be changed in the admin panel |
| `AdminPassword` | Password of the admin panel |
| `AutoCharge` | `true` starts the charging without a card |
| `Use_Card_Id` | `true`: the OCPP server decides about cards. Without a running ocpp_client the local list is used |

## Connection with the charge controller

The HMI sends the CAN message `0x400` (11-bit id, one byte) on `can0` every 100 ms:

| Byte | Meaning |
| ---- | ------- |
| `0` | No session |
| `1` | Start. Stays until the session ends |
| `2` | Stop. Stays until the cable is removed |

## Connection with ocpp_client

* `/tmp/myfifo`: the client sends `RemoteStart`, `RemoteStop` and `CardRefused`. The HMI creates the FIFO.
* `/tmp/ocpp_status`: the client writes the status of the connector and of the connection, for example
  `Reserved Online`. The HMI ignores the file when it is older than 10 seconds.

Update both programs together.

## Tests

The tests run the real screens with a virtual CAN bus:

```bash
mkdir build-test && cd build-test
qmake ../tests/tests.pro && make && ./test_hmi
```
