// Author: Gamze Erkan
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db.dart';

class KeywordRoutes {
  Router get router {
    final router = Router();
    
    // GET all keywords
    router.get('/', (Request req) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute('SELECT * FROM keyword ORDER BY keyword_id');
        final keywords = result.map((row) => row.toColumnMap()).toList();
        return Response.ok(
          jsonEncode(keywords),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // GET single keyword
    router.get('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute(
          'SELECT * FROM keyword WHERE keyword_id = \$1',
          parameters: [int.parse(id)],
        );
        if (result.isEmpty) {
          return Response.notFound(jsonEncode({'error': 'Keyword not found'}));
        }
        return Response.ok(
          jsonEncode(result.first.toColumnMap()),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // POST new keyword
    router.post('/', (Request req) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        final maxResult = await conn.execute('SELECT COALESCE(MAX(keyword_id), 0) + 1 as next_id FROM keyword');
        final nextId = maxResult.first.toColumnMap()['next_id'] as int;
        
        await conn.execute(
          'INSERT INTO keyword (keyword_id, keyword_text) VALUES (\$1, \$2)',
          parameters: [nextId, body['keyword_text']],
        );
        return Response.ok(
          jsonEncode({'keyword_id': nextId, 'keyword_text': body['keyword_text']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // PUT update keyword
    router.put('/<id>', (Request req, String id) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        await conn.execute(
          'UPDATE keyword SET keyword_text = \$1 WHERE keyword_id = \$2',
          parameters: [body['keyword_text'], int.parse(id)],
        );
        return Response.ok(
          jsonEncode({'keyword_id': int.parse(id), 'keyword_text': body['keyword_text']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // DELETE keyword
    router.delete('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        await conn.execute(
          'DELETE FROM keyword WHERE keyword_id = \$1',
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
