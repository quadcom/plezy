import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/receiver/eiscp.dart';

/// A packet as an Onkyo sends it: data ends with EOF, CR, LF.
Uint8List receiverPacket(String message) {
  final data = ascii.encode('!1$message\x1a\r\n');
  final bytes = ByteData(16 + data.length)
    ..setUint32(0, 0x49534350)
    ..setUint32(4, 16)
    ..setUint32(8, data.length)
    ..setUint8(12, 1);
  final out = bytes.buffer.asUint8List();
  out.setRange(16, out.length, data);
  return out;
}

void main() {
  group('Eiscp.encode', () {
    test('builds the 16-byte header and the message', () {
      final packet = Eiscp.encode(Eiscp.volumeUp);
      expect(ascii.decode(packet.sublist(0, 4)), 'ISCP');
      final header = ByteData.sublistView(packet);
      expect(header.getUint32(4), 16);
      expect(header.getUint32(8), '!1MVLUP\r'.length);
      expect(packet[12], 1);
      expect(packet.sublist(13, 16), [0, 0, 0]);
      expect(ascii.decode(packet.sublist(16)), '!1MVLUP\r');
    });

    test('discovery asks any unit type', () {
      expect(ascii.decode(Eiscp.discoveryPacket().sublist(16)), '!xECNQSTN\r');
    });
  });

  group('replies', () {
    test('messageOf strips the start, unit type and end marks', () {
      expect(Eiscp.messageOf(ascii.encode('!1MVL2A\x1a\r\n')), 'MVL2A');
      expect(Eiscp.messageOf(ascii.encode('!1AMT01\r')), 'AMT01');
      expect(Eiscp.messageOf(ascii.encode('nothing')), isNull);
    });

    test('volume and mute', () {
      expect(Eiscp.volumeOf('MVL2A'), 0x2A);
      expect(Eiscp.volumeOf('MVLN/A'), isNull);
      expect(Eiscp.volumeOf('AMT01'), isNull);
      expect(Eiscp.mutedOf('AMT01'), isTrue);
      expect(Eiscp.mutedOf('AMT00'), isFalse);
      expect(Eiscp.mutedOf('MVL10'), isNull);
    });

    test('display volume counts half steps', () {
      expect(Eiscp.displayVolume(0x50), '40');
      expect(Eiscp.displayVolume(0x51), '40.5');
      expect(Eiscp.displayVolume(0), '0');
    });
  });

  group('EiscpReader', () {
    test('reads packets split across chunks and several in one chunk', () {
      final reader = EiscpReader();
      final one = receiverPacket('MVL2A');
      final two = receiverPacket('AMT01');
      expect(reader.add(one.sublist(0, 5)), isEmpty);
      expect(reader.add(one.sublist(5, 20)), isEmpty);
      expect(reader.add([...one.sublist(20), ...two]), ['MVL2A', 'AMT01']);
    });

    test('skips junk before a packet and a bad header', () {
      final reader = EiscpReader();
      final bad = [...ascii.encode('ISCP'), 0, 0, 0, 1, 0, 0, 0, 1];
      expect(reader.add([1, 2, 3, ...bad, ...receiverPacket('MVL10')]), ['MVL10']);
    });
  });

  group('FoundReceiver', () {
    test('parses a discovery reply', () {
      final found = FoundReceiver.parse('ECNTX-RZ50/60128/DX/0009B0123456', '192.0.2.40')!;
      expect(found.model, 'TX-RZ50');
      expect(found.port, 60128);
      expect(found.address, '192.0.2.40');
      expect(found.id, '0009B0123456');
    });

    test('ignores other messages', () {
      expect(FoundReceiver.parse('MVL10', '192.0.2.40'), isNull);
      expect(FoundReceiver.parse('ECN', '192.0.2.40'), isNull);
    });
  });
}
