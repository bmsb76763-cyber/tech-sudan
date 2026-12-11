import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://hpbjwafirdzqbjjanewsp.supabase.co';
const String supabasePublishableKey =
    'sb_publishable_2IE0LfYCVS2IyR55BVBx1w_2rXYmbWR';

const Color brand = Color(0xFF243B80);
const Color accent = Color(0xFF16A6A1);
const Color pageBg = Color(0xFFF4F6FA);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabasePublishableKey,
  );
  runApp(const TechSudanApp());
}

SupabaseClient get supabase => Supabase.instance.client;

class TechSudanApp extends StatelessWidget {
  const TechSudanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tech Sudan',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          primary: brand,
          secondary: accent,
        ),
        scaffoldBackgroundColor: pageBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: brand,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: pageBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: accent, width: 1.5),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainShell(),
      ),
    );
  }
}

class JobItem {
  final String id;
  final String title;
  final String company;
  final String location;
  final String type;
  final String description;
  final IconData icon;

  const JobItem({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.description,
    required this.icon,
  });

  factory JobItem.fromMap(Map<String, dynamic> map) {
    final typeStr = (map['type'] ?? map['job_type'] ?? 'دوام كامل').toString();
    IconData iconData = Icons.work_outline;
    if (typeStr.contains('Flutter') || (map['title'] ?? '').toString().contains('Flutter')) {
      iconData = Icons.phone_android;
    } else if ((map['title'] ?? '').toString().contains('دعم') ||
        (map['title'] ?? '').toString().contains('تقنية')) {
      iconData = Icons.computer;
    } else if ((map['title'] ?? '').toString().contains('فيديو') ||
        (map['title'] ?? '').toString().contains('تصميم')) {
      iconData = Icons.video_camera_back_outlined;
    } else if ((map['title'] ?? '').toString().contains('شبكات')) {
      iconData = Icons.router_outlined;
    }

    return JobItem(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? 'وظيفة تقنية').toString(),
      company: (map['company'] ?? 'شركة تقنية').toString(),
      location: (map['location'] ?? 'السودان').toString(),
      type: typeStr,
      description: (map['description'] ?? '').toString(),
      icon: iconData,
    );
  }
}

class FeedPost {
  final String id;
  final String author;
  final String role;
  final String time;
  final String content;
  final String tag;
  int likes;
  bool liked;
  final List<String> comments;

  FeedPost({
    required this.id,
    required this.author,
    required this.role,
    required this.time,
    required this.content,
    required this.tag,
    this.likes = 0,
    this.liked = false,
    List<String>? comments,
  }) : comments = comments ?? [];

  factory FeedPost.fromMap(
    Map<String, dynamic> map, {
    List<String> initialComments = const [],
  }) {
    final rawLikes = map['likes'] ?? map['likes_count'] ?? 0;
    final parsedLikes = rawLikes is int
        ? rawLikes
        : int.tryParse(rawLikes.toString()) ?? 0;

    return FeedPost(
      id: (map['id'] ?? '').toString(),
      author: (map['author'] ?? map['author_name'] ?? 'عضو Tech Sudan').toString(),
      role: (map['role'] ?? map['author_role'] ?? 'عضو في Tech Sudan').toString(),
      time: (map['time'] ?? _formatTime(map['created_at'])).toString(),
      content: (map['content'] ?? map['body'] ?? '').toString(),
      tag: (map['tag'] ?? 'مجتمع التقنية').toString(),
      likes: parsedLikes,
      liked: false,
      comments: List<String>.from(initialComments),
    );
  }

  static String _formatTime(dynamic createdAt) {
    if (createdAt == null) return 'الآن';
    final dt = DateTime.tryParse(createdAt.toString());
    if (dt == null) return 'مؤخراً';
    final diff = DateTime.now().toUtc().difference(dt.toUtc());
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return 'منذ ${diff.inDays} يوم';
  }
}

class JobApplication {
  final String? id;
  final String jobId;
  final String jobTitle;
  final String company;
  final String applicantName;
  final String contactInfo;

  const JobApplication({
    this.id,
    required this.jobId,
    required this.jobTitle,
    required this.company,
    required this.applicantName,
    required this.contactInfo,
  });

  factory JobApplication.fromMap(
    Map<String, dynamic> map, {
    Map<String, JobItem> jobsById = const {},
  }) {
    final jId = (map['job_id'] ?? '').toString();
    final matchedJob = jobsById[jId];
    return JobApplication(
      id: map['id']?.toString(),
      jobId: jId,
      jobTitle: (map['job_title'] ?? matchedJob?.title ?? 'وظيفة تقنية').toString(),
      company: (map['company'] ?? matchedJob?.company ?? 'Tech Sudan').toString(),
      applicantName: (map['applicant_name'] ?? map['name'] ?? 'عضو').toString(),
      contactInfo: (map['contact_info'] ?? map['contact'] ?? '').toString(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  String _selectedJobType = 'الكل';
  String _searchQuery = '';
  bool _isLoading = true;
  String _currentUserName = 'مصعب علي';
  String _currentUserRole = 'عضو في Tech Sudan';
  String? _currentUserId;

  final List<String> _jobTypes = const [
    'الكل',
    'دوام كامل',
    'تعاقد',
    'تدريب',
  ];

  List<JobItem> _jobs = [];
  List<FeedPost> _posts = [];
  List<JobApplication> _applications = [];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  String _hashPassword(String raw) {
    return sha256.convert(utf8.encode(raw.trim())).toString();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString('user_name');
      final savedRole = prefs.getString('user_role');
      final savedId = prefs.getString('user_id');
      if (savedName != null && savedName.trim().isNotEmpty) {
        _currentUserName = savedName.trim();
      }
      if (savedRole != null && savedRole.trim().isNotEmpty) {
        _currentUserRole = savedRole.trim();
      }
      if (savedId != null && savedId.trim().isNotEmpty) {
        _currentUserId = savedId.trim();
      }

      await Future.wait([
        _fetchJobs(),
        _fetchPostsWithComments(),
        _fetchApplications(),
      ]);
    } catch (e) {
      _showSnack('تعذر مزامنة بعض البيانات من الخادم');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchJobs() async {
    try {
      final res = await supabase.from('jobs').select().order('created_at', ascending: false);
      final list = (res as List)
          .map((e) => JobItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (mounted) {
        setState(() => _jobs = list);
      }
    } catch (_) {
      // في حال عدم وجود صفوف أو اختلاف ترتيب الأعمدة نُبقي القائمة الحالية
    }
  }

  Future<void> _fetchPostsWithComments() async {
    try {
      final postsRes =
          await supabase.from('posts').select().order('created_at', ascending: false);

      Map<String, List<String>> commentsByPost = {};
      try {
        final commentsRes = await supabase
            .from('comments')
            .select()
            .order('created_at', ascending: true);
        for (final row in (commentsRes as List)) {
          final map = Map<String, dynamic>.from(row as Map);
          final pId = (map['post_id'] ?? '').toString();
          final text = (map['content'] ?? map['comment'] ?? map['text'] ?? '').toString();
          if (pId.isNotEmpty && text.isNotEmpty) {
            commentsByPost.putIfAbsent(pId, () => []).add(text);
          }
        }
      } catch (_) {}

      final parsedPosts = (postsRes as List).map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        final pId = (map['id'] ?? '').toString();
        return FeedPost.fromMap(
          map,
          initialComments: commentsByPost[pId] ?? const [],
        );
      }).toList();

      if (mounted) {
        setState(() => _posts = parsedPosts);
      }
    } catch (_) {}
  }

  Future<void> _fetchApplications() async {
    try {
      final res = await supabase
          .from('applications')
          .select()
          .order('created_at', ascending: false);
      final jobsMap = {for (final j in _jobs) j.id: j};
      final list = (res as List)
          .map((e) => JobApplication.fromMap(
                Map<String, dynamic>.from(e as Map),
                jobsById: jobsMap,
              ))
          .toList();
      if (mounted) {
        setState(() => _applications = list);
      }
    } catch (_) {}
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _addPost(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    try {
      final payload = <String, dynamic>{
        'author': _currentUserName,
        'role': _currentUserRole,
        'content': trimmed,
        'tag': 'منشور جديد',
        'likes': 0,
      };
      if (_currentUserId != null) {
        payload['user_id'] = _currentUserId;
      }

      final inserted = await supabase
          .from('posts')
          .insert(payload)
          .select()
          .maybeSingle();

      final newPost = inserted != null
          ? FeedPost.fromMap(Map<String, dynamic>.from(inserted))
          : FeedPost(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              author: _currentUserName,
              role: _currentUserRole,
              time: 'الآن',
              content: trimmed,
              tag: 'منشور جديد',
            );

      setState(() {
        _posts.insert(0, newPost);
        _selectedIndex = 0;
      });
      _showSnack('تم نشر منشورك بنجاح');
    } catch (e) {
      setState(() {
        _posts.insert(
          0,
          FeedPost(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            author: _currentUserName,
            role: _currentUserRole,
            time: 'الآن',
            content: trimmed,
            tag: 'منشور جديد',
          ),
        );
        _selectedIndex = 0;
      });
      _showSnack('تمت الإضافة محلياً؛ تحقق من صلاحيات جدول posts');
    }
  }

  void _openCreatePost() {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 22,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 22,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'إنشاء منشور',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLines: 5,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'شارك فكرة أو سؤالاً أو إنجازاً تقنياً...',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  final text = controller.text;
                  Navigator.pop(sheetContext);
                  await _addPost(text);
                },
                icon: const Icon(Icons.send),
                label: const Text('نشر'),
                style: FilledButton.styleFrom(
                  backgroundColor: brand,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(controller.dispose);
  }

  Future<void> _toggleLike(FeedPost post) async {
    final nextLiked = !post.liked;
    final nextLikes = (post.likes + (nextLiked ? 1 : -1)).clamp(0, 999999);

    setState(() {
      post.liked = nextLiked;
      post.likes = nextLikes;
    });

    if (post.id.isNotEmpty) {
      try {
        await supabase
            .from('posts')
            .update({'likes': nextLikes})
            .eq('id', post.id);
      } catch (_) {}
    }
  }

  void _openComments(FeedPost post) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 18,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.55,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'التعليقات',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: post.comments.isEmpty
                          ? const Center(
                              child: Text('لا توجد تعليقات بعد.'),
                            )
                          : ListView.builder(
                              itemCount: post.comments.length,
                              itemBuilder: (context, index) => ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFE7ECFA),
                                  child: Icon(
                                    Icons.person,
                                    color: brand,
                                  ),
                                ),
                                title: Text(post.comments[index]),
                              ),
                            ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              hintText: 'اكتب تعليقك...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () async {
                            final commentText = controller.text.trim();
                            if (commentText.isEmpty) return;
                            controller.clear();

                            setState(() {
                              post.comments.add(commentText);
                            });
                            setSheetState(() {});

                            if (post.id.isNotEmpty) {
                              try {
                                await supabase.from('comments').insert({
                                  'post_id': post.id,
                                  'author': _currentUserName,
                                  'content': commentText,
                                });
                              } catch (_) {}
                            }
                          },
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(controller.dispose);
  }

  void _openJobApplySheet(JobItem job) {
    final nameController = TextEditingController(text: _currentUserName);
    final contactController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 22,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 22,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  job.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: brand,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${job.company} • ${job.location} • ${job.type}',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 12),
                Text(
                  job.description,
                  style: const TextStyle(height: 1.5),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال الاسم';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: contactController,
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف أو البريد الإلكتروني',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال وسيلة تواصل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final applicantName = nameController.text.trim();
                    final contactInfo = contactController.text.trim();
                    Navigator.pop(sheetContext);

                    String? insertedId;
                    try {
                      final payload = <String, dynamic>{
                        'job_title': job.title,
                        'company': job.company,
                        'applicant_name': applicantName,
                        'contact_info': contactInfo,
                      };
                      if (job.id.isNotEmpty) {
                        payload['job_id'] = job.id;
                      }
                      if (_currentUserId != null) {
                        payload['user_id'] = _currentUserId;
                      }

                      final row = await supabase
                          .from('applications')
                          .insert(payload)
                          .select('id')
                          .maybeSingle();
                      insertedId = row?['id']?.toString();
                    } catch (_) {}

                    setState(() {
                      _applications.insert(
                        0,
                        JobApplication(
                          id: insertedId,
                          jobId: job.id,
                          jobTitle: job.title,
                          company: job.company,
                          applicantName: applicantName,
                          contactInfo: contactInfo,
                        ),
                      );
                    });
                    _showSnack('تم إرسال طلب التقديم على ${job.title}');
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('إرسال الطلب'),
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openProfileEditSheet() {
    final nameCtrl = TextEditingController(text: _currentUserName);
    final roleCtrl = TextEditingController(text: _currentUserRole);
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 22,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 22,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تحديث بيانات الحساب',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'الاسم'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: roleCtrl,
                decoration: const InputDecoration(labelText: 'الدور أو التخصص'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'البريد الإلكتروني (اختياري)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'كلمة المرور (اختياري)'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final newName = nameCtrl.text.trim().isEmpty
                      ? _currentUserName
                      : nameCtrl.text.trim();
                  final newRole = roleCtrl.text.trim().isEmpty
                      ? _currentUserRole
                      : roleCtrl.text.trim();

                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('user_name', newName);
                  await prefs.setString('user_role', newRole);

                  try {
                    final userPayload = <String, dynamic>{
                      'full_name': newName,
                      'role': newRole,
                    };
                    if (emailCtrl.text.trim().isNotEmpty) {
                      userPayload['email'] = emailCtrl.text.trim();
                    }
                    if (passCtrl.text.trim().isNotEmpty) {
                      userPayload['password_hash'] = _hashPassword(passCtrl.text);
                    }

                    if (_currentUserId != null) {
                      await supabase
                          .from('app_users')
                          .update(userPayload)
                          .eq('id', _currentUserId!);
                    } else if (emailCtrl.text.trim().isNotEmpty) {
                      final inserted = await supabase
                          .from('app_users')
                          .insert(userPayload)
                          .select('id')
                          .maybeSingle();
                      if (inserted?['id'] != null) {
                        _currentUserId = inserted!['id'].toString();
                        await prefs.setString('user_id', _currentUserId!);
                      }
                    }
                  } catch (_) {}

                  if (mounted) {
                    setState(() {
                      _currentUserName = newName;
                      _currentUserRole = newRole;
                    });
                    Navigator.pop(sheetContext);
                    _showSnack('تم حفظ بيانات الحساب');
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: brand,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedTab() {
    if (_isLoading && _posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _fetchPostsWithComments,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          return Card(
            elevation: 0,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFFE7ECFA),
                        child: Icon(Icons.person, color: brand),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.author,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${post.role} • ${post.time}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5F6F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          post.tag,
                          style: const TextStyle(
                            fontSize: 12,
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    post.content,
                    style: const TextStyle(height: 1.5),
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => _toggleLike(post),
                        icon: Icon(
                          post.liked ? Icons.favorite : Icons.favorite_border,
                          color: post.liked ? Colors.red : brand,
                        ),
                        label: Text('${post.likes}'),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => _openComments(post),
                        icon: const Icon(Icons.chat_bubble_outline, color: brand),
                        label: Text('${post.comments.length}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJobsTab() {
    final filteredJobs = _jobs.where((job) {
      final matchesType =
          _selectedJobType == 'الكل' || job.type == _selectedJobType;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          job.title.toLowerCase().contains(query) ||
          job.company.toLowerCase().contains(query) ||
          job.location.toLowerCase().contains(query);
      return matchesType && matchesQuery;
    }).toList();

    return RefreshIndicator(
      onRefresh: _fetchJobs,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: const InputDecoration(
              hintText: 'ابحث عن وظيفة أو شركة أو مدينة...',
              prefixIcon: Icon(Icons.search),
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _jobTypes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final type = _jobTypes[index];
                final selected = type == _selectedJobType;
                return ChoiceChip(
                  label: Text(type),
                  selected: selected,
                  selectedColor: brand,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _selectedJobType = type),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (filteredJobs.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: Text('لا توجد وظائف مطابقة للبحث الحالي.'),
              ),
            )
          else
            ...filteredJobs.map(
              (job) => Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFE7ECFA),
                            child: Icon(job.icon, color: brand),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${job.company} • ${job.location}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () => _openJobApplySheet(job),
                            child: const Text('تقديم'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        job.description,
                        style: const TextStyle(height: 1.4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'النوع: ${job.type}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    final myPostsCount =
        _posts.where((post) => post.author == _currentUserName).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: Color(0xFFE7ECFA),
                  child: Icon(Icons.person, size: 36, color: brand),
                ),
                const SizedBox(height: 10),
                Text(
                  _currentUserName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  _currentUserRole,
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _openProfileEditSheet,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('تعديل الحساب'),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatBox(label: 'منشوراتي', value: '$myPostsCount'),
                    _StatBox(
                      label: 'طلبات التقديم',
                      value: '${_applications.length}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'طلبات التقديم المرسلة',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (_applications.isEmpty)
          const Card(
            elevation: 0,
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text('لم تقم بإرسال أي طلب تقديم بعد.'),
              ),
            ),
          )
        else
          ...List.generate(_applications.length, (index) {
            final app = _applications[index];
            return Card(
              elevation: 0,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const Icon(Icons.work_outline, color: accent),
                title: Text(
                  '${app.applicantName} -> ${app.jobTitle}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${app.company} • ${app.contactInfo}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final removed = _applications[index];
                    setState(() => _applications.removeAt(index));
                    if (removed.id != null && removed.id!.isNotEmpty) {
                      try {
                        await supabase
                            .from('applications')
                            .delete()
                            .eq('id', removed.id!);
                      } catch (_) {}
                    }
                    _showSnack('تم حذف طلب التقديم');
                  },
                ),
              ),
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildFeedTab(),
      _buildJobsTab(),
      _buildProfileTab(),
    ];

    final titles = [
      'Tech Sudan',
      'الوظائف التقنية',
      'حسابي',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _initData,
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _openCreatePost,
              backgroundColor: brand,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: 'المجتمع',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'الوظائف',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: brand,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }
}
