class RobotMessageType {
  static const START = 'START';
  static const STOP = 'STOP';
  static const RESET = 'RESET';
  static const HEART_BIT = 'HEART_BIT';
  static const PLAY_SONG = 'PLAY_SONG';
  static const PLAY_NOTE = 'PLAY_NOTE';
  static const JOY_STICK = 'JOY_STICK';
  static const SPEED_CONTROL = 'SPEED_CONTROL';
  static const SERVO = 'SERVO';
  static const BUZZER = 'BUZZER';
  static const LED_RGB = 'LED_RGB';
  static const RING_LED = 'RING_LED';
  static const LED_MATRIX = 'LED_MATRIX';
  static const RUN = 'RUN';
  static const RELAY = 'RELAY';
  static const LED_7 = 'LED_7';
  static const TRAFFIC_LIGHT = 'TRAFFIC_LIGHT';
  static const LED_ONLY = 'LED_ONLY';
  static const NAMING_ROBOT = 'NAMING_ROBOT';
  static const DefaultHeader = [0xff, 0x55];
  static const default_Module = 0x00;
  static const BLUETOOTH_UUID = '4FAFC201-1FB5-459E-8FCC-C5C9C331914B';
  static const BLUETOOTH_CHARACTERISTIC_UUID =
      'BEB5483E-36E1-4688-B7F5-EA07361B26A8';
}

class MessageLength {
  static const Length2 = 0x02;
  static const Length3 = 0x03;
  static const Length6 = 0x06;
  static const Length7 = 0x07;
  static const Length9 = 0x09;
  static const Length10 = 0x0a;
  static const Length14 = 0x0e;
  static const Length45 = 0x2d;
}

class ActionID {
  static const GET = 0x01;
  static const RUN = 0x02;
  static const RESET = 0x04;
  static const START = 0x05;
  static const STOP = 0x00;
}

class DeviceID {
  static const HEART_BIT = 0x0f;
  static const ULTRASONIC_SENSOR = 0x01;
  static const LINEFOLLOWER = 0x02;
  static const LIGHT_SENSOR_VALUE = 0x03;
  static const COLOR_SENSOR = 0x04;
  static const JOYSTICK = 0x05;
  static const SERVO = 0x0c;
  static const BTN_MODE = 0x06;
  static const LEDMATRIX = 0x07;
  static const RGBLED = 0x08;
  static const TONE = 0x09;
  static const SOUND_SENSOR = 0x0a;
  static const RING_LED = 0x0b;
  static const RELAY = 0x13;
  static const LED_7 = 0x10;
  static const TRAFFIC_LIGHT = 0x12;
  static const LED_ONLY = 0x11;
  static const KEYBROAD = 0x14;
  static const STOP = 0x00;
  static const BATTERY = 0x3C;
  static const ROBOT_NAMING = 0x69;
}

class PortID {
  static const Port1 = 0x01;
  static const Port2 = 0x02;
  static const Port3 = 0x03;
  static const Port4 = 0x04;
  static const Port5 = 0x05;
  static const Port6 = 0x06;
  static const Port7 = 0x07;
  static const Port8 = 0x08;
  static const default_Port = 0x00;

  static const List<int> mapPort = [
    0x01,
    0x02,
    0x03,
    0x04,
    0x05,
    0x06,
    0x07,
    0x08,
  ];
}

class NOTES {
  
}