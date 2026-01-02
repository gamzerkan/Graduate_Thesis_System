// Author: Gamze Erkan
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db.dart';

class SubjectRoutes {
  Router get router {
    final router = Router();
    
    // GET all subjects
    router.get('/', (Request req) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute('SELECT * FROM subject_topic ORDER BY topic_id');
        final subjects = result.map((row) => row.toColumnMap()).toList();
        return Response.ok(
          jsonEncode(subjects),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // GET single subject
    router.get('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute(
          'SELECT * FROM subject_topic WHERE topic_id = \$1',
          parameters: [int.parse(id)],
        );
        if (result.isEmpty) {
          return Response.notFound(jsonEncode({'error': 'Subject not found'}));
        }
        return Response.ok(
          jsonEncode(result.first.toColumnMap()),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // POST new subject
    router.post('/', (Request req) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        final maxResult = await conn.execute('SELECT COALESCE(MAX(topic_id), 0) + 1 as next_id FROM subject_topic');
        final nextId = maxResult.first.toColumnMap()['next_id'] as int;
        
        await conn.execute(
          'INSERT INTO subject_topic (topic_id, topic_name) VALUES (\$1, \$2)',
          parameters: [nextId, body['topic_name']],
        );
        return Response.ok(
          jsonEncode({'topic_id': nextId, 'topic_name': body['topic_name']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // PUT update subject
    router.put('/<id>', (Request req, String id) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        await conn.execute(
          'UPDATE subject_topic SET topic_name = \$1 WHERE topic_id = \$2',
          parameters: [body['topic_name'], int.parse(id)],
        );
        return Response.ok(
          jsonEncode({'topic_id': int.parse(id), 'topic_name': body['topic_name']}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // DELETE subject
    router.delete('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        await conn.execute(
          'DELETE FROM subject_topic WHERE topic_id = \$1',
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
