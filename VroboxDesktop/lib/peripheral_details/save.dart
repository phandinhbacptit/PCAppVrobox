// ignore_for_file: avoid_print, depend_on_referenced_packages

import 'dart:convert';
import 'dart:async';
import 'package:convert/convert.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:universal_ble/universal_ble.dart';
import 'package:vrobox/constant/constant.dart';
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
    int count = 0;
    _controller.setWebviewListener(WebviewEventsListener(
      onUrlChanged: (url) {
        if (count == 0) {
          _controller.loadUrl(urlData);
          count++;
        }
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
    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;
    setState(() {});
  }

  void sendMessage(Map<String, dynamic> message) async {
    String type = message['type'];

    ///1UGAAIRAQAB
    ///{"data": [255, 85, 6, 0, 2, 17, 1, 0, 1], "type": "Buffer"}
    /// [255, 85, 6, 0, 2, 17, 1, 0, 1]
    StringBuffer buffer = StringBuffer();
    // Uint8List uint8List = Uint8List(20);
    // List<int> data = List.empty();

    switch (type) {
      case RobotMessageType.START:
        {
          buffer
            ..write(RobotMessageType.DefaultHeader)
            ..write(MessageLength.Length9)
            ..write(RobotMessageType.default_Module)
            ..write(ActionID.START);
          break;
        }

      case RobotMessageType.LED_ONLY:
        {
          print(type);
          print(RobotMessageType.LED_ONLY == type);
          print(message['message']['state']);
          String isOn = message['message']['state'];
          print(isOn);
          print('===========================');
          // buffer = StringBuffer();
          // buffer
          //   ..write(0xff)
          //   ..write(0x55)
          //   ..write(MessageLength.Length6)
          //   ..write(RobotMessageType.default_Module)
          //   ..write(ActionID.RUN)
          //   ..write(DeviceID.LED_ONLY)
          //   ..write(PortID.Port1)
          //   ..write(PortID.default_Port)
          //   ..write(PortID.default_Port);
          List<int> test = [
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
          // /1UGAAIRAQAB
          // print(buffer.toString());
          Uint8List value;
          try {
            value = Uint8List.fromList(test);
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
              RobotMessageType.BLUETOOTH_UUID,
              RobotMessageType.BLUETOOTH_CHARACTERISTIC_UUID,
              value,
              BleOutputProperty.withResponse,
            );
            _addLog('Write', value);
          } catch (e) {
            print(e);
            _addLog('WriteError', e);
          }

          // data.add(0xff);
          // data.add(0x55);
          // data.add(MessageLength.Length6);
          // data.add(RobotMessageType.default_Module);
          // data.add(ActionID.RUN);
          // data.add(DeviceID.LED_ONLY);
          // data.add(PortID.Port1);
          // data.add(PortID.default_Port);
          // data.add(isOn == 'true' ? 1 : 0);
          break;
        }
    }

    print(buffer);
  }

  @override
  void dispose() {
    super.dispose();
    UniversalBle.onConnectionChanged = null;
    UniversalBle.onValueChanged = null;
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
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              isConnected
                  ? Icons.bluetooth_connected
                  : Icons.bluetooth_disabled,
              color: isConnected ? Colors.greenAccent : Colors.red,
              size: 20,
            ),
          )
        ],
      ),
      body: ResponsiveView(builder: (_, DeviceType deviceType) {
        return Row(
          children: [
            _controller.value
                ? Expanded(child: WebView(_controller))
                : const Text("not init"),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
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
                ],
              ),
            ),
            // if (deviceType == DeviceType.desktop)
            //   Expanded(
            //     flex: 1,
            //     child: Container(
            //       color: Theme.of(context).secondaryHeaderColor,
            //       child: discoveredServices.isEmpty
            //           ? const Center(
            //               child: Text('No Services Discovered'),
            //             )
            //           : ServicesListWidget(
            //               discoveredServices: discoveredServices,
            //               scrollable: true,
            //               onTap: (BleService service,
            //                   BleCharacteristic characteristic) {
            //                 setState(() {
            //                   selectedCharacteristic = (
            //                     service: service,
            //                     characteristic: characteristic
            //                   );
            //                 });
            //               },
            //             ),
            //     ),
            //   ),
            // Expanded(
            //   flex: 3,
            //   child: Align(
            //     alignment: Alignment.topCenter,
            //     child: SingleChildScrollView(
            //       child: Column(
            //         children: [
            //           // Top buttons
            //           Padding(
            //             padding: const EdgeInsets.all(8.0),
            //             child: Row(
            //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //               children: <Widget>[
            //                 PlatformButton(
            //                   text: 'Connect',
            //                   enabled: !isConnected,
            //                   onPressed: () async {
            //                     try {
            //                       await UniversalBle.connect(widget.deviceId);
            //                     } catch (e) {
            //                       _addLog('ConnectError', e);
            //                     }
            //                   },
            //                 ),
            //                 PlatformButton(
            //                   text: 'Disconnect',
            //                   enabled: isConnected,
            //                   onPressed: () {
            //                     UniversalBle.disconnect(widget.deviceId);
            //                   },
            //                 ),
            //               ],
            //             ),
            //           ),

            //           if (isValidProperty([
            //             CharacteristicProperty.write,
            //             CharacteristicProperty.writeWithoutResponse
            //           ]))
            //             Padding(
            //               padding: const EdgeInsets.symmetric(horizontal: 8.0),
            //               child: Form(
            //                 key: valueFormKey,
            //                 child: Padding(
            //                   padding: const EdgeInsets.all(8.0),
            //                   child: TextFormField(
            //                     controller: binaryCode,
            //                     validator: (value) {
            //                       if (value == null || value.isEmpty) {
            //                         return 'Please enter a value';
            //                       }
            //                       try {
            //                         hex.decode(binaryCode.text);
            //                         return null;
            //                       } catch (e) {
            //                         return 'Please enter a valid hex value ( without spaces or 0x (e.g. F0BB) )';
            //                       }
            //                     },
            //                     decoration: const InputDecoration(
            //                       hintText:
            //                           "Enter Hex values without spaces or 0x (e.g. F0BB)",
            //                       border: OutlineInputBorder(),
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             ),
            //           const Divider(),
            //           Padding(
            //             padding: const EdgeInsets.all(8.0),
            //             child: ResponsiveButtonsGrid(
            //               children: [
            //                 PlatformButton(
            //                   onPressed: () async {
            //                     //tuan7
            //                   },
            //                   enabled: isConnected,
            //                   text: 'tuan7',
            //                 ),
            //                 if (Capabilities.supportsRequestMtuApi)
            //                   PlatformButton(
            //                     enabled: isConnected,
            //                     onPressed: () async {
            //                       int mtu = await UniversalBle.requestMtu(
            //                           widget.deviceId, 247);
            //                       _addLog('MTU', mtu);
            //                     },
            //                     text: 'Request Mtu',
            //                   ),
            //                 PlatformButton(
            //                   enabled: isConnected &&
            //                       discoveredServices.isNotEmpty &&
            //                       isValidProperty([
            //                         CharacteristicProperty.read,
            //                       ]),
            //                   onPressed: _readValue,
            //                   text: 'Read',
            //                 ),
            //                 PlatformButton(
            //                   enabled: isConnected &&
            //                       discoveredServices.isNotEmpty &&
            //                       isValidProperty([
            //                         CharacteristicProperty.write,
            //                         CharacteristicProperty.writeWithoutResponse
            //                       ]),
            //                   onPressed: _writeValue,
            //                   text: 'Write',
            //                 ),
            //                 PlatformButton(
            //                   enabled: isConnected &&
            //                       discoveredServices.isNotEmpty &&
            //                       isValidProperty([
            //                         CharacteristicProperty.notify,
            //                         CharacteristicProperty.indicate
            //                       ]),
            //                   onPressed: () => _setBleInputProperty(
            //                       BleInputProperty.notification),
            //                   text: 'Subscribe',
            //                 ),
            //                 PlatformButton(
            //                   enabled: isConnected &&
            //                       discoveredServices.isNotEmpty &&
            //                       isValidProperty([
            //                         CharacteristicProperty.notify,
            //                         CharacteristicProperty.indicate
            //                       ]),
            //                   onPressed: () => _setBleInputProperty(
            //                       BleInputProperty.disabled),
            //                   text: 'Unsubscribe',
            //                 ),
            //                 if (Capabilities.supportsPairingApi)
            //                   PlatformButton(
            //                     onPressed: () async {
            //                       await UniversalBle.pair(widget.deviceId);
            //                     },
            //                     text: 'Pair',
            //                   ),
            //                 if (Capabilities.supportsPairingApi)
            //                   PlatformButton(
            //                     onPressed: () async {
            //                       bool isPaired = await UniversalBle.isPaired(
            //                           widget.deviceId);
            //                       _addLog('IsPaired', isPaired);
            //                     },
            //                     text: 'IsPaired',
            //                   ),
            //                 if (Capabilities.supportsPairingApi)
            //                   PlatformButton(
            //                     onPressed: () async {
            //                       await UniversalBle.unPair(widget.deviceId);
            //                     },
            //                     text: 'UnPair',
            //                   ),
            //               ],
            //             ),
            //           ),
            //           const Divider(),

            //           const SizedBox(height: 20),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),
          ],
        );
      }),
    );
  }
}
