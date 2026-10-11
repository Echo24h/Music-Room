import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';
export 'package:hydration/hydration.dart';

class Int64StringConverter extends TypeConverter<Int64, String> {
  const Int64StringConverter();
  @override
  Int64 fromSql(String fromDb) => Int64.tryParseInt(fromDb) ?? Int64.ZERO;
  @override
  String toSql(Int64 value) => value.toString();
}

class ClockBarrierConverter extends TypeConverter<ClockBarrier<Int64>, String> {
  const ClockBarrierConverter();

  @override
  ClockBarrier<Int64> fromSql(String fromDb) {
    final idx = fromDb.indexOf(':');
    if (idx == -1) {
      throw FormatException(
        'Invalid ClockBarrier format. Expected "<clientId>:<clock>", but got: "$fromDb"',
        fromDb,
      );
    }
    return (
      clientId: fromDb.substring(0, idx),
      clock: Int64.parseInt(fromDb.substring(idx + 1)),
    );
  }

  @override
  String toSql(ClockBarrier<Int64> value) {
    return '${value.clientId}:${value.clock}';
  }
}

class LocalCapabilitiesConverter
    extends TypeConverter<LocalCapabilities, String> {
  const LocalCapabilitiesConverter();

  @override
  LocalCapabilities fromSql(String fromDb) {
    if (fromDb.isEmpty || fromDb == '{}') {
      return LocalCapabilities.empty;
    }
    try {
      final decoded = jsonDecode(fromDb) as Map<String, dynamic>;
      return LocalCapabilities.fromJson(decoded);
    } catch (_) {
      return LocalCapabilities.empty;
    }
  }

  @override
  String toSql(LocalCapabilities value) {
    return jsonEncode(value.toJson());
  }
}
