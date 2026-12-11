import 'package:flutter/material.dart';

void main() {
  runApp(const TechSudanApp());
}

const Color brand = Color(0xFF243B80);
const Color accent = Color(0xFF16A6A1);
const Color pageBg = Color(0xFFF4F6FA);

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
  final String title;
  final String company;
  final String location;
  final String type;
  final String description;
  final IconData icon;

  const JobItem({
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.description,
    required this.icon,
  });
}

class FeedPost {
  final String author;
  final String role;
  final String time;
  final String content;
  final String tag;
  int likes;
  bool liked;
  final List<String> comments;

  FeedPost({
    required this.author,
    required this.role,
    required this.time,
    required this.content,
    required this.tag,
    this.likes = 0,
    this.liked = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}

class JobApplication {
  final JobItem job;
  final String applicantName;
  final String contactInfo;

  const JobApplication({
    required this.job,
    required this.applicantName,
    required this.contactInfo,
  });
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

  final List<String> _jobTypes = const [
    'الكل',
    'دوام كامل',
    'تعاقد',
    'تدريب',
  ];

  final List<JobItem> _jobs = const [
    JobItem(
      title: 'مطور تطبيقات Flutter',
      company: 'Tech Sudan Digital',
      location: 'عن بُعد – السودان',
      type: 'دوام كامل',
      description:
          'نبحث عن مطور لديه معرفة بأساسيات Flutter وDart وبناء واجهات تطبيقات الموبايل.',
      icon: Icons.phone_android,
    ),
    JobItem(
      title: 'مهندس دعم فني وتقنية معلومات',
      company: 'Blue Nile Tech Solutions',
      location: 'الخرطوم / عن بُعد',
      type: 'دوام كامل',
      description:
          'متابعة أجهزة الحاسوب والشبكات وحل المشكلات التقنية وتقديم الدعم للمستخدمين.',
      icon: Icons.computer,
    ),
    JobItem(
      title: 'مصمم فيديو وموشن جرافيك',
      company: 'Sudan Media Hub',
      location: 'عن بُعد',
      type: 'تعاقد',
      description:
          'إنتاج محتوى مرئي وتصميم فيديوهات قصيرة وإعلانات لمنصات التواصل.',
      icon: Icons.video_camera_back_outlined,
    ),
    JobItem(
      title: 'متدرب شبكات',
      company: 'Sudan Network Academy',
      location: 'مدني',
      type: 'تدريب',
      description:
          'فرصة تدريبية للمبتدئين في أساسيات الشبكات وتهيئة أجهزة الاتصال.',
      icon: Icons.router_outlined,
    ),
  ];

  late final List<FeedPost> _posts = [
    FeedPost(
      author: 'فريق Tech Sudan',
      role: 'إدارة المنصة',
      time: 'منذ ساعتين',
      content:
          'مرحباً بكم في Tech Sudan 👋\nمساحة تجمع المهتمين بالتقنية في السودان: تعلّم، شارك خبرتك، وابحث عن فرصتك المهنية.',
      tag: 'مجتمع التقنية',
      likes: 24,
      comments: ['بالتوفيق إن شاء الله ❤️'],
    ),
    FeedPost(
      author: 'أحمد محمد',
      role: 'طالب تقنية معلومات',
      time: 'منذ 5 ساعات',
      content:
          'نصيحة للمبتدئين: لا تحاول تتعلم كل لغات البرمجة في وقت واحد. اختار مسار واحد، وطبّق كل يوم ولو لمدة نصف ساعة.',
      tag: 'نصائح تقنية',
      likes: 12,
      comments: ['كلام جميل، شكراً على النصيحة'],
    ),
    FeedPost(
      author: 'سارة عبد الله',
      role: 'Flutter Developer',
      time: 'أمس',
      content:
          'أنهيت اليوم أول واجهة تطبيق باستخدام Flutter. البداية بسيطة، لكن الاستمرار هو الفرق الحقيقي. 🚀',
      tag: 'إنجاز',
      likes: 37,
    ),
  ];

  final List<JobApplication> _applications = [];

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _addPost(String content) {
    if (content.trim().isEmpty) return;
    setState(() {
      _posts.insert(
        0,
        FeedPost(
          author: 'مصعب علي',
          role: 'عضو في Tech Sudan',
          time: 'الآن',
          content: content.trim(),
          tag: 'منشور جديد',
        ),
      );
      _selectedIndex = 0;
    });
    _showSnack('تم نشر منشورك بنجاح');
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
                onPressed: () {
                  _addPost(controller.text);
                  Navigator.pop(sheetContext);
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

  void _toggleLike(FeedPost post) {
    setState(() {
      post.liked = !post.liked;
      post.likes += post.liked ? 1 : -1;
    });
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
                          onPressed: () {
                            if (controller.text.trim().isEmpty) return;
                            setState(() {
                              post.comments.add(controller.text.trim());
                            });
                            setSheetState(() {});
                            controller.clear();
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
    final nameController = TextEditingController(text: 'مصعب علي');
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
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    setState(() {
                      _applications.insert(
                        0,
                        JobApplication(
                          job: job,
                          applicantName: nameController.text.trim(),
                          contactInfo: contactController.text.trim(),
                        ),
                      );
                    });
                    Navigator.pop(sheetContext);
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

  Widget _buildFeedTab() {
    return ListView.builder(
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

    return ListView(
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
    );
  }

  Widget _buildProfileTab() {
    final myPostsCount =
        _posts.where((post) => post.author == 'مصعب علي').length;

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
                const Text(
                  'مصعب علي',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'عضو في مجتمع Tech Sudan',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 16),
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
                  '${app.applicantName} -> ${app.job.title}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${app.job.company} • ${app.contactInfo}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() => _applications.removeAt(index));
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

