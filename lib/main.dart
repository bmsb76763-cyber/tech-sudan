import 'package:flutter/material.dart';

void main() {
  runApp(const TechSudanApp());
}

class TechSudanApp extends StatelessWidget {
  const TechSudanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tech Sudan',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D47A1)),
        useMaterial3: true,
      ),
      home: const JobsHomePage(),
    );
  }
}

class JobItem {
  final String title;
  final String company;
  final String location;
  final String type;

  const JobItem({
    required this.title,
    required this.company,
    required this.location,
    required this.type,
  });
}

class JobsHomePage extends StatefulWidget {
  const JobsHomePage({super.key});

  @override
  State<JobsHomePage> createState() => _JobsHomePageState();
}

class _JobsHomePageState extends State<JobsHomePage> {
  final List<JobItem> _jobs = const [
    JobItem(
      title: 'Flutter Mobile Developer',
      company: 'Tech Sudan Digital',
      location: 'Sudan (Remote / Hybrid)',
      type: 'Full-time',
    ),
    JobItem(
      title: 'IT Support & Systems Engineer',
      company: 'Blue Nile Tech Solutions',
      location: 'Khartoum / Remote',
      type: 'Full-time',
    ),
    JobItem(
      title: 'Video & Motion Designer',
      company: 'Sudan Media Hub',
      location: 'Remote',
      type: 'Contract',
    ),
  ];

  final List<String> _submittedApplications = [];

  void _openApplySheet(JobItem job) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final notesController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Apply: ${job.title}',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text('${job.company} • ${job.location}'),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email or Phone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Portfolio / Experience Notes',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final applicant = nameController.text.trim().isEmpty
                      ? 'Applicant'
                      : nameController.text.trim();
                  setState(() {
                    _submittedApplications.insert(
                      0,
                      '$applicant -> ${job.title} (${job.company})',
                    );
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Application sent for ${job.title}'),
                    ),
                  );
                },
                child: const Text('Submit Application'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tech Sudan IT Jobs'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ..._jobs.map(
            (job) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(job.title),
                subtitle: Text('${job.company} • ${job.location} • ${job.type}'),
                trailing: FilledButton.tonal(
                  onPressed: () => _openApplySheet(job),
                  child: const Text('Apply'),
                ),
              ),
            ),
          ),
          if (_submittedApplications.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Submitted Applications (${_submittedApplications.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            ..._submittedApplications.map(
              (item) => Card(
                child: ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(item),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
