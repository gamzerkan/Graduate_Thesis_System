// Author: Gamze Erkan
// Database Connection - PostgreSQL configuration and helper methods
import 'dart:convert';
import 'package:postgres/postgres.dart';

class Database {
  static Connection? _connection;
  
  // ⚠️ PostgreSQL bağlantı bilgilerinizi buraya girin
  static const String host = 'localhost';
  static const int port = 5432;
  static const String database = 'GtsDb';  // veritabanı adınız
  static const String username = 'postgres';  // kullanıcı adınız
  static const String password = 'NewPassword123';  // şifreniz
  
  static Future<Connection> getConnection() async {
    if (_connection == null) {
      _connection = await Connection.open(
        Endpoint(
          host: host,
          port: port,
          database: database,
          username: username,
          password: password,
        ),
        settings: ConnectionSettings(sslMode: SslMode.disable),
      );
      print('✅ PostgreSQL bağlantısı başarılı!');
    }
    return _connection!;
  }
  
  static Future<void> close() async {
    await _connection?.close();
    _connection = null;
  }
  
  // Generic query helper
  static Future<List<Map<String, dynamic>>> query(String sql, [List<Object?>? params]) async {
    final conn = await getConnection();
    final result = await conn.execute(Sql.named(sql), parameters: _convertParams(params));
    return result.map((row) => row.toColumnMap()).toList();
  }
  
  static Future<int> execute(String sql, [List<Object?>? params]) async {
    final conn = await getConnection();
    final result = await conn.execute(Sql.named(sql), parameters: _convertParams(params));
    return result.affectedRows;
  }
  
  static Map<String, Object?>? _convertParams(List<Object?>? params) {
    if (params == null) return null;
    final map = <String, Object?>{};
    for (var i = 0; i < params.length; i++) {
      map['p${i + 1}'] = params[i];
    }
    return map;
  }
}
