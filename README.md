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
| `CAN_Start_Frame`, `CAN_Stop_Frame` | CAN messages that make the charge controller start and stop |

The CAN messages are written like for `cansend`: `<id>#<data>`, with 3 hexadecimal digits for an 11-bit id and 8 for a
29-bit id. Take them from the documentation of the charge controller. **Without them the HMI cannot start or stop the
charging**, it only shows the state of the controller. A command is repeated every second, at most 10 times, until the
charge state changes.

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
