// Backend Server - REST API with Shelf framework
// Connects to PostgreSQL and provides endpoints for mobile app
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

import 'package:gts_server/db.dart';
import 'package:gts_server/routes/university_routes.dart';
import 'package:gts_server/routes/institute_routes.dart';
import 'package:gts_server/routes/person_routes.dart';
import 'package:gts_server/routes/language_routes.dart';
import 'package:gts_server/routes/keyword_routes.dart';
import 'package:gts_server/routes/subject_routes.dart';
import 'package:gts_server/routes/thesis_routes.dart';

void main() async {
  final app = Router();
  
  // Health check
  app.get('/', (Request req) => Response.ok('GTS API Server is running! 🚀'));
  
  // Mount all routes
  app.mount('/api/universities', UniversityRoutes().router.call);
  app.mount('/api/institutes', InstituteRoutes().router.call);
  app.mount('/api/persons', PersonRoutes().router.call);
  app.mount('/api/languages', LanguageRoutes().router.call);
  app.mount('/api/keywords', KeywordRoutes().router.call);
  app.mount('/api/subjects', SubjectRoutes().router.call);
  app.mount('/api/theses', ThesisRoutes().router.call);
  
  // CORS middleware
  final handler = Pipeline()
      .addMiddleware(_corsMiddleware())
      .addMiddleware(logRequests())
      .addHandler(app.call);
  
  final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);
  print('🚀 Server running on http://${server.address.host}:${server.port}');
}

Middleware _corsMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }
      final response = await innerHandler(request);
      return response.change(headers: _corsHeaders);
    };
  };
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
};
