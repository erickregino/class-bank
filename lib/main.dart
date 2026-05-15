import 'package:flutter/material.dart';
import 'student_view.dart';

void main() {
  runApp(const ClassBankApp());
}

class Student {
  Student({
    required this.name,
    this.balance = 0,
    this.jobTitle = 'No job assigned',
  });

  String name;
  double balance;
  String jobTitle;
}

class ClassJob {
  ClassJob({
    required this.title,
    required this.pay,
    required this.spots,
    this.workers = 0,
  });

  String title;
  double pay;
  int spots;
  int workers;
}

class StoreItem {
  StoreItem({required this.name, required this.price, this.inStock = true});

  String name;
  double price;
  bool inStock;
}

class MoneyAction {
  MoneyAction({
    required this.studentName,
    required this.title,
    required this.amount,
  });

  String studentName;
  String title;
  double amount;
}

class ClassBankApp extends StatefulWidget {
  const ClassBankApp({super.key});

  @override
  State<ClassBankApp> createState() => _ClassBankAppState();
}

class _ClassBankAppState extends State<ClassBankApp> {
  bool darkMode = true;
  bool roundedCards = true;
  bool compactMode = false;
  Color mainColor = Colors.deepOrange;

  ThemeData getTheme() {
    ColorScheme colors = ColorScheme.fromSeed(
      seedColor: mainColor,
      brightness: darkMode ? Brightness.dark : Brightness.light,
    );

    double radius = roundedCards ? 18 : 4;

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
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
      ),
    );
  }

  void changeDarkMode(bool value) {
    setState(() {
      darkMode = value;
    });
  }

  void changeRoundedCards(bool value) {
    setState(() {
      roundedCards = value;
    });
  }

  void changeCompactMode(bool value) {
    setState(() {
      compactMode = value;
    });
  }

  void changeColor(Color color) {
    setState(() {
      mainColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Class Bank',
      theme: getTheme(),
      home: TeacherPage(
        darkMode: darkMode,
        roundedCards: roundedCards,
        compactMode: compactMode,
        mainColor: mainColor,
        onDarkModeChanged: changeDarkMode,
        onRoundedChanged: changeRoundedCards,
        onCompactChanged: changeCompactMode,
        onColorChanged: changeColor,
      ),
    );
  }
}

class TeacherPage extends StatefulWidget {
  const TeacherPage({
    super.key,
    required this.darkMode,
    required this.roundedCards,
    required this.compactMode,
    required this.mainColor,
    required this.onDarkModeChanged,
    required this.onRoundedChanged,
    required this.onCompactChanged,
    required this.onColorChanged,
  });

  final bool darkMode;
  final bool roundedCards;
  final bool compactMode;
  final Color mainColor;

  final Function(bool) onDarkModeChanged;
  final Function(bool) onRoundedChanged;
  final Function(bool) onCompactChanged;
  final Function(Color) onColorChanged;

  @override
  State<TeacherPage> createState() => _TeacherPageState();
}

class _TeacherPageState extends State<TeacherPage> {
  int pageIndex = 0;

  List<Student> students = [
    Student(name: 'Student One', balance: 20),
    Student(name: 'Student Two', balance: 12),
    Student(name: 'Student Three', balance: 8),
    Student(name: 'Student Four', balance: 0),
    Student(name: 'Student Five', balance: 5),
    Student(name: 'Student Six', balance: 16),
  ];

  List<ClassJob> jobs = [
    ClassJob(title: 'Backpack hanger', pay: 5, spots: 1),
    ClassJob(title: 'Bank teller', pay: 8, spots: 1),
    ClassJob(title: 'Carpet fixer', pay: 6, spots: 1),
    ClassJob(title: 'Bookshelf organizer', pay: 7, spots: 1),
    ClassJob(title: 'Chair stacker', pay: 5, spots: 2),
    ClassJob(title: 'Classroom sweeper', pay: 6, spots: 2),
  ];

  List<StoreItem> storeItems = [
    StoreItem(name: 'Homework Pass', price: 15),
    StoreItem(name: 'Pencil', price: 5),
    StoreItem(name: 'Sticker Pack', price: 8),
    StoreItem(name: 'Choose Seat For A Day', price: 20),
  ];

  List<MoneyAction> transactions = [
    MoneyAction(
      studentName: 'Student One',
      title: 'Starting balance',
      amount: 20,
    ),
    MoneyAction(
      studentName: 'Student Two',
      title: 'Starting balance',
      amount: 12,
    ),
  ];

  List<Map<String, String>> jobApplications = [
    {'student': 'Student One', 'job': 'Bank teller'},
    {'student': 'Student Three', 'job': 'Chair stacker'},
  ];

  double getPadding(double width) {
    if (widget.compactMode) return 12;
    if (width > 1000) return 28;
    if (width > 700) return 20;
    return 14;
  }

  int getColumns(double width) {
    if (width > 1000) return 3;
    if (width > 650) return 2;
    return 1;
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void addMoney(Student student, double amount, String title) {
    setState(() {
      student.balance += amount;

      transactions.insert(
        0,
        MoneyAction(studentName: student.name, title: title, amount: amount),
      );
    });
  }

  void takeMoney(Student student, double amount, String title) {
    setState(() {
      student.balance -= amount;

      transactions.insert(
        0,
        MoneyAction(studentName: student.name, title: title, amount: -amount),
      );
    });
  }

  void buyItem(Student student, StoreItem item) {
    if (!item.inStock) {
      showMessage('This item is out of stock.');
      return;
    }

    if (student.balance < item.price) {
      showMessage('Not enough money.');
      return;
    }

    setState(() {
      student.balance -= item.price;

      transactions.insert(
        0,
        MoneyAction(
          studentName: student.name,
          title: 'Bought ${item.name}',
          amount: -item.price,
        ),
      );
    });

    showMessage('${student.name} bought ${item.name}.');
  }

  void applyForJob(Student student, ClassJob job) {
    bool alreadyApplied = false;

    for (Map<String, String> app in jobApplications) {
      if (app['student'] == student.name && app['job'] == job.title) {
        alreadyApplied = true;
      }
    }

    if (alreadyApplied) {
      showMessage('You already applied for this job.');
      return;
    }

    if (job.workers >= job.spots) {
      showMessage('This job is full.');
      return;
    }

    setState(() {
      jobApplications.add({'student': student.name, 'job': job.title});
    });

    showMessage('${student.name} applied for ${job.title}.');
  }

  void payJobs() {
    setState(() {
      for (Student student in students) {
        if (student.jobTitle != 'No job assigned') {
          for (ClassJob job in jobs) {
            if (job.title == student.jobTitle) {
              student.balance += job.pay;

              transactions.insert(
                0,
                MoneyAction(
                  studentName: student.name,
                  title: 'Job paycheck',
                  amount: job.pay,
                ),
              );
            }
          }
        }
      }
    });
  }

  void assignJob(Student student, ClassJob newJob) {
    if (newJob.workers >= newJob.spots) {
      showMessage('That job is already full.');
      return;
    }

    setState(() {
      if (student.jobTitle != 'No job assigned') {
        for (ClassJob oldJob in jobs) {
          if (oldJob.title == student.jobTitle && oldJob.workers > 0) {
            oldJob.workers--;
          }
        }
      }

      student.jobTitle = newJob.title;
      newJob.workers++;

      transactions.insert(
        0,
        MoneyAction(
          studentName: student.name,
          title: 'Assigned job: ${newJob.title}',
          amount: 0,
        ),
      );
    });
  }

  void approveApplication(int index) {
    String studentName = jobApplications[index]['student'] ?? '';
    String jobName = jobApplications[index]['job'] ?? '';

    Student? pickedStudent;
    ClassJob? pickedJob;

    for (Student student in students) {
      if (student.name == studentName) {
        pickedStudent = student;
      }
    }

    for (ClassJob job in jobs) {
      if (job.title == jobName) {
        pickedJob = job;
      }
    }

    if (pickedStudent != null && pickedJob != null) {
      assignJob(pickedStudent, pickedJob);
    }

    setState(() {
      jobApplications.removeAt(index);
    });
  }

  void denyApplication(int index) {
    setState(() {
      jobApplications.removeAt(index);
    });
  }

  Future<void> showAddStudentBox() async {
    TextEditingController nameBox = TextEditingController();

    await showDialog(
      context: context,
      builder: (boxContext) {
        return AlertDialog(
          title: const Text('Add Student'),
          content: TextField(
            controller: nameBox,
            decoration: const InputDecoration(labelText: 'Student name'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(boxContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                String name = nameBox.text.trim();

                if (name.isNotEmpty) {
                  setState(() {
                    students.add(Student(name: name));
                  });

                  Navigator.pop(boxContext);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> showAddJobBox() async {
    TextEditingController titleBox = TextEditingController();
    TextEditingController payBox = TextEditingController();
    TextEditingController spotsBox = TextEditingController();

    await showDialog(
      context: context,
      builder: (boxContext) {
        return AlertDialog(
          title: const Text('Add Job'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleBox,
                decoration: const InputDecoration(labelText: 'Job title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: payBox,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pay'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: spotsBox,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Open spots'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(boxContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                String title = titleBox.text.trim();
                double pay = double.tryParse(payBox.text) ?? 0;
                int spots = int.tryParse(spotsBox.text) ?? 1;

                if (title.isNotEmpty) {
                  setState(() {
                    jobs.add(ClassJob(title: title, pay: pay, spots: spots));
                  });

                  Navigator.pop(boxContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> showAddStoreItemBox() async {
    TextEditingController nameBox = TextEditingController();
    TextEditingController priceBox = TextEditingController();

    await showDialog(
      context: context,
      builder: (boxContext) {
        return AlertDialog(
          title: const Text('Add Store Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameBox,
                decoration: const InputDecoration(labelText: 'Item name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceBox,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(boxContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                String name = nameBox.text.trim();
                double price = double.tryParse(priceBox.text) ?? 0;

                if (name.isNotEmpty) {
                  setState(() {
                    storeItems.add(StoreItem(name: name, price: price));
                  });

                  Navigator.pop(boxContext);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> showStudentMenu(Student student) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (boxContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              runSpacing: 12,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    'Balance: \$${student.balance.toStringAsFixed(0)}',
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(boxContext);
                      addMoney(student, 10, 'Bonus');
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Give +10 Bonus'),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(boxContext);
                      takeMoney(student, 5, 'Fine');
                    },
                    icon: const Icon(Icons.remove),
                    label: const Text('Give -5 Fine'),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(boxContext);
                      showAssignJobBox(student);
                    },
                    icon: const Icon(Icons.work_outline),
                    label: const Text('Assign Job'),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(boxContext);

                      setState(() {
                        students.remove(student);
                      });
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove Student'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> showAssignJobBox(Student student) async {
    await showDialog(
      context: context,
      builder: (boxContext) {
        return AlertDialog(
          title: Text('Assign Job to ${student.name}'),
          content: SizedBox(
            width: 400,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                ClassJob job = jobs[index];
                int openSpots = job.spots - job.workers;

                return ListTile(
                  leading: const Icon(Icons.work_outline),
                  title: Text(job.title),
                  subtitle: Text(
                    'Pay: \$${job.pay.toStringAsFixed(0)}    Open: $openSpots',
                  ),
                  onTap: () {
                    Navigator.pop(boxContext);
                    assignJob(student, job);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> showStudentLoginBox() async {
    if (students.isEmpty) {
      showMessage('Add a student first.');
      return;
    }

    Student pickedStudent = students.first;
    TextEditingController passwordBox = TextEditingController(text: '1234');

    await showDialog(
      context: context,
      builder: (boxContext) {
        return StatefulBuilder(
          builder: (context, updateBox) {
            return AlertDialog(
              title: const Text('Student Login'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Student>(
                    value: pickedStudent,
                    decoration: const InputDecoration(
                      labelText: 'Student account',
                    ),
                    items: students.map((student) {
                      return DropdownMenuItem(
                        value: student,
                        child: Text(student.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        updateBox(() {
                          pickedStudent = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordBox,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(boxContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (passwordBox.text.trim() == '1234') {
                      Navigator.pop(boxContext);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return StudentView(
                              student: pickedStudent,
                              jobs: jobs,
                              storeItems: storeItems,
                              transactions: transactions,
                              applications: jobApplications,
                              compactMode: widget.compactMode,
                              onApplyForJob: (job) {
                                applyForJob(pickedStudent, job);
                              },
                              onBuyItem: (item) {
                                buyItem(pickedStudent, item);
                              },
                            );
                          },
                        ),
                      );
                    } else {
                      showMessage('Incorrect password.');
                    }
                  },
                  child: const Text('Login'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> showSettingsBox() async {
    bool darkChoice = widget.darkMode;
    bool roundedChoice = widget.roundedCards;
    bool compactChoice = widget.compactMode;
    Color colorChoice = widget.mainColor;

    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (boxContext) {
        return StatefulBuilder(
          builder: (context, updateBox) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: SingleChildScrollView(
                  child: Wrap(
                    runSpacing: 12,
                    children: [
                      const SizedBox(
                        width: double.infinity,
                        child: Text(
                          'Display Settings',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Dark mode'),
                        value: darkChoice,
                        onChanged: (value) {
                          updateBox(() {
                            darkChoice = value;
                          });

                          widget.onDarkModeChanged(value);
                        },
                      ),
                      SwitchListTile(
                        title: const Text('Rounded cards'),
                        value: roundedChoice,
                        onChanged: (value) {
                          updateBox(() {
                            roundedChoice = value;
                          });

                          widget.onRoundedChanged(value);
                        },
                      ),
                      SwitchListTile(
                        title: const Text('Compact layout'),
                        value: compactChoice,
                        onChanged: (value) {
                          updateBox(() {
                            compactChoice = value;
                          });

                          widget.onCompactChanged(value);
                        },
                      ),
                      const SizedBox(
                        width: double.infinity,
                        child: Text('Accent color'),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Green'),
                            selected: colorChoice == Colors.green,
                            onSelected: (value) {
                              updateBox(() {
                                colorChoice = Colors.green;
                              });

                              widget.onColorChanged(Colors.green);
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Blue'),
                            selected: colorChoice == Colors.blue,
                            onSelected: (value) {
                              updateBox(() {
                                colorChoice = Colors.blue;
                              });

                              widget.onColorChanged(Colors.blue);
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Purple'),
                            selected: colorChoice == Colors.purple,
                            onSelected: (value) {
                              updateBox(() {
                                colorChoice = Colors.purple;
                              });

                              widget.onColorChanged(Colors.purple);
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Orange'),
                            selected: colorChoice == Colors.deepOrange,
                            onSelected: (value) {
                              updateBox(() {
                                colorChoice = Colors.deepOrange;
                              });

                              widget.onColorChanged(Colors.deepOrange);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget getCurrentPage() {
    if (pageIndex == 0) {
      return teacherDashboard();
    } else if (pageIndex == 1) {
      return jobsPage();
    } else {
      return storePage();
    }
  }

  Widget teacherDashboard() {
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
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Teacher Dashboard',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton.icon(
                        onPressed: showAddStudentBox,
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('Add Student'),
                      ),
                      ElevatedButton.icon(
                        onPressed: payJobs,
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('Pay Jobs'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, statBox) {
                      int columns = box.maxWidth > 800 ? 4 : 2;
                      double gap = 12;
                      double width =
                          (statBox.maxWidth - (gap * (columns - 1))) / columns;

                      double classMoney = 0;

                      for (Student student in students) {
                        classMoney += student.balance;
                      }

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          SizedBox(
                            width: width,
                            child: StatCard(
                              title: 'Students',
                              value: '${students.length}',
                              icon: Icons.groups_outlined,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: StatCard(
                              title: 'Jobs',
                              value: '${jobs.length}',
                              icon: Icons.work_outline,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: StatCard(
                              title: 'Applications',
                              value: '${jobApplications.length}',
                              icon: Icons.assignment_outlined,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: StatCard(
                              title: 'Class Money',
                              value: '\$${classMoney.toStringAsFixed(0)}',
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              ToDoCard(applications: jobApplications),
                              const SizedBox(height: 16),
                              TransactionCard(transactions: transactions),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 7,
                          child: StudentListCard(
                            students: students,
                            onTap: showStudentMenu,
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        ToDoCard(applications: jobApplications),
                        const SizedBox(height: 16),
                        TransactionCard(transactions: transactions),
                        const SizedBox(height: 16),
                        StudentListCard(
                          students: students,
                          onTap: showStudentMenu,
                        ),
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

  Widget jobsPage() {
    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);
        int columns = getColumns(box.maxWidth);
        double gap = 12;
        double cardWidth =
            (box.maxWidth - padding * 2 - gap * (columns - 1)) / columns;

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
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Job Board',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton.icon(
                        onPressed: showAddJobBox,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Job'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: jobs.map((job) {
                      return SizedBox(
                        width: cardWidth < 260 ? double.infinity : cardWidth,
                        child: JobCard(job: job),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Student Job Applications',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (jobApplications.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('There are no job applications right now.'),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: jobApplications.length,
                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 8);
                      },
                      itemBuilder: (context, index) {
                        Map<String, String> app = jobApplications[index];

                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.assignment_ind_outlined),
                            title: Text(app['student'] ?? ''),
                            subtitle: Text('Applied for ${app['job'] ?? ''}'),
                            trailing: Wrap(
                              spacing: 8,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    approveApplication(index);
                                  },
                                  child: const Text('Approve'),
                                ),
                                OutlinedButton(
                                  onPressed: () {
                                    denyApplication(index);
                                  },
                                  child: const Text('Deny'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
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
        int columns = getColumns(box.maxWidth);
        double gap = 12;
        double cardWidth =
            (box.maxWidth - padding * 2 - gap * (columns - 1)) / columns;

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
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Classroom Store',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton.icon(
                        onPressed: showAddStoreItemBox,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Item'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: storeItems.map((item) {
                      return SizedBox(
                        width: cardWidth < 280 ? double.infinity : cardWidth,
                        child: StoreItemCard(
                          item: item,
                          onSwitch: () {
                            setState(() {
                              item.inStock = !item.inStock;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        bool wide = box.maxWidth > 900;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              pageIndex == 0
                  ? 'Dashboard'
                  : pageIndex == 1
                  ? 'Jobs'
                  : 'Store',
            ),
            actions: [
              IconButton(
                tooltip: 'Student Login',
                onPressed: showStudentLoginBox,
                icon: const Icon(Icons.school_outlined),
              ),
              IconButton(
                tooltip: 'Settings',
                onPressed: showSettingsBox,
                icon: const Icon(Icons.settings_outlined),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 16),
                child: Center(child: Text('Hello, Teacher')),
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
              Expanded(child: getCurrentPage()),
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
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(child: Icon(icon)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ToDoCard extends StatelessWidget {
  const ToDoCard({super.key, required this.applications});

  final List<Map<String, String>> applications;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'To Do',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            if (applications.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No pending tasks')),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: applications.length,
                separatorBuilder: (context, index) {
                  return const Divider();
                },
                itemBuilder: (context, index) {
                  Map<String, String> app = applications[index];

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.assignment_outlined),
                    title: Text('${app['student']} applied for a job'),
                    subtitle: Text(app['job'] ?? ''),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class TransactionCard extends StatelessWidget {
  const TransactionCard({super.key, required this.transactions});

  final List<MoneyAction> transactions;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            if (transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No transactions yet')),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length > 6 ? 6 : transactions.length,
                separatorBuilder: (context, index) {
                  return const Divider();
                },
                itemBuilder: (context, index) {
                  MoneyAction action = transactions[index];
                  bool positive = action.amount >= 0;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: positive
                          ? Colors.green.withOpacity(.2)
                          : Colors.red.withOpacity(.2),
                      child: Icon(
                        positive ? Icons.add : Icons.remove,
                        color: positive ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(action.title),
                    subtitle: Text(action.studentName),
                    trailing: Text(
                      '${positive ? '+' : '-'}\$${action.amount.abs().toStringAsFixed(0)}',
                      style: TextStyle(
                        color: positive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class StudentListCard extends StatelessWidget {
  const StudentListCard({
    super.key,
    required this.students,
    required this.onTap,
  });

  final List<Student> students;
  final Function(Student) onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Class Overview',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: students.length,
              separatorBuilder: (context, index) {
                return const Divider();
              },
              itemBuilder: (context, index) {
                Student student = students[index];

                return ListTile(
                  onTap: () => onTap(student),
                  leading: Text('${index + 1}.'),
                  title: Text(student.name),
                  subtitle: Text(student.jobTitle),
                  trailing: Text(
                    '\$${student.balance.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job});

  final ClassJob job;

  @override
  Widget build(BuildContext context) {
    int openSpots = job.spots - job.workers;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.work_outline)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    job.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('$openSpots open positions'),
            Text('Employees: ${job.workers} / ${job.spots}'),
            Text('Weekly pay: \$${job.pay.toStringAsFixed(0)}'),
          ],
        ),
      ),
    );
  }
}

class StoreItemCard extends StatelessWidget {
  const StoreItemCard({super.key, required this.item, required this.onSwitch});

  final StoreItem item;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.shopping_bag_outlined)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                Switch(
                  value: item.inStock,
                  onChanged: (value) {
                    onSwitch();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Price: \$${item.price.toStringAsFixed(0)}'),
            Text(item.inStock ? 'In stock' : 'Out of stock'),
          ],
        ),
      ),
    );
  }
}
