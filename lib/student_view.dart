import 'package:flutter/material.dart';

class StudentView extends StatefulWidget {
  const StudentView({
    super.key,
    required this.student,
    required this.className,
    required this.jobs,
    required this.storeItems,
    required this.transactions,
    required this.applications,
    required this.compactMode,
    required this.onApplyForJob,
    required this.onBuyItem,
    required this.onRefresh,
    required this.onChangePassword,
    required this.onLogout,
  });

  final dynamic student;

  final String className;

  final List<dynamic> jobs;

  final List<dynamic> storeItems;

  final List<dynamic> transactions;

  final List<dynamic> applications;

  final bool compactMode;

  final Future<void> Function(dynamic job) onApplyForJob;

  final Future<void> Function(dynamic item) onBuyItem;

  final Future<void> Function() onRefresh;

  final Future<void> Function(String newPassword) onChangePassword;

  final VoidCallback onLogout;

  @override
  State<StudentView> createState() {
    return _StudentViewState();
  }
}

class _StudentViewState extends State<StudentView> {
  int pageIndex = 0;

  bool working = false;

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
    if (width > 1000) {
      return 3;
    }

    if (width > 650) {
      return 2;
    }

    return 1;
  }

  bool alreadyApplied(dynamic job) {
    for (dynamic application in widget.applications) {
      if (application.studentId == widget.student.id &&
          application.jobId == job.id &&
          (application.status == 'pending' ||
              application.status == 'approved')) {
        return true;
      }
    }

    return false;
  }

  int pendingApplications() {
    int total = 0;

    for (dynamic application in widget.applications) {
      if (application.studentId == widget.student.id &&
          application.status == 'pending') {
        total++;
      }
    }

    return total;
  }

  List<dynamic> getOpenJobs() {
    List<dynamic> result = [];

    for (dynamic job in widget.jobs) {
      if (job.active == true && job.workers < job.spots) {
        result.add(job);
      }
    }

    return result;
  }

  Future<void> showChangePasswordDialog() async {
    if (working) {
      return;
    }

    final TextEditingController passwordBox = TextEditingController();
    final TextEditingController confirmBox = TextEditingController();

    String? newPassword = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        String? localError;

        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Change Password'),
              content: SizedBox(
                width: 430,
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

    setState(() => working = true);

    try {
      await widget.onChangePassword(newPassword);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Password changed.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change password: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => working = false);
      }
    }
  }

  Widget applicationHistoryCard() {
    List<dynamic> mine = widget.applications.where((application) {
      return application.studentId == widget.student.id;
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Job Applications',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (mine.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No job applications yet.')),
              )
            else
              ...mine.take(8).map((application) {
                IconData icon;
                String status = application.status.toString();

                if (status == 'approved') {
                  icon = Icons.check_circle_outline;
                } else if (status == 'denied') {
                  icon = Icons.cancel_outlined;
                } else {
                  icon = Icons.schedule_outlined;
                }

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon),
                  title: Text(application.jobTitle),
                  subtitle: Text(status.toUpperCase()),
                );
              }),
          ],
        ),
      ),
    );
  }

  Future<void> refresh() async {
    setState(() {
      working = true;
    });

    await widget.onRefresh();

    if (mounted) {
      setState(() {
        working = false;
      });
    }
  }

  Widget currentPage() {
    if (pageIndex == 0) {
      return accountPage();
    }

    if (pageIndex == 1) {
      return jobsPage();
    }

    if (pageIndex == 2) {
      return storePage();
    }

    return learnPage();
  }

  Widget accountPage() {
    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        bool wide = box.maxWidth > 1000;

        return RefreshIndicator(
          onRefresh: refresh,

          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),

            padding: EdgeInsets.all(padding),

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1250),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'My Account',

                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      widget.className,

                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Expanded(child: balanceCard()),

                          const SizedBox(width: 16),

                          Expanded(child: transactionCard()),
                        ],
                      )
                    else
                      Column(
                        children: [
                          balanceCard(),

                          const SizedBox(height: 16),

                          transactionCard(),
                        ],
                      ),

                    const SizedBox(height: 16),

                    applicationHistoryCard(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget balanceCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Current Balance',

              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              '\$${widget.student.balance.toStringAsFixed(2)}',

              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),

            const Divider(height: 30),

            ListTile(
              contentPadding: EdgeInsets.zero,

              leading: const Icon(Icons.work_outline),

              title: const Text('My Job'),

              subtitle: Text(widget.student.jobTitle),
            ),

            ListTile(
              contentPadding: EdgeInsets.zero,

              leading: const Icon(Icons.assignment_outlined),

              title: const Text('Pending Applications'),

              subtitle: Text(
                '${pendingApplications()} waiting for teacher review',
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 10,
              runSpacing: 10,

              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      pageIndex = 1;
                    });
                  },

                  icon: const Icon(Icons.work_outline),

                  label: const Text('Apply for Jobs'),
                ),

                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      pageIndex = 2;
                    });
                  },

                  icon: const Icon(Icons.storefront_outlined),

                  label: const Text('Open Store'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget transactionCard() {
    List<dynamic> mine = [];

    for (dynamic transaction in widget.transactions) {
      if (transaction.studentId == widget.student.id) {
        mine.add(transaction);
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'My Recent Transactions',

              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            if (mine.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),

                child: Center(child: Text('No transactions yet.')),
              )
            else
              ...mine.take(8).map((transaction) {
                bool positive = transaction.amount >= 0;

                return ListTile(
                  contentPadding: EdgeInsets.zero,

                  leading: CircleAvatar(
                    child: Icon(positive ? Icons.add : Icons.remove),
                  ),

                  title: Text(transaction.title),

                  trailing: Text(
                    '${positive ? '+' : '-'}\$${transaction.amount.abs().toStringAsFixed(2)}',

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
    List<dynamic> jobs = getOpenJobs();
    final bool alreadyEmployed =
        widget.student.jobId != null &&
        widget.student.jobId.toString().isNotEmpty;

    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        return RefreshIndicator(
          onRefresh: refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(padding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1250),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Apply for a Job',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      alreadyEmployed
                          ? 'You already have a classroom job. Ask your teacher to change or remove it before applying for another.'
                          : 'Jobs allow you to earn classroom money. Your teacher reviews each application.',
                    ),
                    const SizedBox(height: 16),
                    if (jobs.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: Text('There are no open jobs right now.'),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: jobs.map((job) {
                          bool applied = alreadyApplied(job);
                          int open = job.spots - job.workers;
                          if (open < 0) {
                            open = 0;
                          }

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
                                        const CircleAvatar(
                                          child: Icon(Icons.work_outline),
                                        ),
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
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text('$open open positions'),
                                    Text(
                                      'Weekly pay: \$${job.pay.toStringAsFixed(2)}',
                                    ),
                                    const SizedBox(height: 14),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed:
                                            applied ||
                                                working ||
                                                alreadyEmployed
                                            ? null
                                            : () async {
                                                setState(() {
                                                  working = true;
                                                });

                                                await widget.onApplyForJob(job);

                                                if (mounted) {
                                                  setState(() {
                                                    working = false;
                                                  });
                                                }
                                              },
                                        child: Text(
                                          alreadyEmployed
                                              ? 'Already Employed'
                                              : applied
                                              ? 'Application Submitted'
                                              : 'Apply',
                                        ),
                                      ),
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

  Widget storePage() {
    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);

        return RefreshIndicator(
          onRefresh: refresh,

          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),

            padding: EdgeInsets.all(padding),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Wrap(
                  spacing: 12,

                  children: [
                    Text(
                      'Classroom Store',

                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),

                    Chip(
                      avatar: const Icon(Icons.attach_money),

                      label: Text(
                        'Balance: \$${widget.student.balance.toStringAsFixed(2)}',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                if (widget.storeItems.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(30),

                      child: Text('The classroom store is empty.'),
                    ),
                  )
                else
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,

                    children: widget.storeItems.map((item) {
                      bool canBuy =
                          item.inStock && widget.student.balance >= item.price;

                      return SizedBox(
                        width: 330,

                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  item.name,

                                  style: const TextStyle(
                                    fontSize: 18,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  'Price: \$${item.price.toStringAsFixed(2)}',
                                ),

                                Text(
                                  item.inStock ? 'In stock' : 'Out of stock',
                                ),

                                const SizedBox(height: 14),

                                SizedBox(
                                  width: double.infinity,

                                  child: ElevatedButton(
                                    onPressed: canBuy && !working
                                        ? () async {
                                            bool?
                                            confirm = await showDialog<bool>(
                                              context: context,

                                              builder: (dialogContext) {
                                                return AlertDialog(
                                                  title: const Text(
                                                    'Confirm Purchase',
                                                  ),

                                                  content: Text(
                                                    'Buy ${item.name} for \$${item.price.toStringAsFixed(2)}?',
                                                  ),

                                                  actions: [
                                                    TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(
                                                          dialogContext,
                                                          false,
                                                        );
                                                      },

                                                      child: const Text(
                                                        'Cancel',
                                                      ),
                                                    ),

                                                    ElevatedButton(
                                                      onPressed: () {
                                                        Navigator.pop(
                                                          dialogContext,
                                                          true,
                                                        );
                                                      },

                                                      child: const Text('Buy'),
                                                    ),
                                                  ],
                                                );
                                              },
                                            );

                                            if (confirm != true) {
                                              return;
                                            }

                                            setState(() {
                                              working = true;
                                            });

                                            await widget.onBuyItem(item);

                                            if (mounted) {
                                              setState(() {
                                                working = false;
                                              });
                                            }
                                          }
                                        : null,

                                    child: Text(
                                      !item.inStock
                                          ? 'Out of Stock'
                                          : canBuy
                                          ? 'Buy Item'
                                          : 'Not Enough Money',
                                    ),
                                  ),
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
        );
      },
    );
  }

  Widget learnPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Money Basics',

            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          learningCard(
            Icons.payments_outlined,
            'Gross Income',
            'Gross income is the full amount you earn before deductions.',
          ),

          const SizedBox(height: 12),

          learningCard(
            Icons.receipt_long_outlined,
            'Deductions',
            'Deductions are amounts taken away, such as classroom taxes, bills, or fines.',
          ),

          const SizedBox(height: 12),

          learningCard(
            Icons.savings_outlined,
            'Net Income',
            'Net income is what remains after deductions.',
          ),

          const SizedBox(height: 12),

          learningCard(
            Icons.account_balance_wallet_outlined,
            'Saving',
            'Saving means keeping some of your money instead of spending everything immediately.',
          ),
        ],
      ),
    );
  }

  Widget learningCard(IconData icon, String title, String text) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            CircleAvatar(child: Icon(icon)),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        bool wide = box.maxWidth > 900;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.className),

            actions: [
              IconButton(
                tooltip: 'Refresh',

                onPressed: working ? null : refresh,

                icon: const Icon(Icons.refresh),
              ),

              IconButton(
                tooltip: 'Change password',

                onPressed: working ? null : showChangePasswordDialog,

                icon: const Icon(Icons.password_outlined),
              ),

              TextButton.icon(
                onPressed: widget.onLogout,

                icon: const Icon(Icons.logout),

                label: const Text('Logout'),
              ),

              Padding(
                padding: const EdgeInsets.only(right: 16),

                child: Center(child: Text('Hello, ${widget.student.name}')),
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
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      label: Text('Account'),
                    ),

                    NavigationRailDestination(
                      icon: Icon(Icons.work_outline),
                      label: Text('Jobs'),
                    ),

                    NavigationRailDestination(
                      icon: Icon(Icons.storefront_outlined),
                      label: Text('Store'),
                    ),

                    NavigationRailDestination(
                      icon: Icon(Icons.lightbulb_outline),
                      label: Text('Learn'),
                    ),
                  ],
                ),

              Expanded(child: currentPage()),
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
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      label: 'Account',
                    ),

                    NavigationDestination(
                      icon: Icon(Icons.work_outline),
                      label: 'Jobs',
                    ),

                    NavigationDestination(
                      icon: Icon(Icons.storefront_outlined),
                      label: 'Store',
                    ),

                    NavigationDestination(
                      icon: Icon(Icons.lightbulb_outline),
                      label: 'Learn',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
