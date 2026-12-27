<img src="docu/Temp2IoT_Icon_Black.svg" alt="Temp2IoT wiring" width="80" height="80" />

# Temp2IoT
Very basic IoT thermometer with REST API and Web-UI. Implemented according to the "KISS" approach - **K**eep **I**t **S**imple and **S**tupid

## Features
* Temperature measurement at one or two measuring points using DS18B20 sensors
* Shows the measured values on integrated web UI
* REST API for integration with master systems (e.g. ioBroker)
* Configuration also via a web UI
* Recovers automatically from lost WiFi connections (since v2.3.07-b)


## Hardware

### BOM

| Description          | Qty.   | Price     | ASIN (partner-link from amazon.de)    |
|----------------------|--------|----------:|---------------------------------------|
| WeMos D1 mini        | 1      | EUR 6,49  | [B01N9RXGHY](https://amzn.to/3clRAiP) |
| DS18B20 waterproof   | 1 or 2 | EUR 3,50  | [B01MZG48OE](https://amzn.to/2NQUkvc) |
| Resistor 2K2 (0,6 W) | 1      | EUR 0,99  | [B007R3QXUE](https://amzn.to/3ja1jww) |
|----------------------|--------|-----------|---------------------------------------|
| Total                |        | EUR 10,98 |                                       |

*quoted prices from 2022/09/08*

Also a USB-micro cable and a USB power supply is required

### Wiring

![Temp2IoT wiring](hardware/temp2iot_wiring_2.png)

### Power Supply
:warning: Caution Danger to life :warning:

If the thermometer is used to measure water temperatures, it is essential to use an appropriately classified power supply unit. It is important that the power supply is designed as a safety transformer.

A simple USB power supply that meets these requirements can be found here:
* [5V USB-Netzteil mit Sicherheitstransformator | 07-314.0](https://shop.stegertrafo.de/5v-usb-netzteil-mit-sicherheitstransformator-07-314-0.html)

<img src="docu/Sitrenn.svg" alt="Temp2IoT wiring" width="180" height="210" />
Symbol of a short-circuit proof, closed safety transformer 

### Photos

![Temp2IoT minimal build up](hardware/hardware_raw.jpg)
Minimal build up with SMD resistor on the back and only one connected DS18B20. 

## Setup

You can flash one of the pre-compiled binaries or compile [Temp2IoT.ino](src/Temp2IoT/Temp2IoT.ino) yourself with the Arduino IDE.

### Pre-compiled binaries

| Board                                | Binary                                                                                                                     | Sensor pin (D3) |
|:-------------------------------------|:---------------------------------------------------------------------------------------------------------------------------|:----------------|
| WeMos D1 mini and compatible boards  | [Temp2IoT.ino.d1_mini.bin](https://github.com/ChrisF1976/Temp2IoT/raw/master/src/Temp2IoT/Temp2IoT.ino.d1_mini.bin)        | GPIO0           |
| WeMos D1 R1 (Arduino Uno form factor)| [Temp2IoT.ino.d1.bin](https://github.com/ChrisF1976/Temp2IoT/raw/master/src/Temp2IoT/Temp2IoT.ino.d1.bin)                  | GPIO5           |

Both binaries are version 2.3.07-b and require 4 MB flash. The D1 mini binary was tested on an AZDelivery D1 mini (ESP8266-12F), the D1 R1 binary has not been tested on hardware yet.

### NodeMCU PyFlasher (macOS, Windows)

* [marcelstoer/nodemcu-pyflasher](https://github.com/marcelstoer/nodemcu-pyflasher)

1. Select the serial port, on macOS an entry with `usbserial` or `wchusbserial`
2. Select the binary for your board
3. Baud rate `115200`, flash mode `DIO`
4. Erase flash: `yes` for a new installation. This deletes the WiFi credentials and all settings. Select `no` to keep them.
5. Press *Flash NodeMCU*
6. **Unplug the board and plug it in again.** It stays in the bootloader after flashing.

### esptool (macOS, Linux, Windows)

```bash
python -m esptool --chip esp8266 --port <PORT> --baud 115200 write_flash --flash_mode dio 0x0 Temp2IoT.ino.d1_mini.bin
```

Unplug the board and plug it in again afterwards.

### ESP8266 Flasher (Windows)

* [nodemcu/nodemcu-flasher](https://github.com/nodemcu/nodemcu-flasher)

1. Clone or download the repository
2. Start the ESP8266Flasher.exe
3. Select the binary for your board on the config-tab
4. Switch back to the operation-tab and select the right COM-port
5. Press the Flash-Button
6. Unplug the board and plug it in again

### Firmware update via web UI

:warning: The *Update* button on the setup page downloads the firmware of the [original project](https://github.com/100prznt/Temp2IoT). This replaces the version of this repository, including the WiFi recovery.

## WiFi

### First setup

1. Wait up to 3 minutes after the first start and connect to the open WiFi `Temp2IoT`
2. If the setup page does not open automatically, go to `http://192.168.4.1`
3. Select your WiFi and enter the password. Only 2.4 GHz networks are supported.

It is recommended to assign a fixed IP address to the device in your router.

### Behavior on connection problems

* **No WiFi at startup:** The `Temp2IoT` setup WiFi is opened. After 3 minutes without access the device restarts and tries to connect again.
* **WiFi lost during operation:** The device tries to reconnect every minute and restarts after 10 minutes without success.
* **Scheduled restart:** The device restarts every 7 days.

Every restart clears the stored values, so `mean-1` and `mean-24` are `NaN` until 1 or 24 hours of measured values are available again.

The times are defined at the top of [Temp2IoT.ino](src/Temp2IoT/Temp2IoT.ino):

| Define                       | Default    | Description                                             |
|:-----------------------------|:-----------|:--------------------------------------------------------|
| `PORTAL_TIMEOUT_S`           | 180 s      | Close the setup WiFi after this time without access     |
| `WIFI_RECONNECT_INTERVAL_MS` | 60 s       | Interval between two reconnection attempts              |
| `WIFI_RESTART_TIMEOUT_MS`    | 10 minutes | Restart after this time without WiFi                    |
| `SCHEDULED_RESTART_DAYS`     | 7 days     | Regular restart (max. 49), `0` disables it              |

### Status LED

| LED                                | Meaning                                            |
|:-----------------------------------|:---------------------------------------------------|
| On permanently                     | Starting, connecting or setup WiFi is open         |
| Lights up briefly every 5 seconds  | Normal operation, temperature is being measured    |

## REST API
* URL: `http://<Temp2IoT IP>/api`
* Method: `GET`

```
{
  "systemname": "My Temp2IoT instance",
  "secure_counter": 50,
  "firmware": "2.3.07-b",
  "sensors": [
    {
      "name": "water",
      "value": 23.625,
      "mean-1": {
        "count": 5,
        "value": 23.6,
        "period": 3600
      },
      "mean-24": {
        "count": 5,
        "value": 23.6,
        "period": 86400
      },
      "unit": "Celsius",
      "time": "Fri Jul  9 13:12:36 2021"
    },
    {
      "name": "ambient",
      "value": 23.9375,
      "unit": "Celsius",
      "time": "Fri Jul  9 13:12:37 2021"
    }
  ]
}
```

## Web UI
* URL: `http://<Temp2IoT IP>/`
  <br>
  <br>
  <br>
![Web UI on a desktop browser](docu/webui_desktop.png)
Web UI on a desktop browser
  <br>
  <br>
  <br>
![Web UI on a smartphone browser](docu/webui_smartphone.png)
Web UI on a smartphone browser

## System Setup
* URL: `http://<Temp2IoT IP>/setup/`
  <br>
  <br>
  <br>
![Web setup page on a smartphone browser](docu/setup_smartphone.png)
Setup page on a smartphone browser

## Color Scheme
<img src="docu/Scheme_100prznt.png" alt="Temp2IoT Color Scheme 100prznt" width="260" height="332" />  <img src="docu/Scheme_Classic.png" alt="Temp2IoT Color Scheme CLASSIC" width="260" height="332" />  <img src="docu/Scheme_Total.png" alt="Temp2IoT Color Scheme TOTAL" width="260" height="332" />  <img src="docu/Scheme_Power.png" alt="Temp2IoT Color Scheme POWER" width="260" height="332" />  <img src="docu/Scheme_Sun.png" alt="Temp2IoT Color Scheme SUN" width="260" height="332" />  <img src="docu/Scheme_100przntDark.png" alt="Temp2IoT Color Scheme DARK" width="260" height="332" />

### Colors

| # | scheme   | primary color | badge                                                   |
|:--|:---------|:--------------|---------------------------------------------------------|
| 1 | 100prznt | `#ff2e64`     | ![#ff2e64](https://img.shields.io/badge/-ff2e64-ff2e64) |
| 2 | Classic  | `#1e87f0`     | ![#1e87f0](https://img.shields.io/badge/-1e87f0-1e87f0) |
| 3 | Total    | `#30a4a1`     | ![#30a4a1](https://img.shields.io/badge/-30a4a1-30a4a1) |
| 4 | Power    | `#325c84`     | ![#325c84](https://img.shields.io/badge/-325c84-325c84) |
| 5 | Sun      | `#f08a00`     | ![#f08a00](https://img.shields.io/badge/-f08a00-f08a00) |
| 6 | Dark     | `#060d2a`     | ![#060d2a](https://img.shields.io/badge/-060d2a-060d2a) |



## Debug Output

Feel free to take a look at the serial monitor (115200 baud). A few unreadable characters directly after a reset are normal, because the ESP8266 boot loader uses 74880 baud.

```
21:54:57.656 ->
21:54:57.656 ->        _____               ___ ___    _____       
21:54:57.656 ->       |_   _|__ _ __  _ __|_  )_ _|__|_   _|      
21:54:57.702 ->         | |/ -_) '  \| '_ \/ / | |/ _ \| |        
21:54:57.702 ->         |_|\___|_|_|_| .__/___|___\___/|_|        
21:54:57.702 ->                      |_|                          
21:54:57.702 -> 
21:54:57.702 -> **************************************************
21:54:57.702 ->        a 100prznt.de project by E. Ruemmler       
21:54:57.702 ->                       v2.3.07-b
21:54:57.702 -> 
```

## Enclosure
In the folder [hardware/enclosure](hardware/enclosure) you will find 2 STL files of a suitable enclosure. If the cover is printed upside-down, you can print the first two layers in a different color to make the Temp2IoT icon stand out better.

### Photos

![3d-printed enclousure with Temp2IoT icon](hardware/temp2iot_logo_case.jpg)
3d-printed enclousure with Temp2IoT icon
  <br>
  <br>
![3d-printed enclousure open](hardware/temp2iot_logo_case_open.jpg)
Blackened inside so that the LED produces a focused light spot

## Community
Found this project on the german [Poolpowershop-Forum](https://www.poolpowershop-forum.de/).
* [WiFi Thermometer für 10 Euro selbst gebaut (Web UI, REST API)](https://www.poolpowershop-forum.de/forum/thread/1103493-wifi-thermometer-f%C3%BCr-10-euro-selbst-gebaut-web-ui-rest-api/)

## Credits
This app is made possible by contributions from:
* [Elias Rümmler](http://www.100prznt.de) ([@rmmlr](https://github.com/rmmlr)) - core contributor

### Open Source Project Credits

* [Follower Counter](https://github.com/jegade/followercounter) - The architeture of Temp2IoT based on a awesome code from [@jegade](https://github.com/jegade) used for his followercounter project.
* Used Arduino libraries are described in the code.

## License
The Temp2IoT project is licensed under [MIT](http://www.opensource.org/licenses/mit-license.php "Read more about the MIT license form"). Refer to [LICENSE.txt](https://github.com/100prznt/Temp2IoT/blob/master/LICENSE.txt) for more information.

## Contributions
Contributions are welcome. Fork this repository and send a pull request if you have something useful to add.
