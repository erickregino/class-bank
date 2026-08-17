import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_view.dart';
import 'set_password_page.dart';

const String supabaseUrl = 'https://gkjumgkdrdulcgxypfrc.supabase.co';

// PUT YOUR NEW SUPABASE PUBLISHABLE/ANON KEY HERE.
// Never use a service_role or sb_secret key in Flutter.
const String supabaseAnonKey = 'sb_publishable_UolZFMgBgwEnND-K9zpSNg_E77wTSJS';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  // Normal visits start at the login page.
  //
  // Student invitation links are different: Supabase uses the invitation
  // link to establish a temporary authenticated session so the student can
  // choose a password. Do not destroy that session when ?setup=student is
  // present in the URL.
  final bool studentSetupRequested =
      Uri.base.queryParameters['setup'] == 'student';

  if (!studentSetupRequested &&
      Supabase.instance.client.auth.currentSession != null) {
    await Supabase.instance.client.auth.signOut();
  }

  runApp(const ClassBankApp());
}

// ------------------------------------------------------------
// Models
// ------------------------------------------------------------

class Student {
  Student({
    required this.id,
    required this.classId,
    required this.name,
    required this.balance,
    this.userId,
    this.loginEmail,
    this.jobId,
    this.jobTitle = 'No job assigned',
  });

  String id;
  String classId;
  String? userId;
  String name;
  String? loginEmail;
  double balance;
  String? jobId;
  String jobTitle;

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'].toString(),
      classId: map['class_id'].toString(),
      userId: map['user_id']?.toString(),
      name: map['display_name']?.toString() ?? 'Student',
      loginEmail: map['login_email']?.toString(),
      balance: numberToDouble(map['balance']),
      jobId: map['job_id']?.toString(),
    );
  }
}

class ClassJob {
  ClassJob({
    required this.id,
    required this.classId,
    required this.title,
    required this.pay,
    required this.spots,
    required this.active,
    this.workers = 0,
  });

  String id;
  String classId;
  String title;
  double pay;
  int spots;
  bool active;
  int workers;

  factory ClassJob.fromMap(Map<String, dynamic> map) {
    return ClassJob(
      id: map['id'].toString(),
      classId: map['class_id'].toString(),
      title: map['title']?.toString() ?? 'Job',
      pay: numberToDouble(map['pay']),
      spots: numberToInt(map['spots'], 1),
      active: map['active'] != false,
    );
  }
}

class StoreItem {
  StoreItem({
    required this.id,
    required this.classId,
    required this.name,
    required this.price,
    required this.inStock,
  });

  String id;
  String classId;
  String name;
  double price;
  bool inStock;

  factory StoreItem.fromMap(Map<String, dynamic> map) {
    return StoreItem(
      id: map['id'].toString(),
      classId: map['class_id'].toString(),
      name: map['name']?.toString() ?? 'Item',
      price: numberToDouble(map['price']),
      inStock: map['in_stock'] != false,
    );
  }
}

class MoneyAction {
  MoneyAction({
    required this.id,
    required this.classId,
    required this.studentId,
    required this.studentName,
    required this.title,
    required this.amount,
  });

  String id;
  String classId;
  String studentId;
  String studentName;
  String title;
  double amount;
}

class JobApplication {
  JobApplication({
    required this.id,
    required this.classId,
    required this.studentId,
    required this.studentName,
    required this.jobId,
    required this.jobTitle,
    required this.status,
  });

  String id;
  String classId;
  String studentId;
  String studentName;
  String jobId;
  String jobTitle;
  String status;
}

double numberToDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value?.toString() ?? '') ?? 0;
}

int numberToInt(dynamic value, int fallback) {
  if (value is int) {
    return value;
  }

  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

// ------------------------------------------------------------
// Main App
// ------------------------------------------------------------

class ClassBankApp extends StatefulWidget {
  const ClassBankApp({super.key});

  @override
  State<ClassBankApp> createState() {
    return _ClassBankAppState();
  }
}

class _ClassBankAppState extends State<ClassBankApp> {
  bool loggedIn = false;
  bool studentSetupMode = false;

  bool darkMode = true;
  bool roundedCards = true;
  bool compactMode = false;

  Color mainColor = Colors.deepOrange;

  @override
  void initState() {
    super.initState();

    studentSetupMode = Uri.base.queryParameters['setup'] == 'student';
  }

  ThemeData getTheme() {
    ColorScheme colors = ColorScheme.fromSeed(
      seedColor: mainColor,
      brightness: darkMode ? Brightness.dark : Brightness.light,
    );

    double radius = roundedCards ? 18 : 5;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,

      scaffoldBackgroundColor: darkMode
          ? const Color(0xFF111827)
          : const Color(0xFFF5F7FA),

      cardTheme: CardThemeData(
        elevation: roundedCards ? 2 : 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: darkMode ? Colors.white12 : Colors.black12),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: compactMode ? 12 : 18,
            vertical: compactMode ? 10 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
    );
  }

  void finishStudentSetup() {
    if (!mounted) {
      return;
    }

    setState(() {
      studentSetupMode = false;
      loggedIn = true;
    });
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();

    if (!mounted) {
      return;
    }

    setState(() {
      studentSetupMode = false;
      loggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Class Bank',
      debugShowCheckedModeBanner: false,
      theme: getTheme(),

      home: studentSetupMode
          ? SetPasswordPage(onComplete: finishStudentSetup)
          : loggedIn
          ? RoleRouter(
              compactMode: compactMode,

              darkMode: darkMode,

              roundedCards: roundedCards,

              mainColor: mainColor,

              onDarkModeChanged: (value) {
                setState(() {
                  darkMode = value;
                });
              },

              onRoundedChanged: (value) {
                setState(() {
                  roundedCards = value;
                });
              },

              onCompactChanged: (value) {
                setState(() {
                  compactMode = value;
                });
              },

              onColorChanged: (value) {
                setState(() {
                  mainColor = value;
                });
              },

              onLogout: logout,
            )
          : LoginPage(
              onLogin: () {
                setState(() {
                  loggedIn = true;
                });
              },
            ),
    );
  }
}

// ------------------------------------------------------------
// Login
// ------------------------------------------------------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin});

  final VoidCallback onLogin;

  @override
  State<LoginPage> createState() {
    return _LoginPageState();
  }
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController emailBox = TextEditingController();

  TextEditingController passwordBox = TextEditingController();

  bool loading = false;
  bool hidePassword = true;

  String errorMessage = '';

  @override
  void dispose() {
    emailBox.dispose();
    passwordBox.dispose();

    super.dispose();
  }

  Future<void> login() async {
    String email = emailBox.text.trim();
    String password = passwordBox.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Enter your email and password.';
      });

      return;
    }

    setState(() {
      loading = true;
      errorMessage = '';
    });

    try {
      AuthResponse response = await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: password);

      if (response.user == null) {
        throw const AuthException('Login did not return a user.');
      }

      if (!mounted) {
        return;
      }

      widget.onLogin();
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        errorMessage = error.message;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        errorMessage = 'Could not sign in. $error';
      });
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 48),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),

                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(26),

                      child: Column(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          const CircleAvatar(
                            radius: 32,
                            child: Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 32,
                            ),
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'Class Bank',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Sign in to your teacher or student account.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),

                          const SizedBox(height: 24),

                          TextField(
                            controller: emailBox,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextField(
                            controller: passwordBox,
                            obscureText: hidePassword,

                            autofillHints: const [AutofillHints.password],

                            onSubmitted: (_) {
                              if (!loading) {
                                login();
                              }
                            },

                            decoration: InputDecoration(
                              labelText: 'Password',

                              prefixIcon: const Icon(Icons.lock_outline),

                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    hidePassword = !hidePassword;
                                  });
                                },

                                icon: Icon(
                                  hidePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),

                          if (errorMessage.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 14),

                              child: Text(
                                errorMessage,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,

                            child: ElevatedButton.icon(
                              onPressed: loading ? null : login,

                              icon: loading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.login),

                              label: Text(
                                loading ? 'Signing in...' : 'Sign In',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ------------------------------------------------------------
// Decide Teacher vs Student
// ------------------------------------------------------------

class RoleRouter extends StatefulWidget {
  const RoleRouter({
    super.key,
    required this.compactMode,
    required this.darkMode,
    required this.roundedCards,
    required this.mainColor,
    required this.onDarkModeChanged,
    required this.onRoundedChanged,
    required this.onCompactChanged,
    required this.onColorChanged,
    required this.onLogout,
  });

  final bool compactMode;
  final bool darkMode;
  final bool roundedCards;

  final Color mainColor;

  final ValueChanged<bool> onDarkModeChanged;

  final ValueChanged<bool> onRoundedChanged;

  final ValueChanged<bool> onCompactChanged;

  final ValueChanged<Color> onColorChanged;

  final VoidCallback onLogout;

  @override
  State<RoleRouter> createState() {
    return _RoleRouterState();
  }
}

class _RoleRouterState extends State<RoleRouter> {
  bool loading = true;

  String? error;
  String? role;

  String displayName = '';

  @override
  void initState() {
    super.initState();

    loadProfile();
  }

  Future<void> loadProfile() async {
    User? user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      widget.onLogout();

      return;
    }

    try {
      List<dynamic> rows = await Supabase.instance.client
          .from('profiles')
          .select('role, display_name')
          .eq('id', user.id)
          .limit(1);

      if (rows.isEmpty) {
        throw Exception(
          'This login exists but does not have a Class Bank profile.',
        );
      }

      Map<String, dynamic> profile = Map<String, dynamic>.from(
        rows.first as Map,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        role = profile['role']?.toString() ?? '';

        displayName = profile['display_name']?.toString().trim() ?? '';

        if (displayName.isEmpty) {
          displayName = user.email?.split('@').first ?? 'User';
        }

        loading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (error != null) {
      return ErrorPage(
        title: 'Account setup incomplete',
        message: error!,
        onLogout: widget.onLogout,
      );
    }

    if (role == 'teacher') {
      return TeacherPage(
        teacherName: displayName,

        compactMode: widget.compactMode,

        darkMode: widget.darkMode,

        roundedCards: widget.roundedCards,

        mainColor: widget.mainColor,

        onDarkModeChanged: widget.onDarkModeChanged,

        onRoundedChanged: widget.onRoundedChanged,

        onCompactChanged: widget.onCompactChanged,

        onColorChanged: widget.onColorChanged,

        onLogout: widget.onLogout,
      );
    }

    if (role == 'student') {
      return StudentHomePage(
        compactMode: widget.compactMode,

        onLogout: widget.onLogout,
      );
    }

    return ErrorPage(
      title: 'Unknown account role',
      message: 'The account must be either teacher or student.',
      onLogout: widget.onLogout,
    );
  }
}

class ErrorPage extends StatelessWidget {
  const ErrorPage({
    super.key,
    required this.title,
    required this.message,
    required this.onLogout,
  });

  final String title;
  final String message;

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Class Bank'),

        actions: [
          TextButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),

          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Icon(Icons.error_outline, size: 42),

                  const SizedBox(height: 12),

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Teacher Page
// ------------------------------------------------------------

class TeacherPage extends StatefulWidget {
  const TeacherPage({
    super.key,
    required this.teacherName,
    required this.compactMode,
    required this.darkMode,
    required this.roundedCards,
    required this.mainColor,
    required this.onDarkModeChanged,
    required this.onRoundedChanged,
    required this.onCompactChanged,
    required this.onColorChanged,
    required this.onLogout,
  });

  final String teacherName;

  final bool compactMode;
  final bool darkMode;
  final bool roundedCards;

  final Color mainColor;

  final ValueChanged<bool> onDarkModeChanged;

  final ValueChanged<bool> onRoundedChanged;

  final ValueChanged<bool> onCompactChanged;

  final ValueChanged<Color> onColorChanged;

  final VoidCallback onLogout;

  @override
  State<TeacherPage> createState() {
    return _TeacherPageState();
  }
}

class _TeacherPageState extends State<TeacherPage> {
  SupabaseClient supabase = Supabase.instance.client;

  int pageIndex = 0;

  bool loading = true;
  bool saving = false;

  String? loadError;

  String? classId;

  String className = '';

  List<Student> students = [];

  List<ClassJob> jobs = [];

  List<StoreItem> storeItems = [];

  List<MoneyAction> transactions = [];

  List<JobApplication> applications = [];

  @override
  void initState() {
    super.initState();

    loadEverything();
  }

  double getPadding(double width) {
    if (widget.compactMode) {
      return 12;
    }

    if (width > 1000) {
      return 28;
    }

    if (width > 700) {
      return 20;
    }

    return 14;
  }

  int getColumns(double width) {
    if (width > 1100) {
      return 3;
    }

    if (width > 700) {
      return 2;
    }

    return 1;
  }

  void showMessage(String text) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> loadEverything() async {
    User? user = supabase.auth.currentUser;

    if (user == null) {
      widget.onLogout();

      return;
    }

    setState(() {
      loading = true;
      loadError = null;
    });

    try {
      List<dynamic> classRows = await supabase
          .from('classes')
          .select()
          .eq('teacher_id', user.id)
          .order('created_at')
          .limit(1);

      // New teacher:
      // absolutely no fake class or demo students.
      if (classRows.isEmpty) {
        if (!mounted) {
          return;
        }

        setState(() {
          classId = null;
          className = '';

          students = [];
          jobs = [];
          storeItems = [];
          transactions = [];
          applications = [];

          loading = false;
        });

        return;
      }

      Map<String, dynamic> classMap = Map<String, dynamic>.from(
        classRows.first as Map,
      );

      classId = classMap['id'].toString();

      className = classMap['name']?.toString() ?? 'My Class';

      String currentClass = classId!;

      List<dynamic> jobRows = await supabase
          .from('jobs')
          .select()
          .eq('class_id', currentClass)
          .order('title');

      List<dynamic> studentRows = await supabase
          .from('students')
          .select()
          .eq('class_id', currentClass)
          .order('display_name');

      List<dynamic> storeRows = await supabase
          .from('store_items')
          .select()
          .eq('class_id', currentClass)
          .order('name');

      List<dynamic> transactionRows = await supabase
          .from('transactions')
          .select()
          .eq('class_id', currentClass)
          .order('created_at', ascending: false)
          .limit(50);

      List<dynamic> applicationRows = await supabase
          .from('job_applications')
          .select()
          .eq('class_id', currentClass)
          .order('created_at', ascending: false);

      List<ClassJob> loadedJobs = jobRows.map((row) {
        return ClassJob.fromMap(Map<String, dynamic>.from(row as Map));
      }).toList();

      List<Student> loadedStudents = studentRows.map((row) {
        return Student.fromMap(Map<String, dynamic>.from(row as Map));
      }).toList();

      Map<String, ClassJob> jobsById = {};

      for (ClassJob job in loadedJobs) {
        jobsById[job.id] = job;
      }

      for (Student student in loadedStudents) {
        if (student.jobId != null && jobsById.containsKey(student.jobId)) {
          student.jobTitle = jobsById[student.jobId]!.title;

          jobsById[student.jobId]!.workers++;
        }
      }

      List<StoreItem> loadedStore = storeRows.map((row) {
        return StoreItem.fromMap(Map<String, dynamic>.from(row as Map));
      }).toList();

      Map<String, Student> studentsById = {};

      for (Student student in loadedStudents) {
        studentsById[student.id] = student;
      }

      List<MoneyAction> loadedTransactions = [];

      for (dynamic row in transactionRows) {
        Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);

        String studentId = map['student_id'].toString();

        loadedTransactions.add(
          MoneyAction(
            id: map['id'].toString(),

            classId: map['class_id'].toString(),

            studentId: studentId,

            studentName: studentsById[studentId]?.name ?? 'Removed student',

            title: map['title']?.toString() ?? 'Transaction',

            amount: numberToDouble(map['amount']),
          ),
        );
      }

      List<JobApplication> loadedApplications = [];

      for (dynamic row in applicationRows) {
        Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);

        String studentId = map['student_id'].toString();

        String jobId = map['job_id'].toString();

        loadedApplications.add(
          JobApplication(
            id: map['id'].toString(),

            classId: map['class_id'].toString(),

            studentId: studentId,

            studentName: studentsById[studentId]?.name ?? 'Unknown student',

            jobId: jobId,

            jobTitle: jobsById[jobId]?.title ?? 'Unknown job',

            status: map['status']?.toString() ?? 'pending',
          ),
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        jobs = loadedJobs;

        students = loadedStudents;

        storeItems = loadedStore;

        transactions = loadedTransactions;

        applications = loadedApplications;

        loading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        loadError = e.toString();
        loading = false;
      });
    }
  }

  Future<void> createClass() async {
    TextEditingController nameBox = TextEditingController();

    String? name = await showDialog<String>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Your Class'),

          content: TextField(
            controller: nameBox,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Class name',
              hintText: 'Example: Period 2',
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                String value = nameBox.text.trim();

                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    nameBox.dispose();

    if (name == null) {
      return;
    }

    User? user = supabase.auth.currentUser;

    if (user == null) {
      return;
    }

    try {
      await supabase.from('classes').insert({
        'teacher_id': user.id,
        'name': name,
      });

      await loadEverything();
    } catch (e) {
      showMessage('Could not create class: $e');
    }
  }

  Future<void> addStudent() async {
    if (classId == null || saving) {
      return;
    }

    TextEditingController nameBox = TextEditingController();

    TextEditingController emailBox = TextEditingController();

    Map<String, String>? result = await showDialog<Map<String, String>>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Student'),

          content: SizedBox(
            width: 440,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                TextField(
                  controller: nameBox,

                  autofocus: true,

                  textCapitalization: TextCapitalization.words,

                  decoration: const InputDecoration(labelText: 'Student name'),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: emailBox,

                  keyboardType: TextInputType.emailAddress,

                  autofillHints: const [AutofillHints.email],

                  decoration: const InputDecoration(
                    labelText: 'Student email',

                    helperText:
                        'Class Bank will send this address an account invitation.',
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                String name = nameBox.text.trim();

                String email = emailBox.text.trim().toLowerCase();

                bool validEmail = RegExp(
                  r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                ).hasMatch(email);

                if (name.isEmpty || !validEmail) {
                  return;
                }

                Navigator.pop(dialogContext, {'name': name, 'email': email});
              },
              child: const Text('Add & Invite'),
            ),
          ],
        );
      },
    );

    nameBox.dispose();
    emailBox.dispose();

    if (result == null) {
      return;
    }

    String email = result['email']!;

    bool emailAlreadyUsed = students.any((student) {
      return student.loginEmail?.trim().toLowerCase() == email;
    });

    if (emailAlreadyUsed) {
      showMessage('A student in this class already uses $email.');

      return;
    }

    try {
      setState(() {
        saving = true;
      });

      Map<String, dynamic> insertedStudent = await supabase
          .from('students')
          .insert({
            'class_id': classId,

            'display_name': result['name'],

            'login_email': email,

            'balance': 0,
          })
          .select('id')
          .single();

      String studentId = insertedStudent['id'].toString();

      try {
        await supabase.functions.invoke(
          'invite-student',
          body: {'studentId': studentId},
        );

        await loadEverything();

        showMessage('Student added. Invitation sent to $email.');
      } catch (inviteError) {
        await loadEverything();

        showMessage(
          'Student was added, but the invitation could not be sent. '
          'Open the student and choose Send / Resend Invitation. '
          '$inviteError',
        );
      }
    } catch (e) {
      showMessage('Could not add student: $e');
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  Future<void> sendStudentInvitation(Student student) async {
    if (saving) {
      return;
    }

    if (student.userId != null) {
      showMessage('${student.name} already has a linked Class Bank account.');

      return;
    }

    String email = student.loginEmail?.trim().toLowerCase() ?? '';

    if (email.isEmpty) {
      showMessage('Add a login email before sending an invitation.');

      return;
    }

    try {
      setState(() {
        saving = true;
      });

      await supabase.functions.invoke(
        'invite-student',
        body: {'studentId': student.id},
      );

      showMessage('Invitation sent to $email.');
    } catch (e) {
      showMessage('Could not send invitation: $e');
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  Future<void> addJob() async {
    if (classId == null) {
      return;
    }

    TextEditingController titleBox = TextEditingController();

    TextEditingController payBox = TextEditingController();

    TextEditingController spotsBox = TextEditingController(text: '1');

    Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Job'),

          content: SizedBox(
            width: 420,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                TextField(
                  controller: titleBox,

                  decoration: const InputDecoration(labelText: 'Job title'),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: payBox,

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  decoration: const InputDecoration(labelText: 'Weekly pay'),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: spotsBox,

                  keyboardType: TextInputType.number,

                  decoration: const InputDecoration(
                    labelText: 'Number of positions',
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                String title = titleBox.text.trim();

                double? pay = double.tryParse(payBox.text.trim());

                int? spots = int.tryParse(spotsBox.text.trim());

                if (title.isEmpty ||
                    pay == null ||
                    pay < 0 ||
                    spots == null ||
                    spots < 1) {
                  return;
                }

                Navigator.pop(dialogContext, {
                  'title': title,
                  'pay': pay,
                  'spots': spots,
                });
              },
              child: const Text('Add Job'),
            ),
          ],
        );
      },
    );

    titleBox.dispose();
    payBox.dispose();
    spotsBox.dispose();

    if (result == null) {
      return;
    }

    try {
      await supabase.from('jobs').insert({
        'class_id': classId,

        'title': result['title'],

        'pay': result['pay'],

        'spots': result['spots'],

        'active': true,
      });

      await loadEverything();
    } catch (e) {
      showMessage('Could not add job: $e');
    }
  }

  Future<void> addStoreItem() async {
    if (classId == null) {
      return;
    }

    TextEditingController nameBox = TextEditingController();

    TextEditingController priceBox = TextEditingController();

    Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Store Item'),

          content: SizedBox(
            width: 420,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                TextField(
                  controller: nameBox,

                  decoration: const InputDecoration(labelText: 'Item name'),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: priceBox,

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  decoration: const InputDecoration(labelText: 'Price'),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                String name = nameBox.text.trim();

                double? price = double.tryParse(priceBox.text.trim());

                if (name.isEmpty || price == null || price < 0) {
                  return;
                }

                Navigator.pop(dialogContext, {'name': name, 'price': price});
              },
              child: const Text('Add Item'),
            ),
          ],
        );
      },
    );

    nameBox.dispose();
    priceBox.dispose();

    if (result == null) {
      return;
    }

    try {
      await supabase.from('store_items').insert({
        'class_id': classId,
        'name': result['name'],
        'price': result['price'],
        'in_stock': true,
      });

      await loadEverything();
    } catch (e) {
      showMessage('Could not add item: $e');
    }
  }

  Future<void> changeStoreStatus(StoreItem item, bool value) async {
    try {
      await supabase
          .from('store_items')
          .update({'in_stock': value})
          .eq('id', item.id);

      await loadEverything();
    } catch (e) {
      showMessage('Could not update item: $e');
    }
  }

  Future<void> adjustBalance(
    Student student,
    double amount,
    String title,
  ) async {
    try {
      setState(() {
        saving = true;
      });

      await supabase.rpc(
        'teacher_adjust_balance',

        params: {
          'p_student_id': student.id,

          'p_amount': amount,

          'p_title': title,
        },
      );

      await loadEverything();
    } catch (e) {
      showMessage('Could not update balance: $e');
    }

    if (mounted) {
      setState(() {
        saving = false;
      });
    }
  }

  Future<void> payJobs() async {
    if (classId == null || saving) {
      return;
    }

    try {
      setState(() {
        saving = true;
      });

      await supabase.rpc('pay_class_jobs', params: {'p_class_id': classId});

      await loadEverything();

      showMessage('Job paychecks sent.');
    } catch (e) {
      showMessage('Could not pay jobs: $e');
    }

    if (mounted) {
      setState(() {
        saving = false;
      });
    }
  }

  Future<void> assignJob(Student student, ClassJob? job) async {
    if (job != null && job.workers >= job.spots && student.jobId != job.id) {
      showMessage('That job is already full.');

      return;
    }

    try {
      await supabase
          .from('students')
          .update({'job_id': job?.id})
          .eq('id', student.id);

      await loadEverything();
    } catch (e) {
      showMessage('Could not assign job: $e');
    }
  }

  Future<void> removeStudent(Student student) async {
    bool? confirm = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove Student?'),

          content: Text('Remove ${student.name} from this class?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      await supabase.from('students').delete().eq('id', student.id);

      await loadEverything();
    } catch (e) {
      showMessage('Could not remove student: $e');
    }
  }

  Future<void> approveApplication(JobApplication application) async {
    Student? student;
    ClassJob? job;

    for (Student current in students) {
      if (current.id == application.studentId) {
        student = current;
      }
    }

    for (ClassJob current in jobs) {
      if (current.id == application.jobId) {
        job = current;
      }
    }

    if (student == null || job == null) {
      showMessage('Student or job no longer exists.');

      return;
    }

    if (job.workers >= job.spots) {
      showMessage('That job is already full.');

      return;
    }

    try {
      await supabase
          .from('students')
          .update({'job_id': job.id})
          .eq('id', student.id);

      await supabase
          .from('job_applications')
          .update({'status': 'approved'})
          .eq('id', application.id);

      await loadEverything();
    } catch (e) {
      showMessage('Could not approve application: $e');
    }
  }

  Future<void> denyApplication(JobApplication application) async {
    try {
      await supabase
          .from('job_applications')
          .update({'status': 'denied'})
          .eq('id', application.id);

      await loadEverything();
    } catch (e) {
      showMessage('Could not deny application: $e');
    }
  }

  Future<void> showStudentMenu(Student student) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    student.name,

                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text('Balance: \$${student.balance.toStringAsFixed(2)}'),

                  Text('Job: ${student.jobTitle}'),

                  Text(
                    student.loginEmail == null
                        ? 'No login email linked'
                        : 'Login: ${student.loginEmail}',
                  ),

                  if (student.userId == null && student.loginEmail != null) ...[
                    const SizedBox(height: 14),

                    SizedBox(
                      width: double.infinity,

                      child: OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () {
                                Navigator.pop(sheetContext);

                                sendStudentInvitation(student);
                              },

                        icon: const Icon(Icons.mark_email_unread_outlined),

                        label: const Text('Send / Resend Invitation'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              Navigator.pop(sheetContext);

                              adjustBalance(student, 10, 'Bonus');
                            },

                      icon: const Icon(Icons.add),

                      label: const Text('Give \$10 Bonus'),
                    ),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              Navigator.pop(sheetContext);

                              adjustBalance(student, -5, 'Fine');
                            },

                      icon: const Icon(Icons.remove),

                      label: const Text('Give \$5 Fine'),
                    ),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,

                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);

                        showAssignJobDialog(student);
                      },

                      icon: const Icon(Icons.work_outline),

                      label: const Text('Assign Job'),
                    ),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,

                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);

                        removeStudent(student);
                      },

                      icon: const Icon(Icons.delete_outline),

                      label: const Text('Remove Student'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> showAssignJobDialog(Student student) async {
    await showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Assign Job to ${student.name}'),

          content: SizedBox(
            width: 440,

            child: ListView(
              shrinkWrap: true,

              children: [
                ListTile(
                  leading: const Icon(Icons.close),

                  title: const Text('No job assigned'),

                  onTap: () {
                    Navigator.pop(dialogContext);

                    assignJob(student, null);
                  },
                ),

                ...jobs.map((job) {
                  int open = job.spots - job.workers;

                  return ListTile(
                    leading: const Icon(Icons.work_outline),

                    title: Text(job.title),

                    subtitle: Text(
                      '\$${job.pay.toStringAsFixed(2)} / week • $open open',
                    ),

                    enabled: open > 0 || student.jobId == job.id,

                    onTap: () {
                      Navigator.pop(dialogContext);

                      assignJob(student, job);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> showSettings() async {
    bool darkChoice = widget.darkMode;

    bool roundedChoice = widget.roundedCards;

    bool compactChoice = widget.compactMode;

    Color colorChoice = widget.mainColor;

    await showModalBottomSheet(
      context: context,
      showDragHandle: true,

      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Text(
                      'Display Settings',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SwitchListTile(
                      title: const Text('Dark mode'),

                      value: darkChoice,

                      onChanged: (value) {
                        updateSheet(() {
                          darkChoice = value;
                        });

                        widget.onDarkModeChanged(value);
                      },
                    ),

                    SwitchListTile(
                      title: const Text('Rounded cards'),

                      value: roundedChoice,

                      onChanged: (value) {
                        updateSheet(() {
                          roundedChoice = value;
                        });

                        widget.onRoundedChanged(value);
                      },
                    ),

                    SwitchListTile(
                      title: const Text('Compact layout'),

                      value: compactChoice,

                      onChanged: (value) {
                        updateSheet(() {
                          compactChoice = value;
                        });

                        widget.onCompactChanged(value);
                      },
                    ),

                    Wrap(
                      spacing: 8,

                      children: [
                        ChoiceChip(
                          label: const Text('Orange'),

                          selected: colorChoice == Colors.deepOrange,

                          onSelected: (_) {
                            updateSheet(() {
                              colorChoice = Colors.deepOrange;
                            });

                            widget.onColorChanged(Colors.deepOrange);
                          },
                        ),

                        ChoiceChip(
                          label: const Text('Blue'),

                          selected: colorChoice == Colors.blue,

                          onSelected: (_) {
                            updateSheet(() {
                              colorChoice = Colors.blue;
                            });

                            widget.onColorChanged(Colors.blue);
                          },
                        ),

                        ChoiceChip(
                          label: const Text('Green'),

                          selected: colorChoice == Colors.green,

                          onSelected: (_) {
                            updateSheet(() {
                              colorChoice = Colors.green;
                            });

                            widget.onColorChanged(Colors.green);
                          },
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
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (loadError != null) {
      return ErrorPage(
        title: 'Could not load classroom data',
        message: loadError!,
        onLogout: widget.onLogout,
      );
    }

    if (classId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Class Bank'),

          actions: [
            TextButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),

            const SizedBox(width: 8),
          ],
        ),

        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),

            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(30),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const CircleAvatar(
                      radius: 34,

                      child: Icon(Icons.school_outlined, size: 34),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'Welcome, ${widget.teacherName}',

                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Your Class Bank is empty. Create your class first, then add students, jobs, and store items.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 22),

                    ElevatedButton.icon(
                      onPressed: createClass,

                      icon: const Icon(Icons.add),

                      label: const Text('Create My Class'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        bool wide = box.maxWidth > 900;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              pageIndex == 0
                  ? className
                  : pageIndex == 1
                  ? '$className • Jobs'
                  : '$className • Store',
            ),

            actions: [
              IconButton(
                tooltip: 'Refresh',
                onPressed: loadEverything,
                icon: const Icon(Icons.refresh),
              ),

              IconButton(
                tooltip: 'Settings',
                onPressed: showSettings,
                icon: const Icon(Icons.settings_outlined),
              ),

              TextButton.icon(
                onPressed: widget.onLogout,

                icon: const Icon(Icons.logout),

                label: const Text('Logout'),
              ),

              Padding(
                padding: const EdgeInsets.only(right: 16),

                child: Center(child: Text('Hello, ${widget.teacherName}')),
              ),
            ],
          ),

          body: Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: pageIndex,

                  onDestinationSelected: (index) {
                    setState(() {
                      pageIndex = index;
                    });
                  },

                  labelType: NavigationRailLabelType.all,

                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      label: Text('Dashboard'),
                    ),

                    NavigationRailDestination(
                      icon: Icon(Icons.work_outline),
                      label: Text('Jobs'),
                    ),

                    NavigationRailDestination(
                      icon: Icon(Icons.storefront_outlined),
                      label: Text('Store'),
                    ),
                  ],
                ),

              Expanded(
                child: pageIndex == 0
                    ? dashboardPage()
                    : pageIndex == 1
                    ? jobsPage()
                    : storePage(),
              ),
            ],
          ),

          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: pageIndex,

                  onDestinationSelected: (index) {
                    setState(() {
                      pageIndex = index;
                    });
                  },

                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      label: 'Dashboard',
                    ),

                    NavigationDestination(
                      icon: Icon(Icons.work_outline),
                      label: 'Jobs',
                    ),

                    NavigationDestination(
                      icon: Icon(Icons.storefront_outlined),
                      label: 'Store',
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget dashboardPage() {
    double classMoney = 0;

    for (Student student in students) {
      classMoney += student.balance;
    }

    List<JobApplication> pending = applications.where((application) {
      return application.status == 'pending';
    }).toList();

    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        bool wide = box.maxWidth > 1000;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,

                    children: [
                      Text(
                        'Teacher Dashboard',

                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),

                      ElevatedButton.icon(
                        onPressed: addStudent,

                        icon: const Icon(Icons.person_add_alt_1),

                        label: const Text('Add Student'),
                      ),

                      ElevatedButton.icon(
                        onPressed: saving ? null : payJobs,

                        icon: const Icon(Icons.payments_outlined),

                        label: const Text('Pay Jobs'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 12,
                    runSpacing: 12,

                    children: [
                      dashboardStat(
                        'Students',
                        '${students.length}',
                        Icons.groups_outlined,
                      ),

                      dashboardStat(
                        'Jobs',
                        '${jobs.length}',
                        Icons.work_outline,
                      ),

                      dashboardStat(
                        'Applications',
                        '${pending.length}',
                        Icons.assignment_outlined,
                      ),

                      dashboardStat(
                        'Class Money',
                        '\$${classMoney.toStringAsFixed(2)}',
                        Icons.account_balance_wallet_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Expanded(child: leftDashboard(pending)),

                        const SizedBox(width: 16),

                        Expanded(child: studentList()),
                      ],
                    )
                  else
                    Column(
                      children: [
                        leftDashboard(pending),

                        const SizedBox(height: 16),

                        studentList(),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget dashboardStat(String title, String value, IconData icon) {
    return SizedBox(
      width: 245,

      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            children: [
              CircleAvatar(child: Icon(icon)),

              const SizedBox(width: 12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(title),

                  Text(
                    value,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 21,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget leftDashboard(List<JobApplication> pending) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'To Do',

                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                if (pending.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),

                    child: Center(child: Text('Nothing needs your attention.')),
                  )
                else
                  ...pending.map((application) {
                    return ListTile(
                      leading: const Icon(Icons.assignment_outlined),

                      title: Text(
                        '${application.studentName} applied for a job',
                      ),

                      subtitle: Text(application.jobTitle),
                    );
                  }),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Recent Transactions',

                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                if (transactions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),

                    child: Center(child: Text('No transactions yet.')),
                  )
                else
                  ...transactions.take(8).map((transaction) {
                    bool positive = transaction.amount >= 0;

                    return ListTile(
                      title: Text(transaction.title),

                      subtitle: Text(transaction.studentName),

                      trailing: Text(
                        '${positive ? '+' : '-'}\$${transaction.amount.abs().toStringAsFixed(2)}',

                        style: TextStyle(
                          color: positive ? Colors.green : Colors.red,

                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget studentList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Class Overview',

              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            if (students.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),

                child: Center(
                  child: Text(
                    'No students yet. Use Add Student to begin.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ...students.asMap().entries.map((entry) {
                Student student = entry.value;

                return ListTile(
                  onTap: () {
                    showStudentMenu(student);
                  },

                  leading: CircleAvatar(child: Text('${entry.key + 1}')),

                  title: Text(student.name),

                  subtitle: Text(student.jobTitle),

                  trailing: Text(
                    '\$${student.balance.toStringAsFixed(2)}',

                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget jobsPage() {
    List<JobApplication> pending = applications.where((application) {
      return application.status == 'pending';
    }).toList();

    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Wrap(
                spacing: 12,

                children: [
                  Text(
                    'Job Board',

                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  ElevatedButton.icon(
                    onPressed: addJob,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Job'),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (jobs.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(30),

                    child: Text('No jobs yet. Add your first classroom job.'),
                  ),
                )
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,

                  children: jobs.map((job) {
                    return SizedBox(
                      width: 330,

                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                job.title,

                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text('${job.spots - job.workers} open positions'),

                              Text('Employees: ${job.workers}/${job.spots}'),

                              Text(
                                'Weekly pay: \$${job.pay.toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

              const SizedBox(height: 28),

              const Text(
                'Student Job Applications',

                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),

              const SizedBox(height: 12),

              if (pending.isEmpty)
                const Text('No pending applications.')
              else
                ...pending.map((application) {
                  return Card(
                    child: ListTile(
                      title: Text(application.studentName),

                      subtitle: Text('Applied for ${application.jobTitle}'),

                      trailing: Wrap(
                        spacing: 8,

                        children: [
                          ElevatedButton(
                            onPressed: () {
                              approveApplication(application);
                            },

                            child: const Text('Approve'),
                          ),

                          OutlinedButton(
                            onPressed: () {
                              denyApplication(application);
                            },

                            child: const Text('Deny'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget storePage() {
    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Wrap(
                spacing: 12,

                children: [
                  Text(
                    'Classroom Store',

                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  ElevatedButton.icon(
                    onPressed: addStoreItem,

                    icon: const Icon(Icons.add),

                    label: const Text('Add Item'),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (storeItems.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(30),

                    child: Text(
                      'The store is empty. Add your first classroom reward.',
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,

                  children: storeItems.map((item) {
                    return SizedBox(
                      width: 330,

                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.name,

                                      style: const TextStyle(
                                        fontSize: 18,

                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                  Switch(
                                    value: item.inStock,

                                    onChanged: (value) {
                                      changeStoreStatus(item, value);
                                    },
                                  ),
                                ],
                              ),

                              Text('Price: \$${item.price.toStringAsFixed(2)}'),

                              Text(item.inStock ? 'In stock' : 'Out of stock'),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------
// Student database loader
// ------------------------------------------------------------

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({
    super.key,
    required this.compactMode,
    required this.onLogout,
  });

  final bool compactMode;

  final VoidCallback onLogout;

  @override
  State<StudentHomePage> createState() {
    return _StudentHomePageState();
  }
}

class _StudentHomePageState extends State<StudentHomePage> {
  SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;

  String? error;

  Student? student;

  String className = '';

  List<ClassJob> jobs = [];

  List<StoreItem> storeItems = [];

  List<MoneyAction> transactions = [];

  List<JobApplication> applications = [];

  @override
  void initState() {
    super.initState();

    loadData();
  }

  Future<void> loadData() async {
    User? user = supabase.auth.currentUser;

    if (user == null) {
      widget.onLogout();

      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      List<dynamic> studentRows = await supabase
          .from('students')
          .select()
          .eq('user_id', user.id)
          .limit(1);

      // If teacher already added the student's email,
      // the secure database function can link this login.
      if (studentRows.isEmpty) {
        await supabase.rpc('claim_student_account');

        studentRows = await supabase
            .from('students')
            .select()
            .eq('user_id', user.id)
            .limit(1);
      }

      if (studentRows.isEmpty) {
        throw Exception(
          'Your login is valid but is not linked to a student in a class.',
        );
      }

      Student loadedStudent = Student.fromMap(
        Map<String, dynamic>.from(studentRows.first as Map),
      );

      List<dynamic> classRows = await supabase
          .from('classes')
          .select('name')
          .eq('id', loadedStudent.classId)
          .limit(1);

      List<dynamic> jobRows = await supabase
          .from('jobs')
          .select()
          .eq('class_id', loadedStudent.classId)
          .eq('active', true)
          .order('title');

      List<ClassJob> loadedJobs = jobRows.map((row) {
        return ClassJob.fromMap(Map<String, dynamic>.from(row as Map));
      }).toList();

      for (ClassJob job in loadedJobs) {
        if (job.id == loadedStudent.jobId) {
          loadedStudent.jobTitle = job.title;
        }
      }

      List<dynamic> storeRows = await supabase
          .from('store_items')
          .select()
          .eq('class_id', loadedStudent.classId)
          .order('name');

      List<dynamic> transactionRows = await supabase
          .from('transactions')
          .select()
          .eq('student_id', loadedStudent.id)
          .order('created_at', ascending: false);

      List<dynamic> applicationRows = await supabase
          .from('job_applications')
          .select()
          .eq('student_id', loadedStudent.id)
          .order('created_at', ascending: false);

      List<MoneyAction> loadedTransactions = [];

      for (dynamic row in transactionRows) {
        Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);

        loadedTransactions.add(
          MoneyAction(
            id: map['id'].toString(),

            classId: loadedStudent.classId,

            studentId: loadedStudent.id,

            studentName: loadedStudent.name,

            title: map['title']?.toString() ?? 'Transaction',

            amount: numberToDouble(map['amount']),
          ),
        );
      }

      List<JobApplication> loadedApplications = [];

      for (dynamic row in applicationRows) {
        Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);

        String jobId = map['job_id'].toString();

        String jobTitle = 'Job';

        for (ClassJob job in loadedJobs) {
          if (job.id == jobId) {
            jobTitle = job.title;
          }
        }

        loadedApplications.add(
          JobApplication(
            id: map['id'].toString(),

            classId: loadedStudent.classId,

            studentId: loadedStudent.id,

            studentName: loadedStudent.name,

            jobId: jobId,

            jobTitle: jobTitle,

            status: map['status']?.toString() ?? 'pending',
          ),
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        student = loadedStudent;

        className = classRows.isEmpty
            ? 'My Class'
            : (classRows.first as Map)['name'].toString();

        jobs = loadedJobs;

        storeItems = storeRows.map((row) {
          return StoreItem.fromMap(Map<String, dynamic>.from(row as Map));
        }).toList();

        transactions = loadedTransactions;

        applications = loadedApplications;

        loading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> applyForJob(dynamic job) async {
    Student? current = student;

    if (current == null) {
      return;
    }

    try {
      await supabase.from('job_applications').insert({
        'class_id': current.classId,

        'student_id': current.id,

        'job_id': job.id,

        'status': 'pending',
      });

      await loadData();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not apply: $e')));
    }
  }

  Future<void> buyItem(dynamic item) async {
    try {
      await supabase.rpc('purchase_store_item', params: {'p_item_id': item.id});

      await loadData();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Purchase failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (error != null || student == null) {
      return ErrorPage(
        title: 'Student account not ready',

        message: error ?? 'Student not found.',

        onLogout: widget.onLogout,
      );
    }

    return StudentView(
      student: student!,

      className: className,

      jobs: jobs,

      storeItems: storeItems,

      transactions: transactions,

      applications: applications,

      compactMode: widget.compactMode,

      onApplyForJob: applyForJob,

      onBuyItem: buyItem,

      onRefresh: loadData,

      onLogout: widget.onLogout,
    );
  }
}
