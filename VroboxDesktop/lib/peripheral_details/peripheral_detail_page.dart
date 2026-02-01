// ignore_for_file: avoid_print, depend_on_referenced_packages

import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'package:convert/convert.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:universal_ble/universal_ble.dart';
import 'package:vrobox/constant/constant.dart';
import 'package:vrobox/peripheral_details/HexColor.dart';
import 'package:vrobox/widgets/platform_button.dart';
import 'package:vrobox/widgets/responsive_view.dart';
import 'package:webview_cef/webview_cef.dart';

class PeripheralDetailPage extends StatefulWidget {
  final String deviceId;
  final String nameData;
  const PeripheralDetailPage(this.deviceId, this.nameData, {Key? key})
      : super(key: key);

  @override
  State<PeripheralDetailPage> createState() {
    return _PeripheralDetailPageState();
  }
}

class _PeripheralDetailPageState extends State<PeripheralDetailPage> {
  bool isConnected = false;
  GlobalKey<FormState> valueFormKey = GlobalKey<FormState>();
  List<BleService> discoveredServices = [];
  ExpandableController expandableController = ExpandableController();
  final List<String> _logs = [];
  final binaryCode = TextEditingController();
  ({
    BleService service,
    BleCharacteristic characteristic
  })? selectedCharacteristic;

  final _controller = WebViewController();
  Timer? timer;
  bool _isScanning = true;
  @override
  void initState() {
    super.initState();
    initPlatformState();
    UniversalBle.onConnectionChanged = _handleConnectionChange;
    UniversalBle.onValueChanged = _handleValueChange;
    UniversalBle.onPairingStateChange = _handlePairingStateChange;
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    String urlData = "https://anhphuong1415.github.io/Blockly/";
    await _controller.initialize();
    await _controller.loadUrl(urlData);
    _controller.setWebviewListener(WebviewEventsListener(
      onUrlChanged: (url) {
        setState(() {
          _isScanning = false;
        });
        String result = url.replaceAll('%22', '"');
        String data = result.substring(result.indexOf('#') + 1, result.length);
        if (data.isNotEmpty) {
          // final body = json.decode(data);
          // var encodedString = jsonEncode(data);
          Map<String, dynamic> valueMap = json.decode(data);
          print(valueMap);
          sendMessage(valueMap);
        }
      },
    ));

    await _controller.executeJavaScript("window.currentValue = 123445");

    if (!mounted) return;
    setState(() {});
  }

  void sendMessage(Map<String, dynamic> message) async {
    String type = message['type'];
    
    List<int> data = [];
    switch (type) {
      case RobotMessageType.START:
        {
          data = [
            0xff,
            0x55,
            MessageLength.Length9,
            RobotMessageType.default_Module,
            ActionID.START
          ];
          sendDataToRobot(data);
          break;
        }

      case RobotMessageType.STOP: {
        data = [
            0xff,
            0x55,
            MessageLength.Length9,
            RobotMessageType.default_Module,
            ActionID.STOP
          ];
          sendDataToRobot(data);
        break;
      }

      case RobotMessageType.LED_ONLY:
        {
          print(type);
          print(RobotMessageType.LED_ONLY == type);
          print(message['message']['state']);
          String isOn = message['message']['state'];
          data = [
            0xff,
            0x55,
            MessageLength.Length6,
            RobotMessageType.default_Module,
            ActionID.RUN,
            DeviceID.LED_ONLY,
            PortID.Port1,
            PortID.default_Port,
            isOn == 'true' ? 1 : 0
          ];
          sendDataToRobot(data);
          break;
        }
      case RobotMessageType.LED_RGB:
        {
          print(type); 
          print(message['message']['state']);
          String isOn = message['message']['state'];
          data = [
            0xff,
            0x55,
            MessageLength.Length6,
            RobotMessageType.default_Module,
            ActionID.RUN,
            DeviceID.LED_ONLY,
            PortID.Port1,
            PortID.default_Port,
            isOn == 'true' ? 1 : 0
          ];
          break;
        }
      case RobotMessageType.STOP:
        {
          print(type); 
          print(message['message']['state']);
          String isOn = message['message']['state'];
          data = [
            0xff,
            0x55,
            MessageLength.Length6,
            RobotMessageType.default_Module,
            ActionID.RUN,
            DeviceID.LED_ONLY,
            PortID.Port1,
            PortID.default_Port,
            isOn == 'true' ? 1 : 0
          ];
          break;
        }
      case 'SET_LED_RGB': {
          print('SET_LED_RGB');
          Color color1 = HexColor(message['message']['bulb1']);
          Color color2 = HexColor(message['message']['bulb2']);
          data = [
            0xff,
            0x55,
            MessageLength.Length9,
            RobotMessageType.default_Module,
            ActionID.RUN,
            DeviceID.RGBLED,
            PortID.Port1,
            PortID.default_Port,
            0x01,
            color1.red,
            color1.green,
            color1.blue
          ];
          sendDataToRobot(data);

          data = [
            0xff,
            0x55,
            MessageLength.Length9,
            RobotMessageType.default_Module,
            ActionID.RUN,
            DeviceID.RGBLED,
            PortID.Port1,
            PortID.default_Port,
            0x02,
            color2.red,
            color2.green,
            color2.blue
          ];
          sendDataToRobot(data);
          int duration = int.parse(message['message']['duration']);
          print(duration);
          Future.delayed(Duration(seconds: duration), () {
            color1 = HexColor('#000000');
            color2 = HexColor('#000000');
            data = [
              0xff,
              0x55,
              MessageLength.Length9,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.RGBLED,
              PortID.Port1,
              PortID.default_Port,
              0x01,
              color1.red,
              color1.green,
              color1.blue
            ];
            sendDataToRobot(data);

            data = [
              0xff,
              0x55,
              MessageLength.Length9,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.RGBLED,
              PortID.Port1,
              PortID.default_Port,
              0x02,
              color2.red,
              color2.green,
              color2.blue
            ];
            sendDataToRobot(data);
          });
                  


          break;
      }

      case 'PLAY_MUSIC_NOTE': {
        int tone = mapTone[message['message']['note']]!;
        int duration = int.parse(message['message']['duration']);
        duration = (duration*1000/250).round();
        data = [
              0xff,
              0x55,
              MessageLength.Length9,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.TONE,
              PortID.Port1,
              PortID.default_Port,
              tone & 0xff,
              (tone >> 8) & 0xff,
              duration & 0xff,
              (duration >> 8) & 0xff
            ];
            sendDataToRobot(data);
        break;
      }

      case 'SERVO': {
        int angleAngle = int.parse(message['message']['angle_angle']);
        data = [
              0xff,
              0x55,
              MessageLength.Length9,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.SERVO,
              PortID.Port1,
              PortID.default_Port,
              (angleAngle >> 8) & 0xff,
              angleAngle & 0xff,
            ];
            sendDataToRobot(data);
        break;
      }

      case 'MOVE': {
            //   const {dir, number_velocity, number_duration } = data.message;
        String dir = message['message']['dir'];
        print(message['message']['number_velocity']);
        int numberVelocity = message['message']['number_velocity'];
        int numberDuration = int.parse(message['message']['number_duration']);

        int numVel1 = 0;
        int numVel2 = 0;
        if(dir == 'BACKWARD')
        {
          numVel1 -= (numberVelocity * 255 / 100).round();
          numVel2 = (numberVelocity * 255 / 100).round();
        }
        else if(dir == 'FORWARD')
        {
          numVel1 = (numberVelocity * 255 / 100).round();
          numVel2 -= (numberVelocity * 255 / 100).round();
        }
        else if(dir == 'TURNLEFT')
        {
          numVel1 -= (numberVelocity * 255 / 100).round();
          numVel2 -= (numberVelocity * 255 / 100).round();
        }
        else if(dir == 'TURNRIGHT')
        {
          numVel1 = (numberVelocity * 255 / 100).round();
          numVel2 = (numberVelocity * 255 / 100).round();
        }


        data = [
              0xff,
              0x55,
              MessageLength.Length9,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.JOYSTICK,
              PortID.Port1,
              PortID.default_Port,
              numVel1 & 0xff,
              (numVel1 >> 8) & 0xff,
              numVel2 & 0xff,
              (numVel2 >> 8) & 0xff,
            ];
        
        timer = Timer.periodic(const Duration(milliseconds: 100), (Timer t) => sendDataToRobot(data));
        Future.delayed(Duration(seconds: numberDuration), () {
          timer?.cancel();
        });
        break;
      
      }

      case 'MATRIX_LED': {
        int port = message['message']['port'];
        int numberDuration = int.parse(message['message']['number_duration']);
        Map<String, dynamic> map = message['message']['map'];
        List<int> dataMatrix = [];
        for(String m in map.values) {
          List<String> byte = m.split(',');
          int cout = 7;
          int lineCount = 0;
          for(String value in byte) {
            if (value == 'true') {
              lineCount += pow(2,cout) as int;
            }
            cout --;
          }
          dataMatrix.add(lineCount);
        }
        data = [
              0xff,
              0x55,
              MessageLength.Length14,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.LEDMATRIX,
              0x00,
              0x00
            ];
        data.addAll(dataMatrix);
        data.add(numberDuration);
        sendDataToRobot(data);
        break;
      }

      case 'MOTOR': {
        String motor = message['message']['motor'];
        int numberVelocity = message['message']['number_velocity'];
        int numberDuration = message['message']['number_duration'];
        int numVel1 = 0;
        int numVel2 = 0;
        if(motor == 'Left')
        {
          numVel1 = (numberVelocity * 255 / 100).round();
        }
        else if(motor == 'Right')
        {
          numVel2 = (numberVelocity * 255 / 100).round();
        }
        else if(motor == 'Both')
        {
          numVel1 = (numberVelocity * 255 / 100).round();
          numVel2 = (numberVelocity * 255 / 100).round();
        }
        data = [
              0xff,
              0x55,
              MessageLength.Length9,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.JOYSTICK,
              PortID.Port1,
              PortID.default_Port,
              numVel1 & 0xff,
              (numVel1 >> 8) & 0xff,
              numVel2 & 0xff,
              (numVel2 >> 8) & 0xff,
            ];

        timer = Timer.periodic(const Duration(milliseconds: 100), (Timer t) => sendDataToRobot(data));
        Future.delayed(Duration(seconds: numberDuration), () {
          timer?.cancel();
        });
        break;
      }

      case 'DUAL_MOTOR' : {

        int leftVel = message['message']['leftVel'];
        int rightVel = message['message']['rightVel'];
        int leftDuration = message['message']['leftDuration'];
        int rightDuration = message['message']['rightDuration'];

        int numVel1 = ((leftVel * 255) ~/ 100);
        int numVel2 = ((rightVel * 255) ~/ 100);

        final payload = {
          "type": RobotMessageType.SPEED_CONTROL,
          "message": {"engine1": numVel1, "engine2": numVel2},
        };

        sendMessage(payload);

        int timeout = leftDuration < rightDuration ? leftDuration : rightDuration;
        print("DUAL motor timeout: $timeout");

        Timer(Duration(seconds: timeout), () {
          if (leftDuration > rightDuration) {
            final payload2 = {
              "type": RobotMessageType.SPEED_CONTROL,
              "message": {"engine1": numVel1, "engine2": 0},
            };
            sendMessage(payload2);
          } else if (leftDuration < rightDuration) {
            final payload3 = {
              "type": RobotMessageType.SPEED_CONTROL,
              "message": {"engine1": 0, "engine2": numVel2},
            };
            sendMessage(payload3);
          }
        });

        break;
      }

      case 'TRAFFIC_LIGHT': {
        String greenLight = message['message']['greenLight'];
        String redLight = message['message']['redLight'];
        String yellowLight = message['message']['yellowLight'];
        
        data = [
              0xff,
              0x55,
              MessageLength.Length7,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.TRAFFIC_LIGHT,
              PortID.Port4,
              PortID.default_Port,
              1,
              greenLight == 'true' ? 1 : 0,
            ];
        sendDataToRobot(data);
        data = [
              0xff,
              0x55,
              MessageLength.Length7,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.TRAFFIC_LIGHT,
              PortID.Port4,
              PortID.default_Port,
              2,
              redLight == 'true' ? 1 : 0,
            ];
        sendDataToRobot(data);
        data = [
              0xff,
              0x55,
              MessageLength.Length7,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.TRAFFIC_LIGHT,
              PortID.Port4,
              PortID.default_Port,
              3,
              yellowLight == 'true' ? 1 : 0,
            ];
        sendDataToRobot(data);
        break;
      }
      case 'RELAY': {
        String state = message['message']['state'];
        data = [
              0xff,
              0x55,
              MessageLength.Length6,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.RELAY,
              PortID.Port1,
              PortID.default_Port,
              state == 'true' ? 1 : 0,
            ];
        sendDataToRobot(data);
        
        break;
      }

      case 'LED_7': {
        int time = int.parse(message['message']['time']);
        data = [
              0xff,
              0x55,
              MessageLength.Length7,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.LED_7,
              PortID.Port4,
              PortID.default_Port,
              int.parse(message['message']['outputList']['segment1']),
              int.parse(message['message']['outputList']['segment2']),
              int.parse(message['message']['outputList']['segment3']),
              int.parse(message['message']['outputList']['segment4']),
              time
            ];
        sendDataToRobot(data);
        
        break;
      }

      case 'SET_RING_LED': {
        Color color1 = HexColor(message['message']['bulb1']);
        Color color2 = HexColor(message['message']['bulb2']);
        Color color3 = HexColor(message['message']['bulb3']);
        Color color4 = HexColor(message['message']['bulb4']);
        Color color5 = HexColor(message['message']['bulb5']);
        Color color6 = HexColor(message['message']['bulb6']);
        Color color7 = HexColor(message['message']['bulb7']);
        Color color8 = HexColor(message['message']['bulb8']);
        Color color9 = HexColor(message['message']['bulb9']);
        Color color10 = HexColor(message['message']['bulb10']);
        Color color11 = HexColor(message['message']['bulb11']);
        Color color12 = HexColor(message['message']['bulb12']);
        data = [
              0xff,
              0x55,
              MessageLength.Length45,
              RobotMessageType.default_Module,
              ActionID.RUN,
              DeviceID.RING_LED,
              PortID.mapPort[0],
              PortID.default_Port,
              1,
              color1.red,
              color1.green,
              color1.blue,
              color2.red,
              color2.green,
              color2.blue,
              color3.red,
              color3.green,
              color3.blue,
              color4.red,
              color4.green,
              color4.blue,
              color5.red,
              color5.green,
              color5.blue,
              color6.red,
              color6.green,
              color6.blue,
              color7.red,
              color7.green,
              color7.blue,
              color8.red,
              color8.green,
              color8.blue,
              color9.red,
              color9.green,
              color9.blue,
              color10.red,
              color10.green,
              color10.blue,
              color11.red,
              color11.green,
              color11.blue,
              color12.red,
              color12.green,
              color12.blue,
            ];
        sendDataToRobot(data);
        
        break;
      }
    }
  }

  Map<String, int> mapTone = {
    'C' : 525,
    'C#' : 554,
    'D' : 587,
    'D#' : 622,
    'E' : 659,
    'F' : 698,
    'F#' : 740,
    'G' : 784,
    'G#' : 830,
    'A' : 880,
    'A#' : 932,
    'B' : 987,
  };

  void sendDataToRobot(List<int> data) async {
    Uint8List value;
    try {
      value = Uint8List.fromList(data);
      print('value');
      print(value);
    } catch (e) {
      print('WriteError Error parsing hex $e');
      return;
    }

    try {
      print('widget.deviceId==');
      print(widget.deviceId);
      await UniversalBle.writeValue(
        widget.deviceId,
        RobotMessageType.BLUETOOTH_UUID.toLowerCase(),
        RobotMessageType.BLUETOOTH_CHARACTERISTIC_UUID.toLowerCase(),
        value,
        BleOutputProperty.withResponse,
      );
      _addLog('Write', value);
    } catch (e) {
      print(e);
      _addLog('WriteError', e);
    }
  }

  @override
  void dispose() {
    super.dispose();
    UniversalBle.onConnectionChanged = null;
    UniversalBle.onValueChanged = null;
    timer?.cancel();    
    // Disconnect when leaving the page
    if (isConnected) UniversalBle.disconnect(widget.deviceId);
  }

  void _addLog(String type, dynamic data) {
    setState(() {
      _logs.add('$type : ${data.toString()}');
    });
  }

  void _handleConnectionChange(String deviceId, BleConnectionState state) {
    print('_handleConnectionChange $deviceId, ${state.name}');
    setState(() {
      if (deviceId == widget.deviceId) {
        isConnected = (state == BleConnectionState.connected);
      }
    });
    _addLog('Connection', state.name.toUpperCase());
    // Auto Discover Services
    if (isConnected) {
      _discoverServices();
    }
  }

  void _handleValueChange(
      String deviceId, String characteristicId, Uint8List value) {
    String s = String.fromCharCodes(value);
    String data = '$s\nraw :  ${value.toString()}';
    print('_handleValueChange $deviceId, $characteristicId, $s');
    _addLog("Value", data);
  }

  void _handlePairingStateChange(
      String deviceId, bool isPaired, String? error) {
    print('OnPairStateChange $deviceId, $isPaired');
    if (error != null) {
      _addLog("PairStateChangeError", "(Paired: $isPaired): $error ");
    } else {
      _addLog("PairStateChange", isPaired);
    }
  }

  Future<void> _discoverServices() async {
    var services = await UniversalBle.discoverServices(widget.deviceId);
    print('${services.length} services discovered');
    discoveredServices.clear();
    setState(() {
      discoveredServices = services;
    });
  }

  Future<void> _readValue() async {
    if (selectedCharacteristic == null) return;
    try {
      Uint8List value = await UniversalBle.readValue(
        widget.deviceId,
        selectedCharacteristic!.service.uuid,
        selectedCharacteristic!.characteristic.uuid,
      );
      String s = String.fromCharCodes(value);
      String data = '$s\nraw :  ${value.toString()}';
      _addLog('Read', data);
    } catch (e) {
      _addLog('ReadError', e);
    }
  }

  Future<void> _writeValue() async {
    if (selectedCharacteristic == null ||
        !valueFormKey.currentState!.validate() ||
        binaryCode.text.isEmpty) {
      return;
    }

    Uint8List value;
    try {
      value = Uint8List.fromList(hex.decode(binaryCode.text));
    } catch (e) {
      _addLog('WriteError', "Error parsing hex $e");
      return;
    }

    try {
      await UniversalBle.writeValue(
        widget.deviceId,
        selectedCharacteristic!.service.uuid,
        selectedCharacteristic!.characteristic.uuid,
        value,
        BleOutputProperty.withResponse,
      );
      _addLog('Write', value);
    } catch (e) {
      print(e);
      _addLog('WriteError', e);
    }
  }

  Future<void> _setBleInputProperty(BleInputProperty inputProperty) async {
    if (selectedCharacteristic == null) return;
    try {
      if (inputProperty != BleInputProperty.disabled) {
        List<CharacteristicProperty> properties =
            selectedCharacteristic!.characteristic.properties;
        if (properties.contains(CharacteristicProperty.notify)) {
          inputProperty = BleInputProperty.notification;
        } else if (properties.contains(CharacteristicProperty.indicate)) {
          inputProperty = BleInputProperty.indication;
        } else {
          throw 'No notify or indicate property';
        }
      }
      await UniversalBle.setNotifiable(
        widget.deviceId,
        selectedCharacteristic!.service.uuid,
        selectedCharacteristic!.characteristic.uuid,
        inputProperty,
      );
      _addLog('BleInputProperty', inputProperty);
    } catch (e) {
      _addLog('NotifyError', e);
    }
  }

  bool isValidProperty(List<CharacteristicProperty> properties) {
    for (CharacteristicProperty property in properties) {
      if (selectedCharacteristic?.characteristic.properties
              .contains(property) ??
          false) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nameData),
        
        elevation: 4,
        actions: [
          if (_isScanning)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator.adaptive(
                    strokeWidth: 2,
                  )),
            ),
          if (!_isScanning)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: 
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  PlatformButton(
                    text: 'Connect',
                    enabled: !isConnected,
                    onPressed: () async {
                      try {
                        await UniversalBle.connect(widget.deviceId);
                      } catch (e) {
                        _addLog('ConnectError', e);
                      }
                    },
                  ),
                  PlatformButton(
                    text: 'Disconnect',
                    enabled: isConnected,
                    onPressed: () {
                      UniversalBle.disconnect(widget.deviceId);
                    },
                  ),
                  Icon(
                    isConnected
                        ? Icons.bluetooth_connected
                        : Icons.bluetooth_disabled,
                    color: isConnected ? Colors.greenAccent : Colors.red,
                    size: 20,
                  ),
                ],
              ),
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/bg_main.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: ResponsiveView(builder: (_, DeviceType deviceType) {
        return Row(
          children: [
            _controller.value
                ? Expanded(child: WebView(_controller))
                : const Text("not init"),
          ],
        );
      }))
       
    );
  }
}
