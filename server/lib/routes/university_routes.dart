// Author: Gamze Erkan
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db.dart';

class UniversityRoutes {
  Router get router {
    final router = Router();
    
    // GET all universities
    router.get('/', (Request req) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute('SELECT * FROM university ORDER BY university_id');
        final universities = result.map((row) => row.toColumnMap()).toList();
        return Response.ok(
          jsonEncode(universities),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // GET single university
    router.get('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute(
          'SELECT * FROM university WHERE university_id = \$1',
          parameters: [int.parse(id)],
        );
        if (result.isEmpty) {
          return Response.notFound(jsonEncode({'error': 'University not found'}));
        }
        return Response.ok(
          jsonEncode(result.first.toColumnMap()),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // POST new university
    router.post('/', (Request req) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        // Get next ID
        final maxResult = await conn.execute('SELECT COALESCE(MAX(university_id), 0) + 1 as next_id FROM university');
        final nextId = maxResult.first.toColumnMap()['next_id'] as int;
        
        await conn.execute(
          'INSERT INTO university (university_id, university_name) VALUES (\$1, \$2)',
          parameters: [nextId, body['university_name']],
        );
        return Response.ok(
          jsonEncode({'university_id': nextId, 'university_name': body['university_name']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // PUT update university
    router.put('/<id>', (Request req, String id) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        await conn.execute(
          'UPDATE university SET university_name = \$1 WHERE university_id = \$2',
          parameters: [body['university_name'], int.parse(id)],
        );
        return Response.ok(
          jsonEncode({'university_id': int.parse(id), 'university_name': body['university_name']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // DELETE university
    router.delete('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        await conn.execute(
          'DELETE FROM university WHERE university_id = \$1',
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
