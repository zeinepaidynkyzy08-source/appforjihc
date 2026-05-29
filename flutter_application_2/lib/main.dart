import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';

const studentName = 'Zejnep Ajdynkyzy';
const studentId = 'Jihc-2026-001';
const accentColor = Color(0xFFE63946);
const googleWebClientId =
    '797652638404-6moab9avtb3p7rfgtg6ukf3i0t8358hg.apps.googleusercontent.com';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const LinguaLeagueApp());
}

class LinguaLeagueApp extends StatelessWidget {
  const LinguaLeagueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lingua League',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentColor,
          primary: accentColor,
          secondary: const Color(0xFFFFC857),
          tertiary: const Color(0xFF4F46E5),
          surface: const Color(0xFFF7FAF7),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7FAF7),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Color(0xFFF7FAF7),
          foregroundColor: Color(0xFF1F2937),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        if (snapshot.hasData) {
          return const AppShell();
        }
        return const OnboardingScreen();
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int index = 0;

  final slides = const [
    _OnboardingSlide(
      icon: Icons.school,
      title: 'Learn like a game',
      text: 'Complete quick lessons, earn XP, and keep your streak alive.',
    ),
    _OnboardingSlide(
      icon: Icons.emoji_events,
      title: 'Climb the ranking',
      text: 'Every finished task moves you up the live leaderboard.',
    ),
    _OnboardingSlide(
      icon: Icons.groups,
      title: 'Win as a team',
      text: 'Teams collect points together and compete in weekly challenges.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _openLogin(context),
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  onPageChanged: (value) => setState(() => index = value),
                  itemCount: slides.length,
                  itemBuilder: (context, i) => slides[i],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    width: i == index ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == index ? accentColor : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  if (index == slides.length - 1) {
                    _openLogin(context);
                  } else {
                    controller.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: Text(
                  index == slides.length - 1 ? 'Start learning' : 'Next',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 128,
          height: 128,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: accentColor, size: 68),
        ),
        const SizedBox(height: 32),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
        ),
      ],
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;
  String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lingua League')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.workspace_premium,
                  size: 72,
                  color: accentColor,
                ),
                const SizedBox(height: 18),
                Text(
                  'Login',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                if (error != null) ErrorBanner(message: error!),
                const SizedBox(height: 16),
                loading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton.icon(
                        onPressed: signIn,
                        icon: const Icon(Icons.login),
                        label: const Text('Sign in'),
                      ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: loading ? null : googleSignIn,
                  icon: const Icon(Icons.g_mobiledata),
                  label: const Text('Continue with Google'),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                  child: const Text('Create account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> signIn() async {
    await runAuthAction(() async {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
      await ensureUserProfile();
      if (!mounted) return;
      openApp(context);
    });
  }

  Future<void> googleSignIn() async {
    await runAuthAction(() async {
      final account = await GoogleSignIn(
        serverClientId: googleWebClientId,
      ).signIn();
      if (account == null) return;
      final auth = await account.authentication;
      if (auth.idToken == null) {
        throw FirebaseAuthException(
          code: 'missing-google-id-token',
          message:
              'Google Sign-In did not return an ID token. Check the OAuth client and SHA fingerprints in Firebase Console.',
        );
      }
      final credential = GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      await ensureUserProfile();
      if (!mounted) return;
      openApp(context);
    });
  }

  Future<void> runAuthAction(Future<void> Function() action) async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      setState(() => error = authMessage(e));
    } on PlatformException catch (e) {
      setState(() => error = platformAuthMessage(e));
    } catch (e) {
      setState(() => error = 'Something went wrong: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  String team = 'Crimson Coders';
  bool loading = false;
  String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: team,
              decoration: const InputDecoration(
                labelText: 'Team',
                prefixIcon: Icon(Icons.groups_2_outlined),
              ),
              items: defaultTeams
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => team = value ?? team),
            ),
            if (error != null) ErrorBanner(message: error!),
            const SizedBox(height: 16),
            loading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: register,
                    icon: const Icon(Icons.person_add_alt),
                    label: const Text('Create account'),
                  ),
          ],
        ),
      ),
    );
  }

  Future<void> register() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.text.trim(),
            password: password.text.trim(),
          );
      await credential.user?.updateDisplayName(name.text.trim());
      await ensureUserProfile(team: team, displayName: name.text.trim());
      if (mounted) openApp(context);
    } on FirebaseAuthException catch (e) {
      setState(() => error = authMessage(e));
    } catch (e) {
      setState(() => error = 'Could not create account: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  final pages = const [
    DashboardScreen(),
    LessonsScreen(),
    TeamsScreen(),
    LeaderboardScreen(),
    ProfileScreen(),
    MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Teams',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            label: 'Rank',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
          NavigationDestination(icon: Icon(Icons.apps), label: 'More'),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return AppScaffold(
      title: 'Home',
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: users.doc(uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorState(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) return const LoadingState();
          final data = snapshot.data!.data() ?? {};
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              HeroPanel(
                title: 'Ready for today?',
                subtitle: 'Finish lessons, earn XP, and protect your streak.',
                icon: Icons.local_fire_department,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  StatCard(
                    label: 'XP',
                    value: '${data['xp'] ?? 0}',
                    icon: Icons.bolt,
                  ),
                  StatCard(
                    label: 'Streak',
                    value: '${data['streak'] ?? 0} days',
                    icon: Icons.whatshot,
                  ),
                  StatCard(
                    label: 'Team',
                    value: '${data['team'] ?? 'No team'}',
                    icon: Icons.groups,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SectionTitle(
                title: 'Live tasks',
                action: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TaskEditorScreen()),
                  ),
                  child: const Text('Add'),
                ),
              ),
              TaskStream(limit: 4),
            ],
          );
        },
      ),
    );
  }
}

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Tasks',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const TaskEditorScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Task'),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          HeroPanel(
            title: 'Main CRUD entity',
            subtitle:
                'Create, read, update, and delete learning tasks in Firestore.',
            icon: Icons.task_alt,
          ),
          SizedBox(height: 12),
          TaskStream(),
        ],
      ),
    );
  }
}

class TaskStream extends StatelessWidget {
  const TaskStream({super.key, this.limit});

  final int? limit;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    Query<Map<String, dynamic>> query = tasks.where('ownerId', isEqualTo: uid);
    if (limit != null) {
      query = query.limit(limit!);
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorState(message: snapshot.error.toString());
        }
        if (!snapshot.hasData) return const LoadingState();
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const EmptyState(
            icon: Icons.auto_stories_outlined,
            message: 'No tasks yet. Add your first lesson challenge.',
          );
        }
        return Column(
          children: docs
              .map((doc) => TaskCard(task: TaskItem.fromDoc(doc)))
              .toList(),
        );
      },
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: task.done ? accentColor : const Color(0xFFE5E7EB),
          foregroundColor: task.done ? Colors.white : Colors.black54,
          child: Icon(task.done ? Icons.check : Icons.play_arrow),
        ),
        title: Text(
          task.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${task.subject} - ${task.xp} XP'),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'edit') {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => TaskEditorScreen(task: task)),
              );
            }
            if (value == 'done') await completeTask(task);
            if (value == 'delete') await tasks.doc(task.id).delete();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Update')),
            PopupMenuItem(
              value: 'done',
              child: Text(task.done ? 'Completed' : 'Complete for XP'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  Future<void> completeTask(TaskItem task) async {
    if (task.done) return;
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final batch = FirebaseFirestore.instance.batch();
    batch.update(tasks.doc(task.id), {
      'done': true,
      'completedAt': FieldValue.serverTimestamp(),
    });
    batch.set(users.doc(uid), {
      'xp': FieldValue.increment(task.xp),
      'streak': FieldValue.increment(1),
      'lastActiveAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();
  }
}

class TaskEditorScreen extends StatefulWidget {
  const TaskEditorScreen({super.key, this.task});

  final TaskItem? task;

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  late final TextEditingController title;
  late final TextEditingController subject;
  late final TextEditingController xp;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.task?.title ?? '');
    subject = TextEditingController(text: widget.task?.subject ?? 'English');
    xp = TextEditingController(text: '${widget.task?.xp ?? 20}');
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.task != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Update task' : 'Create task')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(
              labelText: 'Task title',
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: subject,
            decoration: const InputDecoration(
              labelText: 'Subject',
              prefixIcon: Icon(Icons.menu_book_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: xp,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'XP reward',
              prefixIcon: Icon(Icons.bolt),
            ),
          ),
          if (error != null) ErrorBanner(message: error!),
          const SizedBox(height: 16),
          saving
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton.icon(
                  onPressed: save,
                  icon: Icon(editing ? Icons.save : Icons.add),
                  label: Text(editing ? 'Save changes' : 'Create task'),
                ),
        ],
      ),
    );
  }

  Future<void> save() async {
    if (title.text.trim().isEmpty) {
      setState(() => error = 'Task title is required.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final parsedXp = int.tryParse(xp.text.trim()) ?? 20;
      final data = {
        'title': title.text.trim(),
        'subject': subject.text.trim(),
        'xp': parsedXp,
        'ownerId': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (widget.task == null) {
        await tasks.add({
          ...data,
          'done': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await tasks.doc(widget.task!.id).update(data);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => error = 'Could not save task: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Teams',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const HeroPanel(
            title: 'Team league',
            subtitle:
                'Students compete together. Team points come from member XP.',
            icon: Icons.groups_3,
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: users.orderBy('xp', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return ErrorState(message: snapshot.error.toString());
              }
              if (!snapshot.hasData) return const LoadingState();
              final totals = <String, int>{
                for (final team in defaultTeams) team: 0,
              };
              for (final doc in snapshot.data!.docs) {
                final data = doc.data();
                final team = data['team'] as String? ?? 'Crimson Coders';
                totals[team] =
                    (totals[team] ?? 0) + (data['xp'] as num? ?? 0).toInt();
              }
              return Column(
                children: totals.entries
                    .map(
                      (entry) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(Icons.shield, color: accentColor),
                          title: Text(entry.key),
                          subtitle: const Text('Total team XP'),
                          trailing: Text(
                            '${entry.value}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Leaderboard',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: users.orderBy('xp', descending: true).limit(30).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorState(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) return const LoadingState();
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const EmptyState(
              icon: Icons.leaderboard_outlined,
              message: 'No ranked students yet.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(data['displayName'] as String? ?? 'Student'),
                  subtitle: Text(data['team'] as String? ?? 'No team'),
                  trailing: Text('${data['xp'] ?? 0} XP'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool uploading = false;
  String? error;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return AppScaffold(
      title: 'Profile',
      actions: [
        IconButton(
          tooltip: 'Logout',
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) openLogin(context);
          },
          icon: const Icon(Icons.logout),
        ),
      ],
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: users.doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorState(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) return const LoadingState();
          final data = snapshot.data!.data() ?? {};
          final photoUrl = data['photoUrl'] as String?;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: accentColor.withValues(alpha: 0.15),
                        backgroundImage: photoUrl == null
                            ? null
                            : NetworkImage(photoUrl),
                        child: photoUrl == null
                            ? const Icon(
                                Icons.person,
                                color: accentColor,
                                size: 48,
                              )
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        data['displayName'] as String? ??
                            user.email ??
                            'Student',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(user.uid, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      if (uploading) const CircularProgressIndicator(),
                      if (error != null) ErrorBanner(message: error!),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: uploading
                                ? null
                                : () => uploadImage(ImageSource.camera),
                            icon: const Icon(Icons.photo_camera),
                            label: const Text('Camera'),
                          ),
                          OutlinedButton.icon(
                            onPressed: uploading
                                ? null
                                : () => uploadImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Gallery'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const IdentityBlock(),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.palette, color: accentColor),
                  title: const Text('Assigned accent color'),
                  subtitle: const Text('#E63946 theme from TODO project'),
                  trailing: Container(
                    width: 28,
                    height: 28,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> uploadImage(ImageSource source) async {
    setState(() {
      uploading = true;
      error = null;
    });
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked == null) return;
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final ref = FirebaseStorage.instance.ref('users/$uid/profile.jpg');
      await ref.putFile(File(picked.path));
      final url = await ref.getDownloadURL();
      await users.doc(uid).set({'photoUrl': url}, SetOptions(merge: true));
    } catch (e) {
      setState(() => error = 'Upload failed: $e');
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'More',
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: moreScreens.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final screen = moreScreens[index];
          return Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(screen.icon, color: accentColor),
              title: Text(screen.title),
              subtitle: Text(screen.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => InfoScreen(screen: screen)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.screen});

  final DemoScreen screen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(screen.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HeroPanel(
            title: screen.title,
            subtitle: screen.subtitle,
            icon: screen.icon,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                screen.body,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class IdentityBlock extends StatelessWidget {
  const IdentityBlock({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.badge, color: accentColor),
        title: const Text(studentName),
        subtitle: const Text('Student ID: $studentId'),
      ),
    );
  }
}

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      floatingActionButton: floatingActionButton,
      body: child,
    );
  }
}

class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: accentColor),
              const SizedBox(height: 10),
              Text(label, style: const TextStyle(color: Colors.black54)),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        ?action,
      ],
    );
  }
}

class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(icon, size: 42, color: Colors.grey),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ErrorBanner(message: message),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.xp,
    required this.done,
  });

  final String id;
  final String title;
  final String subject;
  final int xp;
  final bool done;

  factory TaskItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return TaskItem(
      id: doc.id,
      title: data['title'] as String? ?? 'Untitled task',
      subject: data['subject'] as String? ?? 'General',
      xp: (data['xp'] as num? ?? 20).toInt(),
      done: data['done'] as bool? ?? false,
    );
  }
}

class DemoScreen {
  const DemoScreen(this.title, this.subtitle, this.body, this.icon);

  final String title;
  final String subtitle;
  final String body;
  final IconData icon;
}

final users = FirebaseFirestore.instance.collection('users');
final tasks = FirebaseFirestore.instance.collection('tasks');

void openApp(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const AppShell()),
    (_) => false,
  );
}

void openLogin(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

String authMessage(FirebaseAuthException e) {
  return switch (e.code) {
    'email-already-in-use' =>
      'This email is already registered. Try signing in.',
    'invalid-email' => 'Please enter a valid email address.',
    'operation-not-allowed' =>
      'This sign-in method is disabled in Firebase Console.',
    'weak-password' => 'Password must be at least 6 characters.',
    'user-not-found' => 'No account found for this email.',
    'wrong-password' ||
    'invalid-credential' => 'Email or password is incorrect.',
    'missing-google-id-token' =>
      'Google Sign-In is missing an ID token. Check Firebase OAuth client setup and SHA fingerprints.',
    'network-request-failed' => 'Network error. Check internet and try again.',
    _ => e.message ?? e.code,
  };
}

String platformAuthMessage(PlatformException e) {
  final message = e.message ?? e.details?.toString() ?? e.code;
  if (message.contains('10:') || message.contains('DEVELOPER_ERROR')) {
    return 'Google Sign-In is not fully configured. Add this app SHA-1/SHA-256 in Firebase, enable Google provider, download a fresh google-services.json, then rebuild.';
  }
  if (message.contains('network_error')) {
    return 'Network error. Check internet and try again.';
  }
  return 'Sign-in failed: $message';
}

const defaultTeams = ['Crimson Coders', 'Blue Scholars', 'Gold Leaders'];

const moreScreens = [
  DemoScreen(
    'Daily Quest',
    'One mission for today.',
    'Complete two tasks to receive a daily quest bonus.',
    Icons.today,
  ),
  DemoScreen(
    'Streak Calendar',
    'Track study consistency.',
    'The streak number increases after completing learning tasks.',
    Icons.calendar_month,
  ),
  DemoScreen(
    'XP Shop',
    'Spend earned XP.',
    'Rewards can be added here for avatars, badges, and classroom perks.',
    Icons.storefront,
  ),
  DemoScreen(
    'Badges',
    'Achievement collection.',
    'Badges celebrate first login, first upload, first task, and weekly wins.',
    Icons.military_tech,
  ),
  DemoScreen(
    'Lesson Map',
    'Duolingo-style path.',
    'Units are arranged as a learning path from beginner to advanced.',
    Icons.route,
  ),
  DemoScreen(
    'Grammar Arena',
    'Practice grammar.',
    'Students can create grammar tasks and mark them complete for XP.',
    Icons.edit_note,
  ),
  DemoScreen(
    'Vocabulary',
    'Word practice.',
    'Vocabulary lists can be connected to Firestore later as another entity.',
    Icons.spellcheck,
  ),
  DemoScreen(
    'Listening',
    'Audio training.',
    'This screen is ready for audio lessons and listening checkpoints.',
    Icons.headphones,
  ),
  DemoScreen(
    'Speaking',
    'Voice practice.',
    'This area can store speaking challenges and teacher feedback.',
    Icons.mic,
  ),
  DemoScreen(
    'Writing',
    'Essay missions.',
    'Students can submit writing tasks and earn XP after review.',
    Icons.draw,
  ),
  DemoScreen(
    'Team Chat',
    'Class discussion.',
    'A realtime chat collection can be added with the same UID security pattern.',
    Icons.chat_bubble_outline,
  ),
  DemoScreen(
    'Notifications',
    'Learning reminders.',
    'Friendly reminders help students return and protect streaks.',
    Icons.notifications,
  ),
  DemoScreen(
    'Settings',
    'Account preferences.',
    'Theme, notification, and language preferences belong here.',
    Icons.settings,
  ),
  DemoScreen(
    'Help',
    'Support screen.',
    'Explains how students complete tasks, upload images, and earn points.',
    Icons.help_outline,
  ),
  DemoScreen(
    'About',
    'Project identity.',
    'Gamified Education App by Zejnep Ajdynkyzy, student ID Jihc-2026-001.',
    Icons.info_outline,
  ),
  DemoScreen(
    'Firebase Demo',
    'Console walkthrough.',
    'Show Authentication users, Firestore users/tasks, and Storage profile images.',
    Icons.cloud_done,
  ),
  DemoScreen(
    'Teacher QA',
    'Three minute checklist.',
    'Login, create task, update task, complete task, delete task, upload image, logout.',
    Icons.fact_check,
  ),
  DemoScreen(
    'Release Notes',
    'APK and GitHub.',
    'Build the APK with flutter build apk and upload it to GitHub Releases.',
    Icons.rocket_launch,
  ),
];

Future<void> ensureUserProfile({String? team, String? displayName}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  await users.doc(user.uid).set({
    'uid': user.uid,
    'email': user.email,
    'displayName': displayName ?? user.displayName ?? user.email ?? 'Student',
    'team': team ?? 'Crimson Coders',
    'xp': FieldValue.increment(0),
    'streak': FieldValue.increment(0),
    'studentName': studentName,
    'studentId': studentId,
    'updatedAt': FieldValue.serverTimestamp(),
    'createdAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}
