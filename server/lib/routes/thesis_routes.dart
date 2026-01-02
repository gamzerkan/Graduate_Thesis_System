// Author: Gamze Erkan
import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db.dart';

class ThesisRoutes {
  // Helper to convert DateTime and other types to JSON-safe format
  Map<String, dynamic> _toJsonSafe(Map<String, dynamic> row) {
    return row.map((key, value) {
      if (value is DateTime) {
        return MapEntry(key, value.toIso8601String().split('T')[0]); // Just date part
      }
      return MapEntry(key, value);
    });
  }
  
  Router get router {
    final router = Router();
    
    // GET all theses with related data
    router.get('/', (Request req) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute('''
          SELECT 
            t.*,
            p1.first_name as author_first_name, p1.last_name as author_last_name,
            p2.first_name as supervisor_first_name, p2.last_name as supervisor_last_name,
            p3.first_name as co_supervisor_first_name, p3.last_name as co_supervisor_last_name,
            i.institute_name, u.university_name, l.language_name
          FROM thesis t
          LEFT JOIN person p1 ON t.author_id = p1.person_id
          LEFT JOIN person p2 ON t.supervisor_id = p2.person_id
          LEFT JOIN person p3 ON t.co_supervisor_id = p3.person_id
          LEFT JOIN institute i ON t.institute_id = i.institute_id
          LEFT JOIN university u ON i.university_id = u.university_id
          LEFT JOIN language l ON t.language_id = l.language_id
          ORDER BY t.thesis_no DESC
        ''');
        final theses = result.map((row) => _toJsonSafe(row.toColumnMap())).toList();
        return Response.ok(
          jsonEncode(theses),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // SEARCH theses with filters
    router.post('/search', (Request req) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        var sql = '''
          SELECT 
            t.*,
            p1.first_name as author_first_name, p1.last_name as author_last_name,
            p2.first_name as supervisor_first_name, p2.last_name as supervisor_last_name,
            p3.first_name as co_supervisor_first_name, p3.last_name as co_supervisor_last_name,
            i.institute_name, u.university_name, u.university_id, l.language_name
          FROM thesis t
          LEFT JOIN person p1 ON t.author_id = p1.person_id
          LEFT JOIN person p2 ON t.supervisor_id = p2.person_id
          LEFT JOIN person p3 ON t.co_supervisor_id = p3.person_id
          LEFT JOIN institute i ON t.institute_id = i.institute_id
          LEFT JOIN university u ON i.university_id = u.university_id
          LEFT JOIN language l ON t.language_id = l.language_id
          WHERE 1=1
        ''';
        
        final params = <Object>[];
        var paramIndex = 1;
        
        // Title search
        if (body['title'] != null && body['title'].toString().isNotEmpty) {
          sql += ' AND LOWER(t.title) LIKE LOWER(\$${paramIndex})';
          params.add('%${body['title']}%');
          paramIndex++;
        }
        
        // Author search
        if (body['author_id'] != null) {
          sql += ' AND t.author_id = \$${paramIndex}';
          params.add(body['author_id']);
          paramIndex++;
        }
        
        // Supervisor search
        if (body['supervisor_id'] != null) {
          sql += ' AND t.supervisor_id = \$${paramIndex}';
          params.add(body['supervisor_id']);
          paramIndex++;
        }
        
        // Year range
        if (body['year_from'] != null) {
          sql += ' AND t.year >= \$${paramIndex}';
          params.add(body['year_from']);
          paramIndex++;
        }
        if (body['year_to'] != null) {
          sql += ' AND t.year <= \$${paramIndex}';
          params.add(body['year_to']);
          paramIndex++;
        }
        
        // Type filter
        if (body['type'] != null && body['type'].toString().isNotEmpty) {
          sql += ' AND t.type = \$${paramIndex}';
          params.add(body['type']);
          paramIndex++;
        }
        
        // University filter
        if (body['university_id'] != null) {
          sql += ' AND u.university_id = \$${paramIndex}';
          params.add(body['university_id']);
          paramIndex++;
        }
        
        // Institute filter
        if (body['institute_id'] != null) {
          sql += ' AND t.institute_id = \$${paramIndex}';
          params.add(body['institute_id']);
          paramIndex++;
        }
        
        // Language filter
        if (body['language_id'] != null) {
          sql += ' AND t.language_id = \$${paramIndex}';
          params.add(body['language_id']);
          paramIndex++;
        }
        
        sql += ' ORDER BY t.year DESC, t.thesis_no DESC';
        
        final result = await conn.execute(sql, parameters: params);
        var theses = result.map((row) => _toJsonSafe(row.toColumnMap())).toList();
        
        // Filter by keywords if provided
        if (body['keyword_ids'] != null && (body['keyword_ids'] as List).isNotEmpty) {
          final keywordIds = body['keyword_ids'] as List;
          final filteredTheses = <Map<String, dynamic>>[];
          
          for (var thesis in theses) {
            final kwResult = await conn.execute(
              'SELECT keyword_id FROM thesis_keyword WHERE thesis_no = \$1',
              parameters: [thesis['thesis_no']],
            );
            final thesisKeywords = kwResult.map((r) => r.toColumnMap()['keyword_id']).toList();
            if (keywordIds.any((kw) => thesisKeywords.contains(kw))) {
              filteredTheses.add(thesis);
            }
          }
          theses = filteredTheses;
        }
        
        // Filter by subjects if provided
        if (body['subject_ids'] != null && (body['subject_ids'] as List).isNotEmpty) {
          final subjectIds = body['subject_ids'] as List;
          final filteredTheses = <Map<String, dynamic>>[];
          
          for (var thesis in theses) {
            final subResult = await conn.execute(
              'SELECT topic_id FROM thesis_subject_topic WHERE thesis_no = \$1',
              parameters: [thesis['thesis_no']],
            );
            final thesisSubjects = subResult.map((r) => r.toColumnMap()['topic_id']).toList();
            if (subjectIds.any((sub) => thesisSubjects.contains(sub))) {
              filteredTheses.add(thesis);
            }
          }
          theses = filteredTheses;
        }
        
        return Response.ok(
          jsonEncode(theses),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // GET single thesis with all details
    router.get('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        final result = await conn.execute('''
          SELECT 
            t.*,
            p1.first_name as author_first_name, p1.last_name as author_last_name,
            p2.first_name as supervisor_first_name, p2.last_name as supervisor_last_name,
            p3.first_name as co_supervisor_first_name, p3.last_name as co_supervisor_last_name,
            i.institute_name, u.university_name, l.language_name
          FROM thesis t
          LEFT JOIN person p1 ON t.author_id = p1.person_id
          LEFT JOIN person p2 ON t.supervisor_id = p2.person_id
          LEFT JOIN person p3 ON t.co_supervisor_id = p3.person_id
          LEFT JOIN institute i ON t.institute_id = i.institute_id
          LEFT JOIN university u ON i.university_id = u.university_id
          LEFT JOIN language l ON t.language_id = l.language_id
          WHERE t.thesis_no = \$1
        ''', parameters: [int.parse(id)]);
        
        if (result.isEmpty) {
          return Response.notFound(jsonEncode({'error': 'Thesis not found'}));
        }
        
        final thesis = _toJsonSafe(result.first.toColumnMap());
        
        // Get keywords
        final kwResult = await conn.execute('''
          SELECT k.keyword_id, k.keyword_text 
          FROM thesis_keyword tk 
          JOIN keyword k ON tk.keyword_id = k.keyword_id 
          WHERE tk.thesis_no = \$1
        ''', parameters: [int.parse(id)]);
        thesis['keywords'] = kwResult.map((r) => r.toColumnMap()).toList();
        
        // Get subjects
        final subResult = await conn.execute('''
          SELECT s.topic_id, s.topic_name 
          FROM thesis_subject_topic ts 
          JOIN subject_topic s ON ts.topic_id = s.topic_id 
          WHERE ts.thesis_no = \$1
        ''', parameters: [int.parse(id)]);
        thesis['subjects'] = subResult.map((r) => r.toColumnMap()).toList();
        
        return Response.ok(
          jsonEncode(thesis),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // POST new thesis
    router.post('/', (Request req) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        final maxResult = await conn.execute('SELECT COALESCE(MAX(thesis_no), 0) + 1 as next_id FROM thesis');
        final nextId = maxResult.first.toColumnMap()['next_id'] as int;
        
        await conn.execute('''
          INSERT INTO thesis (
            thesis_no, title, abstract, year, type, num_of_pages,
            submission_date, author_id, supervisor_id, co_supervisor_id,
            institute_id, language_id
          ) VALUES (\$1, \$2, \$3, \$4, \$5, \$6, \$7, \$8, \$9, \$10, \$11, \$12)
        ''', parameters: [
          nextId,
          body['title'],
          body['abstract'],
          body['year'],
          body['type'],
          body['num_of_pages'],
          body['submission_date'],
          body['author_id'],
          body['supervisor_id'],
          body['co_supervisor_id'],
          body['institute_id'],
          body['language_id'],
        ]);
        
        // Insert keywords
        if (body['keyword_ids'] != null) {
          for (var kwId in body['keyword_ids']) {
            await conn.execute(
              'INSERT INTO thesis_keyword (thesis_no, keyword_id) VALUES (\$1, \$2)',
              parameters: [nextId, kwId],
            );
          }
        }
        
        // Insert subjects
        if (body['subject_ids'] != null) {
          for (var subId in body['subject_ids']) {
            await conn.execute(
              'INSERT INTO thesis_subject_topic (thesis_no, topic_id) VALUES (\$1, \$2)',
              parameters: [nextId, subId],
            );
          }
        }
        
        return Response.ok(
          jsonEncode({'thesis_no': nextId, 'message': 'Thesis created successfully'}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // PUT update thesis
    router.put('/<id>', (Request req, String id) async {
      try {
        final body = jsonDecode(await req.readAsString());
        final conn = await Database.getConnection();
        
        await conn.execute('''
          UPDATE thesis SET 
            title = \$1, abstract = \$2, year = \$3, type = \$4, num_of_pages = \$5,
            submission_date = \$6, author_id = \$7, supervisor_id = \$8, 
            co_supervisor_id = \$9, institute_id = \$10, language_id = \$11
          WHERE thesis_no = \$12
        ''', parameters: [
          body['title'],
          body['abstract'],
          body['year'],
          body['type'],
          body['num_of_pages'],
          body['submission_date'],
          body['author_id'],
          body['supervisor_id'],
          body['co_supervisor_id'],
          body['institute_id'],
          body['language_id'],
          int.parse(id),
        ]);
        
        // Update keywords - delete existing and insert new
        await conn.execute('DELETE FROM thesis_keyword WHERE thesis_no = \$1', parameters: [int.parse(id)]);
        if (body['keyword_ids'] != null) {
          for (var kwId in body['keyword_ids']) {
            await conn.execute(
              'INSERT INTO thesis_keyword (thesis_no, keyword_id) VALUES (\$1, \$2)',
              parameters: [int.parse(id), kwId],
            );
          }
        }
        
        // Update subjects
        await conn.execute('DELETE FROM thesis_subject_topic WHERE thesis_no = \$1', parameters: [int.parse(id)]);
        if (body['subject_ids'] != null) {
          for (var subId in body['subject_ids']) {
            await conn.execute(
              'INSERT INTO thesis_subject_topic (thesis_no, topic_id) VALUES (\$1, \$2)',
              parameters: [int.parse(id), subId],
            );
          }
        }
        
        return Response.ok(
          jsonEncode({'thesis_no': int.parse(id), 'message': 'Thesis updated successfully'}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    // DELETE thesis
    router.delete('/<id>', (Request req, String id) async {
      try {
        final conn = await Database.getConnection();
        
        // Delete related records first
        await conn.execute('DELETE FROM thesis_keyword WHERE thesis_no = \$1', parameters: [int.parse(id)]);
        await conn.execute('DELETE FROM thesis_subject_topic WHERE thesis_no = \$1', parameters: [int.parse(id)]);
        await conn.execute('DELETE FROM thesis WHERE thesis_no = \$1', parameters: [int.parse(id)]);
        
        return Response.ok(jsonEncode({'message': 'Deleted successfully'}));
      } catch (e) {
        return Response.internalServerError(body: jsonEncode({'error': e.toString()}));
      }
    });
    
    return router;
  }
}
