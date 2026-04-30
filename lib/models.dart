import 'package:flutter/material.dart';

// ─────────────────────── SUBJECT MODEL ────────────────────────
class Subject {
  final String id;
  final String name;
  final String code;
  final String instructor;
  final Color color;
  final int creditHours;
  final double progress;
  final int totalClasses;
  final int attendedClasses;
  final List<String> schedule; // e.g. ["Mon 09:00", "Wed 09:00"]
  final String room;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    required this.color,
    required this.creditHours,
    required this.progress,
    required this.totalClasses,
    required this.attendedClasses,
    required this.schedule,
    required this.room,
  });

  double get attendancePercentage =>
      totalClasses == 0 ? 0 : (attendedClasses / totalClasses) * 100;
}

// ─────────────────────── ASSIGNMENT MODEL ────────────────────────
class Assignment {
  final String id;
  final String title;
  final String subjectId;
  final String subjectName;
  final Color subjectColor;
  final DateTime dueDate;
  bool isCompleted;
  final String priority; // high, medium, low
  final String description;
  final String type; // essay, project, quiz, lab, presentation

  Assignment({
    required this.id,
    required this.title,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColor,
    required this.dueDate,
    this.isCompleted = false,
    required this.priority,
    required this.description,
    required this.type,
  });
}

// ─────────────────────── GRADE ENTRY MODEL ────────────────────────
class GradeEntry {
  final String id;
  final String subjectId;
  final String subjectName;
  final Color subjectColor;
  final double marksObtained;
  final double totalMarks;
  final String examType; // midterm, final, quiz, assignment, lab
  final DateTime date;
  final String semester;

  GradeEntry({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColor,
    required this.marksObtained,
    required this.totalMarks,
    required this.examType,
    required this.date,
    required this.semester,
  });

  double get percentage => (marksObtained / totalMarks) * 100;
  String get grade {
    double p = percentage;
    if (p >= 90) return 'A+';
    if (p >= 85) return 'A';
    if (p >= 80) return 'A-';
    if (p >= 75) return 'B+';
    if (p >= 70) return 'B';
    if (p >= 65) return 'B-';
    if (p >= 60) return 'C+';
    if (p >= 55) return 'C';
    if (p >= 50) return 'D';
    return 'F';
  }
}

// ─────────────────────── GROUP MODEL ────────────────────────
class StudyGroup {
  final String id;
  final String name;
  final String subject;
  final List<GroupMember> members;
  final DateTime lastActive;
  final String lastMessage;
  final Color color;
  final int unreadCount;

  StudyGroup({
    required this.id,
    required this.name,
    required this.subject,
    required this.members,
    required this.lastActive,
    required this.lastMessage,
    required this.color,
    required this.unreadCount,
  });
}

class GroupMember {
  final String id;
  final String name;
  final String avatar;
  final String? role; // e.g., 'admin', 'member'

  GroupMember({
    required this.id,
    required this.name,
    required this.avatar,
    this.role,
  });
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final String message; // alias for content — always set
  final DateTime time;
  final DateTime timestamp; // alias for time — always set
  final bool isMe;
  final String? groupId;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    String? message,
    required this.time,
    DateTime? timestamp,
    required this.isMe,
    this.groupId,
  })  : message = message ?? content,
        timestamp = timestamp ?? time;

  String get messageText => message ?? content;
  DateTime get messageTime => timestamp ?? time;
}

// ─────────────────────── INTERNSHIP MODEL ────────────────────────
class Internship {
  final String id;
  final String company;
  final String role;
  final String? title; // alias for role
  final String location;
  final String type; // Remote, On-site, Hybrid
  final String stipend;
  final DateTime deadline;
  final String description;
  final List<String> skills;
  final String logo;
  final String duration;
  bool isSaved;

  Internship({
    required this.id,
    required this.company,
    required this.role,
    this.title,
    required this.location,
    required this.type,
    required this.stipend,
    required this.deadline,
    required this.description,
    required this.skills,
    required this.logo,
    required this.duration,
    this.isSaved = false,
  });

  bool get isRemote => type.toLowerCase() == 'remote';
  String get displayTitle => title ?? role;
}

class Application {
  final String id;
  final String company;
  final String role;
  final String? position; // alias for role
  final String status; // applied, screening, interview, offer, rejected
  final DateTime appliedDate;
  final String? nextStep;
  final Color statusColor;
  final String? type;
  final String? stipend;

  Application({
    required this.id,
    required this.company,
    required this.role,
    this.position,
    required this.status,
    required this.appliedDate,
    this.nextStep,
    required this.statusColor,
    this.type,
    this.stipend,
  });

  String get displayPosition => position ?? role;
}

// ─────────────────────── NOTIFICATION MODEL ────────────────────────
class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final bool isRead;
  final String type; // assignment, grade, reminder, group, system

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
    required this.type,
  });
}

// ─────────────────────── HABIT MODEL ────────────────────────
class StudyHabit {
  final String id;
  final String name;
  final String icon;
  final Color color;
  final List<bool> weeklyCompletion; // 7 days
  final bool completedToday;
  final int targetMinutes;
  final int currentStreak;

  StudyHabit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.weeklyCompletion,
    bool? completedToday,
    this.targetMinutes = 60,
    this.currentStreak = 0,
  }) : completedToday = completedToday ?? (weeklyCompletion.isNotEmpty && weeklyCompletion.last);

  int get completedDays => weeklyCompletion.where((c) => c).length;
}

// ─────────────────────── SAMPLE DATA ────────────────────────
class SampleData {
  static List<Subject> subjects = [
    Subject(
      id: 's1',
      name: 'Data Structures & Algorithms',
      code: 'CS-301',
      instructor: 'Dr. Sarah Mitchell',
      color: const Color(0xFF1F3C88),
      creditHours: 4,
      progress: 0.72,
      totalClasses: 40,
      attendedClasses: 34,
      schedule: ['Mon 09:00 AM', 'Wed 09:00 AM', 'Fri 09:00 AM'],
      room: 'CS-204',
    ),
    Subject(
      id: 's2',
      name: 'Calculus & Linear Algebra',
      code: 'MATH-201',
      instructor: 'Prof. James Anderson',
      color: const Color(0xFF2EC4B6),
      creditHours: 3,
      progress: 0.58,
      totalClasses: 36,
      attendedClasses: 28,
      schedule: ['Tue 11:00 AM', 'Thu 11:00 AM'],
      room: 'MATH-101',
    ),
    Subject(
      id: 's3',
      name: 'Database Management Systems',
      code: 'CS-305',
      instructor: 'Dr. Priya Sharma',
      color: const Color(0xFF6C63FF),
      creditHours: 3,
      progress: 0.85,
      totalClasses: 38,
      attendedClasses: 36,
      schedule: ['Mon 02:00 PM', 'Wed 02:00 PM'],
      room: 'CS-110',
    ),
    Subject(
      id: 's4',
      name: 'Object-Oriented Programming',
      code: 'CS-302',
      instructor: 'Mr. David Chen',
      color: const Color(0xFFFF9F43),
      creditHours: 4,
      progress: 0.64,
      totalClasses: 40,
      attendedClasses: 30,
      schedule: ['Tue 09:00 AM', 'Thu 09:00 AM', 'Sat 10:00 AM'],
      room: 'CS-Lab-3',
    ),
    Subject(
      id: 's5',
      name: 'Technical Writing',
      code: 'ENG-201',
      instructor: 'Ms. Emma Wilson',
      color: const Color(0xFFFF6B6B),
      creditHours: 2,
      progress: 0.90,
      totalClasses: 28,
      attendedClasses: 26,
      schedule: ['Wed 04:00 PM'],
      room: 'ENG-205',
    ),
    Subject(
      id: 's6',
      name: 'Computer Networks',
      code: 'CS-401',
      instructor: 'Dr. Usman Malik',
      color: const Color(0xFF26de81),
      creditHours: 3,
      progress: 0.45,
      totalClasses: 36,
      attendedClasses: 20,
      schedule: ['Mon 12:00 PM', 'Fri 12:00 PM'],
      room: 'CS-305',
    ),
  ];

  static List<Assignment> assignments = [
    Assignment(
      id: 'a1',
      title: 'Binary Search Tree Implementation',
      subjectId: 's1',
      subjectName: 'Data Structures & Algorithms',
      subjectColor: const Color(0xFF1F3C88),
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: 'high',
      description:
          'Implement a complete Binary Search Tree with insert, delete, search, and traversal operations in C++. Include time complexity analysis for each operation.',
      type: 'project',
    ),
    Assignment(
      id: 'a2',
      title: 'Integration & Differentiation Quiz',
      subjectId: 's2',
      subjectName: 'Calculus & Linear Algebra',
      subjectColor: const Color(0xFF2EC4B6),
      dueDate: DateTime.now().add(const Duration(days: 1)),
      priority: 'high',
      description:
          'Quiz covering chapters 5–7: Integration by parts, substitution method, and matrix transformations.',
      type: 'quiz',
    ),
    Assignment(
      id: 'a3',
      title: 'ER Diagram for University System',
      subjectId: 's3',
      subjectName: 'Database Management Systems',
      subjectColor: const Color(0xFF6C63FF),
      dueDate: DateTime.now().add(const Duration(days: 5)),
      priority: 'medium',
      description:
          'Design a complete ER diagram for a University Management System. Include all entities, relationships, cardinalities, and assumptions.',
      type: 'project',
    ),
    Assignment(
      id: 'a4',
      title: 'Library Management System (OOP)',
      subjectId: 's4',
      subjectName: 'Object-Oriented Programming',
      subjectColor: const Color(0xFFFF9F43),
      dueDate: DateTime.now().add(const Duration(days: 7)),
      priority: 'medium',
      description:
          'Develop a Library Management System using OOP concepts: inheritance, polymorphism, encapsulation, and abstraction in Java.',
      type: 'project',
    ),
    Assignment(
      id: 'a5',
      title: 'Technical Report - AI in Healthcare',
      subjectId: 's5',
      subjectName: 'Technical Writing',
      subjectColor: const Color(0xFFFF6B6B),
      dueDate: DateTime.now().add(const Duration(days: 10)),
      priority: 'low',
      description:
          'Write a 2000-word technical report on the applications of Artificial Intelligence in modern healthcare systems.',
      type: 'essay',
    ),
    Assignment(
      id: 'a6',
      title: 'Network Topology Lab Report',
      subjectId: 's6',
      subjectName: 'Computer Networks',
      subjectColor: const Color(0xFF26de81),
      dueDate: DateTime.now().add(const Duration(days: 3)),
      priority: 'medium',
      description:
          'Configure and simulate a hybrid network topology using Cisco Packet Tracer. Document the setup, configurations, and test results.',
      type: 'lab',
    ),
    Assignment(
      id: 'a7',
      title: 'Sorting Algorithms Analysis',
      subjectId: 's1',
      subjectName: 'Data Structures & Algorithms',
      subjectColor: const Color(0xFF1F3C88),
      dueDate: DateTime.now().subtract(const Duration(days: 3)),
      isCompleted: true,
      priority: 'high',
      description:
          'Implement and compare Bubble, Merge, Quick, and Heap sort. Provide empirical analysis with graphs.',
      type: 'project',
    ),
    Assignment(
      id: 'a8',
      title: 'SQL Queries Practice Set',
      subjectId: 's3',
      subjectName: 'Database Management Systems',
      subjectColor: const Color(0xFF6C63FF),
      dueDate: DateTime.now().subtract(const Duration(days: 7)),
      isCompleted: true,
      priority: 'medium',
      description: 'Complete 50 SQL queries covering JOINs, subqueries, and aggregations.',
      type: 'lab',
    ),
  ];

  static List<GradeEntry> grades = [
    GradeEntry(
      id: 'g1',
      subjectId: 's1',
      subjectName: 'Data Structures & Algorithms',
      subjectColor: const Color(0xFF1F3C88),
      marksObtained: 82,
      totalMarks: 100,
      examType: 'Midterm',
      date: DateTime.now().subtract(const Duration(days: 30)),
      semester: 'Fall 2024',
    ),
    GradeEntry(
      id: 'g2',
      subjectId: 's2',
      subjectName: 'Calculus & Linear Algebra',
      subjectColor: const Color(0xFF2EC4B6),
      marksObtained: 76,
      totalMarks: 100,
      examType: 'Midterm',
      date: DateTime.now().subtract(const Duration(days: 28)),
      semester: 'Fall 2024',
    ),
    GradeEntry(
      id: 'g3',
      subjectId: 's3',
      subjectName: 'Database Management Systems',
      subjectColor: const Color(0xFF6C63FF),
      marksObtained: 91,
      totalMarks: 100,
      examType: 'Midterm',
      date: DateTime.now().subtract(const Duration(days: 25)),
      semester: 'Fall 2024',
    ),
    GradeEntry(
      id: 'g4',
      subjectId: 's4',
      subjectName: 'Object-Oriented Programming',
      subjectColor: const Color(0xFFFF9F43),
      marksObtained: 88,
      totalMarks: 100,
      examType: 'Midterm',
      date: DateTime.now().subtract(const Duration(days: 22)),
      semester: 'Fall 2024',
    ),
    GradeEntry(
      id: 'g5',
      subjectId: 's1',
      subjectName: 'Data Structures & Algorithms',
      subjectColor: const Color(0xFF1F3C88),
      marksObtained: 18,
      totalMarks: 20,
      examType: 'Quiz',
      date: DateTime.now().subtract(const Duration(days: 10)),
      semester: 'Fall 2024',
    ),
    GradeEntry(
      id: 'g6',
      subjectId: 's5',
      subjectName: 'Technical Writing',
      subjectColor: const Color(0xFFFF6B6B),
      marksObtained: 95,
      totalMarks: 100,
      examType: 'Assignment',
      date: DateTime.now().subtract(const Duration(days: 5)),
      semester: 'Fall 2024',
    ),
    GradeEntry(
      id: 'g7',
      subjectId: 's6',
      subjectName: 'Computer Networks',
      subjectColor: const Color(0xFF26de81),
      marksObtained: 71,
      totalMarks: 100,
      examType: 'Midterm',
      date: DateTime.now().subtract(const Duration(days: 20)),
      semester: 'Fall 2024',
    ),
  ];

  static List<StudyGroup> groups = [
    StudyGroup(
      id: 'grp1',
      name: 'DSA Study Circle',
      subject: 'Data Structures & Algorithms',
      members: [
        GroupMember(id: 'm1', name: 'Ahmed', avatar: 'A'),
        GroupMember(id: 'm2', name: 'Sarah', avatar: 'S'),
        GroupMember(id: 'm3', name: 'John', avatar: 'J'),
        GroupMember(id: 'm4', name: 'Maria', avatar: 'M'),
        GroupMember(id: 'm5', name: 'You', avatar: 'Y'),
      ],
      lastActive: DateTime.now().subtract(const Duration(minutes: 12)),
      lastMessage: 'Has anyone solved the graph problem from Ch.9?',
      color: const Color(0xFF1F3C88),
      unreadCount: 3,
    ),
    StudyGroup(
      id: 'grp2',
      name: 'DBMS Project Team',
      subject: 'Database Management Systems',
      members: [
        GroupMember(id: 'm6', name: 'Priya', avatar: 'P'),
        GroupMember(id: 'm7', name: 'Ali', avatar: 'A'),
        GroupMember(id: 'm8', name: 'You', avatar: 'Y'),
      ],
      lastActive: DateTime.now().subtract(const Duration(hours: 2)),
      lastMessage: 'ER diagram draft uploaded! Review before Thursday.',
      color: const Color(0xFF6C63FF),
      unreadCount: 7,
    ),
    StudyGroup(
      id: 'grp3',
      name: 'Calculus Crew',
      subject: 'Calculus & Linear Algebra',
      members: [
        GroupMember(id: 'm9', name: 'Emily', avatar: 'E'),
        GroupMember(id: 'm10', name: 'Omar', avatar: 'O'),
        GroupMember(id: 'm11', name: 'You', avatar: 'Y'),
      ],
      lastActive: DateTime.now().subtract(const Duration(days: 1)),
      lastMessage: 'Meeting tomorrow at 3 PM in the library?',
      color: const Color(0xFF2EC4B6),
      unreadCount: 0,
    ),
  ];

  static List<ChatMessage> groupMessages = [
    ChatMessage(
      id: 'msg1',
      senderId: 'm1',
      senderName: 'Ahmed',
      content: 'Hey everyone! I\'ve uploaded the BST notes in the shared folder.',
      time: DateTime.now().subtract(const Duration(hours: 3, minutes: 20)),
      timestamp: DateTime.now().subtract(const Duration(hours: 3, minutes: 20)),
      isMe: false,
      groupId: 'grp1',
    ),
    ChatMessage(
      id: 'msg2',
      senderId: 'me',
      senderName: 'You',
      content: 'Thanks Ahmed! That\'s really helpful. Has anyone started the AVL tree section?',
      time: DateTime.now().subtract(const Duration(hours: 3, minutes: 10)),
      timestamp: DateTime.now().subtract(const Duration(hours: 3, minutes: 10)),
      isMe: true,
      groupId: 'grp1',
    ),
    ChatMessage(
      id: 'msg3',
      senderId: 'm2',
      senderName: 'Sarah',
      content:
          'I was working on it last night. The rotations are a bit tricky. Let me know if you need help.',
      time: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      timestamp: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      isMe: false,
      groupId: 'grp1',
    ),
    ChatMessage(
      id: 'msg4',
      senderId: 'm3',
      senderName: 'John',
      content: 'Can we meet tomorrow in the lab? I think face-to-face would help more.',
      time: DateTime.now().subtract(const Duration(hours: 2)),
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isMe: false,
      groupId: 'grp1',
    ),
    ChatMessage(
      id: 'msg5',
      senderId: 'me',
      senderName: 'You',
      content: 'Tomorrow works for me! 2 PM at CS Lab-3?',
      time: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
      timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
      isMe: true,
      groupId: 'grp1',
    ),
    ChatMessage(
      id: 'msg6',
      senderId: 'm1',
      senderName: 'Ahmed',
      content: '👍 Sounds good! I\'ll bring my notes on graph algorithms too.',
      time: DateTime.now().subtract(const Duration(minutes: 45)),
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      isMe: false,
      groupId: 'grp1',
    ),
    ChatMessage(
      id: 'msg7',
      senderId: 'm4',
      senderName: 'Maria',
      content: 'Has anyone solved the graph problem from Ch.9?',
      time: DateTime.now().subtract(const Duration(minutes: 12)),
      timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
      isMe: false,
      groupId: 'grp1',
    ),
  ];

  // alias
  static List<ChatMessage> get chatMessages => groupMessages;

  static List<Internship> internships = [
    Internship(
      id: 'i1',
      company: 'Google',
      role: 'Software Engineering Intern',
      location: 'Lahore, Pakistan',
      type: 'Hybrid',
      stipend: 'PKR 120,000/month',
      deadline: DateTime.now().add(const Duration(days: 15)),
      description:
          'Work on scalable systems and contribute to core Google products. You\'ll collaborate with senior engineers on real-world problems.',
      skills: ['Python', 'Data Structures', 'Algorithms', 'System Design'],
      logo: 'G',
      duration: '3 months',
    ),
    Internship(
      id: 'i2',
      company: 'Systems Ltd.',
      role: 'Full Stack Developer Intern',
      location: 'Lahore, Pakistan',
      type: 'On-site',
      stipend: 'PKR 60,000/month',
      deadline: DateTime.now().add(const Duration(days: 8)),
      description:
          'Develop and maintain enterprise-level web applications using React and Node.js. Be part of an agile team.',
      skills: ['React', 'Node.js', 'SQL', 'REST APIs'],
      logo: 'S',
      duration: '6 months',
    ),
    Internship(
      id: 'i3',
      company: 'Arbisoft',
      role: 'Machine Learning Intern',
      location: 'Remote',
      type: 'Remote',
      stipend: 'PKR 75,000/month',
      deadline: DateTime.now().add(const Duration(days: 20)),
      description:
          'Work with the AI/ML team to build and deploy machine learning models. Exciting projects in NLP and Computer Vision.',
      skills: ['Python', 'TensorFlow', 'Scikit-learn', 'NumPy'],
      logo: 'A',
      duration: '3 months',
    ),
    Internship(
      id: 'i4',
      company: 'Netsol Technologies',
      role: 'Database Engineer Intern',
      location: 'Lahore, Pakistan',
      type: 'On-site',
      stipend: 'PKR 50,000/month',
      deadline: DateTime.now().add(const Duration(days: 30)),
      description:
          'Join our database team to optimize queries, design schemas, and support enterprise data systems.',
      skills: ['SQL', 'Oracle DB', 'Data Modeling', 'PL/SQL'],
      logo: 'N',
      duration: '4 months',
    ),
  ];

  static List<Application> applications = [
    Application(
      id: 'app1',
      company: 'Google',
      role: 'Software Engineering Intern',
      status: 'interview',
      appliedDate: DateTime.now().subtract(const Duration(days: 12)),
      nextStep: 'Technical Interview on Apr 25',
      statusColor: const Color(0xFF6C63FF),
    ),
    Application(
      id: 'app2',
      company: 'Systems Ltd.',
      role: 'Full Stack Developer Intern',
      status: 'screening',
      appliedDate: DateTime.now().subtract(const Duration(days: 7)),
      nextStep: 'Resume Screening in progress',
      statusColor: const Color(0xFFFFC107),
    ),
    Application(
      id: 'app3',
      company: 'TechNova',
      role: 'Backend Developer Intern',
      status: 'rejected',
      appliedDate: DateTime.now().subtract(const Duration(days: 20)),
      nextStep: null,
      statusColor: const Color(0xFFDC3545),
    ),
    Application(
      id: 'app4',
      company: 'Contour Software',
      role: 'iOS Developer Intern',
      status: 'applied',
      appliedDate: DateTime.now().subtract(const Duration(days: 2)),
      nextStep: 'Awaiting response',
      statusColor: const Color(0xFF2EC4B6),
    ),
  ];

  static List<AppNotification> notifications = [
    AppNotification(
      id: 'n1',
      title: 'Assignment Due Tomorrow',
      body: 'Integration & Differentiation Quiz is due tomorrow at 11:59 PM.',
      time: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: false,
      type: 'assignment',
    ),
    AppNotification(
      id: 'n2',
      title: 'Grade Posted',
      body: 'Your DBMS Midterm result has been posted. You scored 91/100 (A+)!',
      time: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: false,
      type: 'grade',
    ),
    AppNotification(
      id: 'n3',
      title: 'New Group Message',
      body: 'DSA Study Circle: Maria sent a new message.',
      time: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
      type: 'group',
    ),
    AppNotification(
      id: 'n4',
      title: 'Study Reminder',
      body: 'Don\'t forget your 2-hour study session for Computer Networks tonight.',
      time: DateTime.now().subtract(const Duration(hours: 8)),
      isRead: true,
      type: 'reminder',
    ),
    AppNotification(
      id: 'n5',
      title: 'Low Attendance Warning',
      body: 'Your attendance in Computer Networks is 55%. Minimum required is 75%.',
      time: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      type: 'system',
    ),
    AppNotification(
      id: 'n6',
      title: 'Interview Scheduled',
      body: 'Google has scheduled your technical interview for April 25.',
      time: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      isRead: true,
      type: 'system',
    ),
  ];

  static List<StudyHabit> habits = [
    StudyHabit(
      id: 'h1',
      name: 'Morning Study (2 hrs)',
      icon: '📖',
      color: const Color(0xFF1F3C88),
      weeklyCompletion: [true, true, false, true, true, false, true],
    ),
    StudyHabit(
      id: 'h2',
      name: 'Revision & Notes',
      icon: '✏️',
      color: const Color(0xFF2EC4B6),
      weeklyCompletion: [true, true, true, false, true, true, false],
    ),
    StudyHabit(
      id: 'h3',
      name: 'Practice Problems',
      icon: '🧮',
      color: const Color(0xFFFF9F43),
      weeklyCompletion: [false, true, true, true, false, false, true],
    ),
    StudyHabit(
      id: 'h4',
      name: 'Reading Textbook',
      icon: '📚',
      color: const Color(0xFF6C63FF),
      weeklyCompletion: [true, false, true, true, true, false, false],
    ),
    StudyHabit(
      id: 'h5',
      name: 'Group Study',
      icon: '👥',
      color: const Color(0xFFFF6B6B),
      weeklyCompletion: [false, false, true, false, false, true, false],
    ),
  ];
}
