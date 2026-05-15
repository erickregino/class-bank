import 'package:flutter/material.dart';

class StudentView extends StatefulWidget {
  const StudentView({
    super.key,
    required this.student,
    required this.jobs,
    required this.storeItems,
    required this.transactions,
    required this.applications,
    required this.compactMode,
    required this.onApplyForJob,
    required this.onBuyItem,
  });

  final dynamic student;
  final List<dynamic> jobs;
  final List<dynamic> storeItems;
  final List<dynamic> transactions;
  final List<Map<String, String>> applications;
  final bool compactMode;

  final Function(dynamic job) onApplyForJob;
  final Function(dynamic item) onBuyItem;

  @override
  State<StudentView> createState() => _StudentViewState();
}

class _StudentViewState extends State<StudentView> {
  int pageIndex = 0;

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

  bool alreadyApplied(dynamic job) {
    for (Map<String, String> app in widget.applications) {
      if (app['student'] == widget.student.name && app['job'] == job.title) {
        return true;
      }
    }

    return false;
  }

  int pendingApplications() {
    int count = 0;

    for (Map<String, String> app in widget.applications) {
      if (app['student'] == widget.student.name) {
        count++;
      }
    }

    return count;
  }

  List<dynamic> openJobs() {
    List<dynamic> list = [];

    for (dynamic job in widget.jobs) {
      if (job.workers < job.spots) {
        list.add(job);
      }
    }

    return list;
  }

  Widget getCurrentPage() {
    if (pageIndex == 0) {
      return accountPage();
    } else if (pageIndex == 1) {
      return jobsPage();
    } else if (pageIndex == 2) {
      return storePage();
    } else {
      return learnPage();
    }
  }

  Widget accountPage() {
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
                  Text(
                    'My Account',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'View your classroom money, job, applications, and transactions.',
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
                ],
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
            const Text('Current Balance'),
            Text(
              '\$${widget.student.balance.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 28),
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
    List<dynamic> myTransactions = [];

    for (dynamic action in widget.transactions) {
      if (action.studentName == widget.student.name) {
        myTransactions.add(action);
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
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            if (myTransactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No transactions yet')),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: myTransactions.length > 6
                    ? 6
                    : myTransactions.length,
                separatorBuilder: (context, index) {
                  return const Divider();
                },
                itemBuilder: (context, index) {
                  dynamic action = myTransactions[index];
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

  Widget jobsPage() {
    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);
        int columns = getColumns(box.maxWidth);
        double gap = 12;
        double cardWidth =
            (box.maxWidth - padding * 2 - gap * (columns - 1)) / columns;

        List<dynamic> jobs = openJobs();

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Apply for a Job',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jobs are how students earn classroom money. The teacher reviews each application.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (jobs.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('There are no open jobs right now.'),
                      ),
                    )
                  else
                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: jobs.map((job) {
                        bool applied = alreadyApplied(job);

                        return SizedBox(
                          width: cardWidth < 260 ? double.infinity : cardWidth,
                          child: studentJobCard(job, applied),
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

  Widget studentJobCard(dynamic job, bool applied) {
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
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: applied
                    ? null
                    : () {
                        widget.onApplyForJob(job);
                        setState(() {});
                      },
                child: Text(applied ? 'Application Pending' : 'Apply'),
              ),
            ),
          ],
        ),
      ),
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
                      Chip(
                        avatar: const Icon(Icons.attach_money),
                        label: Text(
                          'Balance: ${widget.student.balance.toStringAsFixed(0)}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Spend your classroom money carefully. Buying an item subtracts from your balance.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: widget.storeItems.map((item) {
                      bool canBuy =
                          item.inStock && widget.student.balance >= item.price;

                      return SizedBox(
                        width: cardWidth < 280 ? double.infinity : cardWidth,
                        child: studentStoreCard(item, canBuy),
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

  Widget studentStoreCard(dynamic item, bool canBuy) {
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
              ],
            ),
            const SizedBox(height: 12),
            Text('Price: \$${item.price.toStringAsFixed(0)}'),
            Text(item.inStock ? 'In stock' : 'Out of stock'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canBuy
                    ? () {
                        widget.onBuyItem(item);
                        setState(() {});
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
    );
  }

  Widget learnPage() {
    return LayoutBuilder(
      builder: (context, box) {
        double padding = getPadding(box.maxWidth);
        int columns = getColumns(box.maxWidth);
        double gap = 12;
        double cardWidth =
            (box.maxWidth - padding * 2 - gap * (columns - 1)) / columns;

        List<Widget> cards = [
          learningCard(
            icon: Icons.payments_outlined,
            title: 'Gross Income',
            text:
                'Gross income is the full amount you earn before anything is taken out.',
          ),
          learningCard(
            icon: Icons.receipt_long_outlined,
            title: 'Deductions',
            text:
                'Deductions are money taken away, like taxes, bills, or fines.',
          ),
          learningCard(
            icon: Icons.savings_outlined,
            title: 'Net Income',
            text:
                'Net income is what is left after deductions. This is what you can save or spend.',
          ),
        ];

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Money Basics',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This page explains simple financial literacy ideas that connect to the class bank.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: cards.map((card) {
                      return SizedBox(
                        width: cardWidth < 260 ? double.infinity : cardWidth,
                        child: card,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Example: If your job pays \$8 and you get a \$2 fine, your net income is \$6.',
                      ),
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

  Widget learningCard({
    required IconData icon,
    required String title,
    required String text,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(child: Icon(icon)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(text),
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
            title: const Text('Student Account'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text('Hello, ${widget.student.name.split(' ').last}'),
                ),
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
