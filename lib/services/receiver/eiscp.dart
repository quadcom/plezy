import 'dart:convert';
import 'dart:typed_data';

/// Onkyo / Integra / Pioneer network control ("eISCP", TCP and UDP port
/// 60128), the part Plezy needs for remote volume (PLAN_SHA_100,
/// local/plans/onkyo-volume.md).
///
/// A packet is a 16-byte header - "ISCP", header size (16, big endian),
/// data size (big endian), version 1, three reserved bytes - then the message:
/// `!` + unit type (`1` = receiver, `x` = any, for discovery) + a three-letter
/// command + its parameter + an end mark (CR here; receivers send EOF and/or
/// CR LF).
class Eiscp {
  Eiscp._();

  static const defaultPort = 60128;
  static const headerSize = 16;
  static const _magic = [0x49, 0x53, 0x43, 0x50]; // "ISCP"

  /// Master volume one step up / down; mute on/off toggle; questions.
  static const volumeUp = 'MVLUP';
  static const volumeDown = 'MVLDOWN';
  static const muteToggle = 'AMTTG';
  static const volumeQuery = 'MVLQSTN';
  static const muteQuery = 'AMTQSTN';

  /// Discovery question every receiver on the LAN answers (UDP broadcast).
  static const discoveryQuery = 'ECNQSTN';

  /// One packet carrying [command] (e.g. `MVLUP`) for unit type [unit].
  static Uint8List encode(String command, {String unit = '1'}) {
    final data = ascii.encode('!$unit$command\r');
    final bytes = ByteData(headerSize + data.length);
    for (var i = 0; i < 4; i++) {
      bytes.setUint8(i, _magic[i]);
    }
    bytes.setUint32(4, headerSize);
    bytes.setUint32(8, data.length);
    bytes.setUint8(12, 1); // version
    final out = bytes.buffer.asUint8List();
    out.setRange(headerSize, out.length, data);
    return out;
  }

  /// The discovery packet (unit type `x`: any device).
  static Uint8List discoveryPacket() => encode(discoveryQuery, unit: 'x');

  /// The message inside one packet's data, without `!`, unit type and end
  /// marks (`MVL2A`); null when it isn't a message.
  static String? messageOf(List<int> data) {
    var text = latin1.decode(data, allowInvalid: true);
    final bang = text.indexOf('!');
    if (bang < 0 || text.length < bang + 2) return null;
    text = text.substring(bang + 2);
    final end = text.indexOf(RegExp('[\x1a\r\n]'));
    if (end >= 0) text = text.substring(0, end);
    return text.length >= 3 ? text : null;
  }

  /// Master volume from an `MVLxx` reply (hex); null for anything else,
  /// including `MVLN/A` (the receiver is in standby).
  static int? volumeOf(String message) {
    if (!message.startsWith('MVL')) return null;
    final value = message.substring(3);
    if (value.isEmpty || value.length > 3) return null;
    return int.tryParse(value, radix: 16);
  }

  /// Mute state from an `AMT00` / `AMT01` reply; null for anything else.
  static bool? mutedOf(String message) {
    return switch (message) {
      'AMT00' => false,
      'AMT01' => true,
      _ => null,
    };
  }

  /// The number the receiver's own display shows for [raw]: recent Onkyo
  /// receivers (the TX-RZ50 among them) count in half steps, so 0x50 = "40".
  /// To check on the real unit (plan 100, Stage 1).
  static String displayVolume(int raw) {
    final whole = raw ~/ 2;
    return raw.isOdd ? '$whole.5' : '$whole';
  }
}

/// Splits a TCP byte stream into eISCP messages; packets may arrive split or
/// several at once. Bytes that aren't a packet are skipped up to the next
/// "ISCP".
class EiscpReader {
  final _buffer = BytesBuilder(copy: false);
  Uint8List _pending = Uint8List(0);

  /// Feeds [chunk]; returns every complete message so far.
  List<String> add(List<int> chunk) {
    _buffer.add(_pending);
    _buffer.add(chunk);
    var bytes = _buffer.takeBytes();
    final messages = <String>[];
    while (true) {
      final start = _indexOfMagic(bytes);
      if (start < 0) {
        // Keep a possible partial "ISCP" at the end.
        bytes = bytes.length > 3 ? Uint8List.sublistView(bytes, bytes.length - 3) : bytes;
        break;
      }
      if (start > 0) bytes = Uint8List.sublistView(bytes, start);
      if (bytes.length < Eiscp.headerSize) break;
      final view = ByteData.sublistView(bytes);
      final header = view.getUint32(4);
      final size = view.getUint32(8);
      if (header < Eiscp.headerSize || header > 64 || size > 4096) {
        // Not a real header: skip this "ISCP" and look again.
        bytes = Uint8List.sublistView(bytes, 4);
        continue;
      }
      if (bytes.length < header + size) break;
      final message = Eiscp.messageOf(Uint8List.sublistView(bytes, header, header + size));
      if (message != null) messages.add(message);
      bytes = Uint8List.sublistView(bytes, header + size);
    }
    _pending = Uint8List.fromList(bytes);
    return messages;
  }

  static int _indexOfMagic(Uint8List bytes) {
    for (var i = 0; i + 3 < bytes.length; i++) {
      if (bytes[i] == 0x49 && bytes[i + 1] == 0x53 && bytes[i + 2] == 0x43 && bytes[i + 3] == 0x50) return i;
    }
    return -1;
  }
}

/// A receiver that answered discovery: `ECN<model>/<port>/<region>/<id>`.
class FoundReceiver {
  final String model;
  final String address;
  final int port;
  final String id;

  const FoundReceiver({required this.model, required this.address, required this.port, required this.id});

  /// Parses an `ECN...` reply from [address]; null when it isn't one.
  static FoundReceiver? parse(String message, String address) {
    if (!message.startsWith('ECN')) return null;
    final parts = message.substring(3).split('/');
    if (parts.isEmpty || parts.first.trim().isEmpty) return null;
    final port = parts.length > 1 ? int.tryParse(parts[1].trim()) : null;
    return FoundReceiver(
      model: parts.first.trim(),
      address: address,
      port: port ?? Eiscp.defaultPort,
      id: parts.length > 3 ? parts[3].trim() : '',
    );
  }
}
