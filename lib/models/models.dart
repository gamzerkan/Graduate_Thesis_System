// Author: Gamze Erkan
// Data Models - Classes that represent database tables
// Each model has fromJson/toJson for API communication

class University {
  final int universityId;
  final String universityName;

  University({required this.universityId, required this.universityName});

  factory University.fromJson(Map<String, dynamic> json) {
    return University(
      universityId: json['university_id'] as int,
      universityName: json['university_name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'university_id': universityId,
    'university_name': universityName,
  };
}

class Institute {
  final int instituteId;
  final String instituteName;
  final int universityId;
  final String? universityName;

  Institute({
    required this.instituteId,
    required this.instituteName,
    required this.universityId,
    this.universityName,
  });

  factory Institute.fromJson(Map<String, dynamic> json) {
    return Institute(
      instituteId: json['institute_id'] as int,
      instituteName: json['institute_name'] as String,
      universityId: json['university_id'] as int,
      universityName: json['university_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'institute_id': instituteId,
    'institute_name': instituteName,
    'university_id': universityId,
  };
}

class Person {
  final int personId;
  final String firstName;
  final String lastName;

  Person({required this.personId, required this.firstName, required this.lastName});

  String get fullName => '$firstName $lastName';

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      personId: json['person_id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'person_id': personId,
    'first_name': firstName,
    'last_name': lastName,
  };
}

class Language {
  final int languageId;
  final String languageName;

  Language({required this.languageId, required this.languageName});

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      languageId: json['language_id'] as int,
      languageName: json['language_name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'language_id': languageId,
    'language_name': languageName,
  };
}

class Keyword {
  final int keywordId;
  final String keywordText;

  Keyword({required this.keywordId, required this.keywordText});

  factory Keyword.fromJson(Map<String, dynamic> json) {
    return Keyword(
      keywordId: json['keyword_id'] as int,
      keywordText: json['keyword_text'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'keyword_id': keywordId,
    'keyword_text': keywordText,
  };
}

class SubjectTopic {
  final int topicId;
  final String topicName;

  SubjectTopic({required this.topicId, required this.topicName});

  factory SubjectTopic.fromJson(Map<String, dynamic> json) {
    return SubjectTopic(
      topicId: json['topic_id'] as int,
      topicName: json['topic_name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'topic_id': topicId,
    'topic_name': topicName,
  };
}

class Thesis {
  final int thesisNo;
  final String title;
  final String abstract_;
  final int year;
  final String type;
  final int numOfPages;
  final String submissionDate;
  final int authorId;
  final int supervisorId;
  final int? coSupervisorId;
  final int instituteId;
  final int languageId;
  
  // Joined fields
  final String? authorFirstName;
  final String? authorLastName;
  final String? supervisorFirstName;
  final String? supervisorLastName;
  final String? coSupervisorFirstName;
  final String? coSupervisorLastName;
  final String? instituteName;
  final String? universityName;
  final String? languageName;
  final List<Keyword>? keywords;
  final List<SubjectTopic>? subjects;

  Thesis({
    required this.thesisNo,
    required this.title,
    required this.abstract_,
    required this.year,
    required this.type,
    required this.numOfPages,
    required this.submissionDate,
    required this.authorId,
    required this.supervisorId,
    this.coSupervisorId,
    required this.instituteId,
    required this.languageId,
    this.authorFirstName,
    this.authorLastName,
    this.supervisorFirstName,
    this.supervisorLastName,
    this.coSupervisorFirstName,
    this.coSupervisorLastName,
    this.instituteName,
    this.universityName,
    this.languageName,
    this.keywords,
    this.subjects,
  });

  String get authorFullName => '${authorFirstName ?? ''} ${authorLastName ?? ''}'.trim();
  String get supervisorFullName => '${supervisorFirstName ?? ''} ${supervisorLastName ?? ''}'.trim();
  String? get coSupervisorFullName {
    if (coSupervisorFirstName == null) return null;
    return '${coSupervisorFirstName ?? ''} ${coSupervisorLastName ?? ''}'.trim();
  }

  factory Thesis.fromJson(Map<String, dynamic> json) {
    return Thesis(
      thesisNo: json['thesis_no'] as int,
      title: json['title'] as String,
      abstract_: json['abstract'] as String,
      year: json['year'] as int,
      type: json['type'] as String,
      numOfPages: json['num_of_pages'] as int,
      submissionDate: json['submission_date']?.toString() ?? '',
      authorId: json['author_id'] as int,
      supervisorId: json['supervisor_id'] as int,
      coSupervisorId: json['co_supervisor_id'] as int?,
      instituteId: json['institute_id'] as int,
      languageId: json['language_id'] as int,
      authorFirstName: json['author_first_name'] as String?,
      authorLastName: json['author_last_name'] as String?,
      supervisorFirstName: json['supervisor_first_name'] as String?,
      supervisorLastName: json['supervisor_last_name'] as String?,
      coSupervisorFirstName: json['co_supervisor_first_name'] as String?,
      coSupervisorLastName: json['co_supervisor_last_name'] as String?,
      instituteName: json['institute_name'] as String?,
      universityName: json['university_name'] as String?,
      languageName: json['language_name'] as String?,
      keywords: json['keywords'] != null
          ? (json['keywords'] as List).map((k) => Keyword.fromJson(k)).toList()
          : null,
      subjects: json['subjects'] != null
          ? (json['subjects'] as List).map((s) => SubjectTopic.fromJson(s)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'thesis_no': thesisNo,
    'title': title,
    'abstract': abstract_,
    'year': year,
    'type': type,
    'num_of_pages': numOfPages,
    'submission_date': submissionDate,
    'author_id': authorId,
    'supervisor_id': supervisorId,
    'co_supervisor_id': coSupervisorId,
    'institute_id': instituteId,
    'language_id': languageId,
    'keyword_ids': keywords?.map((k) => k.keywordId).toList(),
    'subject_ids': subjects?.map((s) => s.topicId).toList(),
  };
}
