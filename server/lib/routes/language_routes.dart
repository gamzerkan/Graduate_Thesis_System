// Author: Gamze Erkan
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db.dart';

class LanguageRoutes {
  Router get router {
    final router = Router();
    
    // GET all languages
    router.get('/', (Request req) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute('SELECT * FROM language ORDER BY language_id');
        final languages = result.map((row) => row.toColumnMap()).toList();
        return Response.ok(
          jsonEncode(languages),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // GET single language
    router.get('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute(
          'SELECT * FROM language WHERE language_id = \$1',
          parameters: [int.parse(id)],
        );
        if (result.isEmpty) {
          return Response.notFound(jsonEncode({'error': 'Language not found'}));
        }
        return Response.ok(
          jsonEncode(result.first.toColumnMap()),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // POST new language
    router.post('/', (Request req) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        final maxResult = await conn.execute('SELECT COALESCE(MAX(language_id), 0) + 1 as next_id FROM language');
        final nextId = maxResult.first.toColumnMap()['next_id'] as int;
        
        await conn.execute(
          'INSERT INTO language (language_id, language_name) VALUES (\$1, \$2)',
          parameters: [nextId, body['language_name']],
        );
        return Response.ok(
          jsonEncode({'language_id': nextId, 'language_name': body['language_name']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // PUT update language
    router.put('/<id>', (Request req, String id) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        await conn.execute(
          'UPDATE language SET language_name = \$1 WHERE language_id = \$2',
          parameters: [body['language_name'], int.parse(id)],
        );
        return Response.ok(
          jsonEncode({'language_id': int.parse(id), 'language_name': body['language_name']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // DELETE language
    router.delete('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        await conn.execute(
          'DELETE FROM language WHERE language_id = \$1',
          parameters: [int.parse(id)],
        );
        return Response.ok(jsonEncode({'message': 'Deleted successfully'}));
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    return router;
  }
}
