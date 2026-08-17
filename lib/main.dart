import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_view.dart';
import 'set_password_page.dart';

const String supabaseUrl = 'https://gkjumgkdrdulcgxypfrc.supabase.co';

// PUT YOUR NEW SUPABASE PUBLISHABLE/ANON KEY HERE.
// Never use a service_role or sb_secret key in Flutter.
const String supabasePublishableKey =
    'sb_publishable_UolZFMgBgwEnND-K9zpSNg_E77wTSJS';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  // Supabase persists normal authenticated sessions. Do not sign a user out
  // during app startup; doing so would break browser refreshes. Invitation and
  // password-recovery links are handled by ClassBankApp using their URL flags.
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
      workers: numberToInt(map['workers'], 0),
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
  bool passwordRecoveryMode = false;

  StreamSubscription<AuthState>? authSubscription;

  bool darkMode = true;
  bool roundedCards = true;
  bool compactMode = false;

  Color mainColor = Colors.deepOrange;

  @override
  void initState() {
    super.initState();

    studentSetupMode = Uri.base.queryParameters['setup'] == 'student';
    passwordRecoveryMode = Uri.base.queryParameters['reset'] == 'password';

    // Restore an existing Supabase session after a browser refresh.
    loggedIn = Supabase.instance.client.auth.currentSession != null;

    // Keep the root UI synchronized with Supabase Auth. This also handles
    // sign-in/sign-out and password-recovery auth events without relying on a
    // temporary in-memory bool that is lost when the browser reloads.
    authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      data,
    ) {
      if (!mounted) {
        return;
      }

      setState(() {
        loggedIn = data.session != null;

        if (data.event == AuthChangeEvent.passwordRecovery) {
          passwordRecoveryMode = true;
        }
      });
    });
  }

  @override
  void dispose() {
    authSubscription?.cancel();
    super.dispose();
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

  void finishPasswordFlow() {
    if (!mounted) {
      return;
    }

    setState(() {
      studentSetupMode = false;
      passwordRecoveryMode = false;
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
      passwordRecoveryMode = false;
      loggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Class Bank',
      debugShowCheckedModeBanner: false,
      theme: getTheme(),

      home: (studentSetupMode || passwordRecoveryMode)
          ? SetPasswordPage(
              onComplete: finishPasswordFlow,
              claimStudentAccount: studentSetupMode,
              title: studentSetupMode
                  ? 'Create Your Password'
                  : 'Reset Your Password',
              description: studentSetupMode
                  ? 'Set a password for your Class Bank student account.'
                  : 'Choose a new password for your Class Bank account.',
              actionLabel: studentSetupMode
                  ? 'Create Password'
                  : 'Save New Password',
            )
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
  final TextEditingController emailBox = TextEditingController();
  final TextEditingController passwordBox = TextEditingController();

  bool loading = false;
  bool hidePassword = true;
  bool statusIsError = true;

  String statusMessage = '';

  @override
  void dispose() {
    emailBox.dispose();
    passwordBox.dispose();
    super.dispose();
  }

  bool validEmail(String value) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
  }

  Future<void> login() async {
    String email = emailBox.text.trim().toLowerCase();
    String password = passwordBox.text;

    if (!validEmail(email) || password.isEmpty) {
      setState(() {
        statusIsError = true;
        statusMessage = 'Enter a valid email and password.';
      });
      return;
    }

    setState(() {
      loading = true;
      statusMessage = '';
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
        statusIsError = true;
        statusMessage = error.message;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        statusIsError = true;
        statusMessage = 'Could not sign in. $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> sendPasswordReset() async {
    String email = emailBox.text.trim().toLowerCase();

    if (!validEmail(email)) {
      setState(() {
        statusIsError = true;
        statusMessage =
            'Enter the email address for your account, then choose Forgot password.';
      });
      return;
    }

    setState(() {
      loading = true;
      statusMessage = '';
    });

    try {
      final String redirectUrl = '${Uri.base.origin}/?reset=password';

      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: redirectUrl,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        statusIsError = false;
        statusMessage =
            'Password reset email sent. Open the link in that email to choose a new password.';
      });
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        statusIsError = true;
        statusMessage = error.message;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        statusIsError = true;
        statusMessage = 'Could not send reset email. $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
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
                            enabled: !loading,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: passwordBox,
                            obscureText: hidePassword,
                            enabled: !loading,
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
                                tooltip: hidePassword
                                    ? 'Show password'
                                    : 'Hide password',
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
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: loading ? null : sendPasswordReset,
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          if (statusMessage.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                statusMessage,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: statusIsError
                                      ? Theme.of(context).colorScheme.error
                                      : Colors.green,
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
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

  Future<List<dynamic>> loadTeacherClassRows(User user) async {
    List<dynamic> rows = [];

    // A short retry makes manual refresh resilient to a momentary auth/token
    // refresh without incorrectly replacing an existing classroom with the
    // "Create My Class" empty-state screen.
    for (int attempt = 0; attempt < 2; attempt++) {
      rows = await supabase
          .from('classes')
          .select()
          .eq('teacher_id', user.id)
          .order('created_at')
          .limit(1);

      if (rows.isNotEmpty) {
        return rows;
      }

      if (attempt == 0) {
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }

    return rows;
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
      List<dynamic> classRows = await loadTeacherClassRows(user);

      // A genuinely new teacher has no class yet. If this widget already had
      // a class loaded, however, an empty result during refresh is unexpected;
      // preserve the current state and surface an error instead of pretending
      // the classroom was deleted.
      if (classRows.isEmpty) {
        if (classId != null) {
          throw Exception(
            'Could not reload your classroom data. Please try Refresh again.',
          );
        }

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

  Future<void> editClassName() async {
    if (classId == null || saving) {
      return;
    }

    final TextEditingController nameBox = TextEditingController(
      text: className,
    );

    final String? newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Rename Class'),
          content: TextField(
            controller: nameBox,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Class name'),
            onSubmitted: (value) {
              String trimmed = value.trim();
              if (trimmed.isNotEmpty) {
                Navigator.pop(dialogContext, trimmed);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                String value = nameBox.text.trim();
                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameBox.dispose();

    if (newName == null || newName == className) {
      return;
    }

    try {
      setState(() => saving = true);

      await supabase
          .from('classes')
          .update({'name': newName})
          .eq('id', classId!);

      await loadEverything();
      showMessage('Class renamed.');
    } catch (e) {
      showMessage('Could not rename class: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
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

  Future<void> editStudent(Student student) async {
    if (saving) {
      return;
    }

    final TextEditingController nameBox = TextEditingController(
      text: student.name,
    );
    final TextEditingController emailBox = TextEditingController(
      text: student.loginEmail ?? '',
    );

    Map<String, String>? result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit ${student.name}'),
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
                  enabled: student.userId == null,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Student email',
                    helperText: student.userId == null
                        ? 'You can change the email before the student activates the account.'
                        : 'The login email is locked after the account is activated.',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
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
              child: const Text('Save'),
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

    String newEmail = result['email']!;

    bool emailAlreadyUsed = students.any((other) {
      if (other.id == student.id) {
        return false;
      }

      return other.loginEmail?.trim().toLowerCase() == newEmail;
    });

    if (emailAlreadyUsed) {
      showMessage('Another student in this class already uses $newEmail.');
      return;
    }

    try {
      setState(() => saving = true);

      Map<String, dynamic> values = {'display_name': result['name']};

      if (student.userId == null) {
        values['login_email'] = newEmail;
      }

      await supabase.from('students').update(values).eq('id', student.id);

      await loadEverything();
      showMessage('Student updated.');
    } catch (e) {
      showMessage('Could not update student: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> showBalanceAdjustmentDialog(Student student) async {
    final TextEditingController amountBox = TextEditingController();
    final TextEditingController reasonBox = TextEditingController();

    Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Adjust ${student.name}\'s Balance'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Current balance: \$${student.balance.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: amountBox,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    hintText: 'Examples: 10 or -5',
                    helperText:
                        'Use a positive number to add money and a negative number to subtract.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonBox,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Reason',
                    hintText: 'Bonus, fine, participation, etc.',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                double? amount = double.tryParse(amountBox.text.trim());
                String reason = reasonBox.text.trim();

                if (amount == null || amount == 0 || reason.isEmpty) {
                  return;
                }

                Navigator.pop(dialogContext, {
                  'amount': amount,
                  'reason': reason,
                });
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );

    amountBox.dispose();
    reasonBox.dispose();

    if (result == null) {
      return;
    }

    await adjustBalance(
      student,
      result['amount'] as double,
      result['reason'] as String,
    );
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

  Future<void> editJob(ClassJob job) async {
    if (saving) {
      return;
    }

    final TextEditingController titleBox = TextEditingController(
      text: job.title,
    );
    final TextEditingController payBox = TextEditingController(
      text: job.pay.toStringAsFixed(2),
    );
    final TextEditingController spotsBox = TextEditingController(
      text: job.spots.toString(),
    );

    Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Job'),
          content: SizedBox(
            width: 440,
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
                  decoration: InputDecoration(
                    labelText: 'Number of positions',
                    helperText: '${job.workers} student(s) currently assigned',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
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

                if (spots < job.workers) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        'This job already has ${job.workers} assigned student(s).',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, {
                  'title': title,
                  'pay': pay,
                  'spots': spots,
                });
              },
              child: const Text('Save Changes'),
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
      setState(() => saving = true);

      await supabase
          .from('jobs')
          .update({
            'title': result['title'],
            'pay': result['pay'],
            'spots': result['spots'],
          })
          .eq('id', job.id);

      await loadEverything();
      showMessage('Job updated.');
    } catch (e) {
      showMessage('Could not update job: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> toggleJobActive(ClassJob job) async {
    if (saving) {
      return;
    }

    final bool newStatus = !job.active;

    if (!newStatus && job.workers > 0) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Close Job Listing?'),
            content: Text(
              '${job.workers} student(s) are currently assigned to '
              '"${job.title}". Closing the listing prevents new applications '
              'but keeps current assignments.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Close Listing'),
              ),
            ],
          );
        },
      );

      if (confirmed != true) {
        return;
      }
    }

    try {
      setState(() => saving = true);

      await supabase
          .from('jobs')
          .update({'active': newStatus})
          .eq('id', job.id);

      await loadEverything();

      showMessage(newStatus ? 'Job reopened.' : 'Job listing closed.');
    } catch (e) {
      showMessage('Could not update job status: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> deleteJob(ClassJob job) async {
    if (saving) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Job?'),
          content: Text(
            'Delete "${job.title}" permanently?\n\n'
            '${job.workers} student(s) are assigned to this job. '
            'They will be returned to "No job assigned". '
            'Pending and previous applications for this job will also be removed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete Job'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      setState(() => saving = true);

      await supabase
          .from('students')
          .update({'job_id': null})
          .eq('job_id', job.id);

      await supabase.from('job_applications').delete().eq('job_id', job.id);

      await supabase.from('jobs').delete().eq('id', job.id);

      await loadEverything();
      showMessage('Job deleted.');
    } catch (e) {
      showMessage('Could not delete job: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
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

  Future<void> editStoreItem(StoreItem item) async {
    if (saving) {
      return;
    }

    final TextEditingController nameBox = TextEditingController(
      text: item.name,
    );
    final TextEditingController priceBox = TextEditingController(
      text: item.price.toStringAsFixed(2),
    );

    Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Store Item'),
          content: SizedBox(
            width: 440,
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
              onPressed: () => Navigator.pop(dialogContext),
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
              child: const Text('Save Changes'),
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
      setState(() => saving = true);

      await supabase
          .from('store_items')
          .update({'name': result['name'], 'price': result['price']})
          .eq('id', item.id);

      await loadEverything();
      showMessage('Store item updated.');
    } catch (e) {
      showMessage('Could not update item: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> deleteStoreItem(StoreItem item) async {
    if (saving) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Store Item?'),
          content: Text(
            'Delete "${item.name}" permanently? '
            'Past purchase transactions will remain in transaction history.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      setState(() => saving = true);

      await supabase.from('store_items').delete().eq('id', item.id);

      await loadEverything();
      showMessage('Store item deleted.');
    } catch (e) {
      showMessage('Could not delete item: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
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

    final int employedStudents = students
        .where((student) => student.jobId != null)
        .length;

    if (employedStudents == 0) {
      showMessage('No students currently have jobs to pay.');
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Pay Classroom Jobs?'),
          content: Text(
            'This will issue a paycheck to $employedStudents student(s) '
            'based on their current job pay.\n\n'
            'Only press Pay Jobs once for the current pay period.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Pay Jobs'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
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
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  Future<void> assignJob(Student student, ClassJob? job) async {
    if (saving) {
      return;
    }

    if (job != null && !job.active && student.jobId != job.id) {
      showMessage('That job listing is closed.');
      return;
    }

    if (job != null && job.workers >= job.spots && student.jobId != job.id) {
      showMessage('That job is already full.');
      return;
    }

    try {
      setState(() => saving = true);

      await supabase
          .from('students')
          .update({'job_id': job?.id})
          .eq('id', student.id);

      if (job != null) {
        await supabase
            .from('job_applications')
            .update({'status': 'denied'})
            .eq('student_id', student.id)
            .eq('status', 'pending');
      }

      await loadEverything();
      showMessage(job == null ? 'Job removed.' : 'Job assigned.');
    } catch (e) {
      showMessage('Could not assign job: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> removeStudent(Student student) async {
    if (saving) {
      return;
    }

    final bool linkedAccount = student.userId != null;

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove Student?'),
          content: Text(
            linkedAccount
                ? 'Remove ${student.name} from this class? Their classroom record and job applications will be removed. Their Supabase login account is not deleted by the web client.'
                : 'Remove ${student.name} from this class? Their classroom record and job applications will be removed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Remove Student'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      setState(() => saving = true);

      await supabase
          .from('job_applications')
          .delete()
          .eq('student_id', student.id);

      await supabase.from('students').delete().eq('id', student.id);

      await loadEverything();

      showMessage(
        linkedAccount
            ? 'Student removed. The linked Auth account still exists and should be deleted with a server-side admin function before production.'
            : 'Student removed.',
      );
    } catch (e) {
      showMessage('Could not remove student: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> approveApplication(JobApplication application) async {
    if (saving) {
      return;
    }

    Student? student;
    ClassJob? job;

    for (Student current in students) {
      if (current.id == application.studentId) {
        student = current;
        break;
      }
    }

    for (ClassJob current in jobs) {
      if (current.id == application.jobId) {
        job = current;
        break;
      }
    }

    if (student == null || job == null) {
      showMessage('Student or job no longer exists.');
      return;
    }

    if (!job.active) {
      showMessage('That job listing is closed.');
      return;
    }

    if (job.workers >= job.spots && student.jobId != job.id) {
      showMessage('That job is already full.');
      return;
    }

    try {
      setState(() => saving = true);

      await supabase
          .from('students')
          .update({'job_id': job.id})
          .eq('id', student.id);

      await supabase
          .from('job_applications')
          .update({'status': 'approved'})
          .eq('id', application.id);

      // A student can only hold one classroom job at a time.
      await supabase
          .from('job_applications')
          .update({'status': 'denied'})
          .eq('student_id', student.id)
          .eq('status', 'pending');

      final bool fillsLastSpot =
          student.jobId == job.id || job.workers + 1 >= job.spots;

      if (fillsLastSpot) {
        await supabase
            .from('job_applications')
            .update({'status': 'denied'})
            .eq('job_id', job.id)
            .eq('status', 'pending');
      }

      // Restore the chosen application in case one of the bulk updates matched it.
      await supabase
          .from('job_applications')
          .update({'status': 'approved'})
          .eq('id', application.id);

      await loadEverything();
      showMessage('${student.name} assigned to ${job.title}.');
    } catch (e) {
      showMessage('Could not approve application: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> denyApplication(JobApplication application) async {
    if (saving) {
      return;
    }

    try {
      setState(() => saving = true);

      await supabase
          .from('job_applications')
          .update({'status': 'denied'})
          .eq('id', application.id);

      await loadEverything();
      showMessage('Application denied.');
    } catch (e) {
      showMessage('Could not deny application: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> showStudentMenu(Student student) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: 6,
              bottom: 18 + MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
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
                  Text(
                    student.userId == null
                        ? 'Account status: Invitation not activated'
                        : 'Account status: Active',
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              editStudent(student);
                            },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Student'),
                    ),
                  ),
                  if (student.userId == null && student.loginEmail != null) ...[
                    const SizedBox(height: 8),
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
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              showBalanceAdjustmentDialog(student);
                            },
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: const Text('Adjust Balance'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              showAssignJobDialog(student);
                            },
                      icon: const Icon(Icons.work_outline),
                      label: Text(
                        student.jobId == null
                            ? 'Assign Job'
                            : 'Change / Remove Job',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              removeStudent(student);
                            },
                      icon: const Icon(Icons.person_remove_outlined),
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
            width: 460,
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: const Icon(Icons.close),
                  title: const Text('No job assigned'),
                  subtitle: const Text('Remove the current job assignment'),
                  selected: student.jobId == null,
                  onTap: () {
                    Navigator.pop(dialogContext);
                    assignJob(student, null);
                  },
                ),
                const Divider(),
                ...jobs.map((job) {
                  int open = job.spots - job.workers;
                  if (open < 0) {
                    open = 0;
                  }

                  final bool isCurrent = student.jobId == job.id;
                  final bool available = (job.active && open > 0) || isCurrent;

                  return ListTile(
                    leading: Icon(
                      job.active
                          ? Icons.work_outline
                          : Icons.visibility_off_outlined,
                    ),
                    title: Text(job.title),
                    subtitle: Text(
                      '\$${job.pay.toStringAsFixed(2)} / week • '
                      '$open open • ${job.active ? 'Open' : 'Closed'}',
                    ),
                    selected: isCurrent,
                    enabled: available,
                    onTap: available
                        ? () {
                            Navigator.pop(dialogContext);
                            assignJob(student, job);
                          }
                        : null,
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> showChangePasswordDialog() async {
    final TextEditingController passwordBox = TextEditingController();
    final TextEditingController confirmBox = TextEditingController();

    final String? newPassword = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        String? localError;

        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Change Password'),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: passwordBox,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New password',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmBox,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm new password',
                      ),
                    ),
                    if (localError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        localError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    String password = passwordBox.text;
                    String confirm = confirmBox.text;

                    if (password.length < 8) {
                      updateDialog(() {
                        localError =
                            'Password must be at least 8 characters long.';
                      });
                      return;
                    }

                    if (password != confirm) {
                      updateDialog(() {
                        localError = 'Passwords do not match.';
                      });
                      return;
                    }

                    Navigator.pop(dialogContext, password);
                  },
                  child: const Text('Change Password'),
                ),
              ],
            );
          },
        );
      },
    );

    passwordBox.dispose();
    confirmBox.dispose();

    if (newPassword == null) {
      return;
    }

    try {
      setState(() => saving = true);

      await supabase.auth.updateUser(UserAttributes(password: newPassword));

      showMessage('Password changed.');
    } on AuthException catch (e) {
      showMessage('Could not change password: ${e.message}');
    } catch (e) {
      showMessage('Could not change password: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> showSettings() async {
    bool darkChoice = widget.darkMode;
    bool roundedChoice = widget.roundedCards;
    bool compactChoice = widget.compactMode;
    Color colorChoice = widget.mainColor;

    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Accent color',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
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
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () {
                                Navigator.pop(sheetContext);
                                editClassName();
                              },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Rename Class'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () {
                                Navigator.pop(sheetContext);
                                showChangePasswordDialog();
                              },
                        icon: const Icon(Icons.password_outlined),
                        label: const Text('Change My Password'),
                      ),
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

    List<JobApplication> resolved = applications
        .where((application) {
          return application.status != 'pending';
        })
        .take(8)
        .toList();

    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        return RefreshIndicator(
          onRefresh: loadEverything,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Job Board',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        ElevatedButton.icon(
                          onPressed: saving ? null : addJob,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Job'),
                        ),
                        OutlinedButton.icon(
                          onPressed: saving ? null : payJobs,
                          icon: const Icon(Icons.payments_outlined),
                          label: const Text('Pay Jobs'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (jobs.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: Text(
                            'No jobs yet. Add your first classroom job.',
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: jobs.map((job) {
                          int openSpots = job.spots - job.workers;
                          if (openSpots < 0) {
                            openSpots = 0;
                          }

                          String status;
                          IconData statusIcon;

                          if (!job.active) {
                            status = 'Closed';
                            statusIcon = Icons.visibility_off_outlined;
                          } else if (job.workers >= job.spots) {
                            status = 'Full';
                            statusIcon = Icons.lock_outline;
                          } else {
                            status = 'Open';
                            statusIcon = Icons.check_circle_outline;
                          }

                          return SizedBox(
                            width: 350,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(child: Icon(statusIcon)),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            job.title,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Chip(label: Text(status)),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text('$openSpots open positions'),
                                    Text(
                                      'Employees: ${job.workers}/${job.spots}',
                                    ),
                                    Text(
                                      'Weekly pay: \$${job.pay.toStringAsFixed(2)}',
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: saving
                                                ? null
                                                : () => editJob(job),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                            ),
                                            label: const Text('Edit'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: saving
                                                ? null
                                                : () => toggleJobActive(job),
                                            icon: Icon(
                                              job.active
                                                  ? Icons
                                                        .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                            ),
                                            label: Text(
                                              job.active ? 'Close' : 'Reopen',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: TextButton.icon(
                                        onPressed: saving
                                            ? null
                                            : () => deleteJob(job),
                                        icon: const Icon(Icons.delete_outline),
                                        label: const Text('Delete Job'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 30),
                    Text(
                      'Student Job Applications',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (pending.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No pending applications.'),
                        ),
                      )
                    else
                      ...pending.map((application) {
                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.assignment_outlined),
                            ),
                            title: Text(application.studentName),
                            subtitle: Text(
                              'Applied for ${application.jobTitle}',
                            ),
                            trailing: Wrap(
                              spacing: 8,
                              children: [
                                ElevatedButton(
                                  onPressed: saving
                                      ? null
                                      : () => approveApplication(application),
                                  child: const Text('Approve'),
                                ),
                                OutlinedButton(
                                  onPressed: saving
                                      ? null
                                      : () => denyApplication(application),
                                  child: const Text('Deny'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    if (resolved.isNotEmpty) ...[
                      const SizedBox(height: 28),
                      Text(
                        'Recent Application Decisions',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        child: Column(
                          children: resolved.map((application) {
                            final bool approved =
                                application.status == 'approved';

                            return ListTile(
                              leading: Icon(
                                approved
                                    ? Icons.check_circle_outline
                                    : Icons.cancel_outlined,
                              ),
                              title: Text(application.studentName),
                              subtitle: Text(application.jobTitle),
                              trailing: Text(
                                application.status.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget storePage() {
    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        return RefreshIndicator(
          onRefresh: loadEverything,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Classroom Store',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        ElevatedButton.icon(
                          onPressed: saving ? null : addStoreItem,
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
                            width: 350,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          child: Icon(
                                            item.inStock
                                                ? Icons.storefront_outlined
                                                : Icons
                                                      .remove_shopping_cart_outlined,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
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
                                          onChanged: saving
                                              ? null
                                              : (value) {
                                                  changeStoreStatus(
                                                    item,
                                                    value,
                                                  );
                                                },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Price: \$${item.price.toStringAsFixed(2)}',
                                    ),
                                    Text(
                                      item.inStock
                                          ? 'Available to students'
                                          : 'Hidden from purchasing',
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: saving
                                                ? null
                                                : () => editStoreItem(item),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                            ),
                                            label: const Text('Edit'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: TextButton.icon(
                                            onPressed: saving
                                                ? null
                                                : () => deleteStoreItem(item),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            label: const Text('Delete'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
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

      // claim_student_account belongs to the invitation/password-setup flow.
      // Do not invoke it during an ordinary refresh: an already-linked student
      // can be rejected by that RPC, producing a misleading "not allowed"
      // screen. Retry the normal read once instead.
      if (studentRows.isEmpty) {
        await Future.delayed(const Duration(milliseconds: 300));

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

      // Student job board: use the server-side RPC so students only receive
      // jobs that still have an opening. The RPC also returns the worker count.
      List<dynamic> jobRows = await supabase.rpc('get_student_jobs');

      List<ClassJob> loadedJobs = jobRows.map((row) {
        return ClassJob.fromMap(Map<String, dynamic>.from(row as Map));
      }).toList();

      // The available-jobs RPC intentionally hides full jobs. If this student
      // already has an assigned job, load that one separately so My Job still
      // shows the correct title even when the position is full.
      if (loadedStudent.jobId != null && loadedStudent.jobId!.isNotEmpty) {
        List<dynamic> assignedJobRows = await supabase
            .from('jobs')
            .select('id, title')
            .eq('id', loadedStudent.jobId!)
            .limit(1);

        if (assignedJobRows.isNotEmpty) {
          Map<String, dynamic> assignedJob = Map<String, dynamic>.from(
            assignedJobRows.first as Map,
          );
          loadedStudent.jobTitle =
              assignedJob['title']?.toString() ?? 'No job assigned';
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

  Future<void> changeOwnPassword(String newPassword) async {
    await supabase.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> applyForJob(dynamic job) async {
    Student? current = student;

    if (current == null) {
      return;
    }

    if (current.jobId != null && current.jobId!.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You already have a classroom job. Ask your teacher before applying for another one.',
            ),
          ),
        );
      }
      return;
    }

    if (job.active != true || job.workers >= job.spots) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This job is no longer available.')),
      );

      await loadData();
      return;
    }

    final bool duplicate = applications.any((application) {
      return application.jobId == job.id &&
          (application.status == 'pending' || application.status == 'approved');
    });

    if (duplicate) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You already applied for this job.')),
        );
      }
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application submitted for teacher review.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not apply: $e')));

      // Known prototype limitation: if a filled job is still returned by the
      // current get_student_jobs/RLS setup, the database may reject the insert.
      await loadData();
    }
  }

  Future<void> buyItem(dynamic item) async {
    Student? current = student;

    if (current == null) {
      return;
    }

    if (item.inStock != true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This item is out of stock.')),
        );
      }
      return;
    }

    if (current.balance < item.price) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You do not have enough money.')),
        );
      }
      return;
    }

    try {
      await supabase.rpc('purchase_store_item', params: {'p_item_id': item.id});

      await loadData();

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${item.name} purchased.')));
      }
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

      onChangePassword: changeOwnPassword,

      onLogout: widget.onLogout,
    );
  }
}
