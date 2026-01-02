// Author: Gamze Erkan
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db.dart';

class InstituteRoutes {
  Router get router {
    final router = Router();
    
    // GET all institutes with university info
    router.get('/', (Request req) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute('''
          SELECT i.*, u.university_name 
          FROM institute i 
          LEFT JOIN university u ON i.university_id = u.university_id 
          ORDER BY i.institute_id
        ''');
        final institutes = result.map((row) => row.toColumnMap()).toList();
        return Response.ok(
          jsonEncode(institutes),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // GET single institute
    router.get('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute(
          '''SELECT i.*, u.university_name 
             FROM institute i 
             LEFT JOIN university u ON i.university_id = u.university_id 
             WHERE i.institute_id = \$1''',
          parameters: [int.parse(id)],
        );
        if (result.isEmpty) {
          return Response.notFound(jsonEncode({'error': 'Institute not found'}));
        }
        return Response.ok(
          jsonEncode(result.first.toColumnMap()),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // POST new institute
    router.post('/', (Request req) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        final maxResult = await conn.execute('SELECT COALESCE(MAX(institute_id), 0) + 1 as next_id FROM institute');
        final nextId = maxResult.first.toColumnMap()['next_id'] as int;
        
        await conn.execute(
          'INSERT INTO institute (institute_id, institute_name, university_id) VALUES (\$1, \$2, \$3)',
          parameters: [nextId, body['institute_name'], body['university_id']],
        );
        return Response.ok(
          jsonEncode({'institute_id': nextId, ...body}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // PUT update institute
    router.put('/<id>', (Request req, String id) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        await conn.execute(
          'UPDATE institute SET institute_name = \$1, university_id = \$2 WHERE institute_id = \$3',
          parameters: [body['institute_name'], body['university_id'], int.parse(id)],
        );
        return Response.ok(
          jsonEncode({'institute_id': int.parse(id), ...body}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // DELETE institute
    router.delete('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        await conn.execute(
          'DELETE FROM institute WHERE institute_id = \$1',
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
