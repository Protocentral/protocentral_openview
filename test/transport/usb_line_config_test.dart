// Copyright (c) 2024-2026 protocentral
// SPDX-License-Identifier: MIT

import 'package:OpenView/transport/usb_serial_service.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records settings without loading the native serial library. Fields start at
/// -1, libserialport's "leave unchanged".
class _FakeConfig extends Fake implements SerialPortConfig {
  @override
  int baudRate = -1;
  @override
  int bits = -1;
  @override
  int stopBits = -1;
  @override
  int parity = -1;
  @override
  int dtr = -1;
  @override
  int rts = -1;
  int? flowControl;

  @override
  void setFlowControl(int value) => flowControl = value;
}

void main() {
  _FakeConfig configure({required bool isWindows}) {
    final cfg = _FakeConfig();
    UsbSerialService.configureLine(cfg, baudRate: 57600, isWindows: isWindows);
    return cfg;
  }

  test('Windows asserts DTR and RTS so native-USB boards send data', () {
    final cfg = configure(isWindows: true);
    expect(cfg.dtr, SerialPortDtr.on);
    expect(cfg.rts, SerialPortRts.on);
  });

  test('other platforms leave DTR and RTS to the OS', () {
    final cfg = configure(isWindows: false);
    expect(cfg.dtr, SerialPortDtr.invalid);
    expect(cfg.rts, SerialPortRts.invalid);
  });

  test('every platform uses 8N1 without flow control at the board baud rate',
      () {
    for (final isWindows in [true, false]) {
      final cfg = configure(isWindows: isWindows);
      expect(cfg.baudRate, 57600);
      expect(cfg.bits, 8);
      expect(cfg.stopBits, 1);
      expect(cfg.parity, SerialPortParity.none);
      expect(cfg.flowControl, SerialPortFlowControl.none);
    }
  });
}
