import 'package:flutter/material.dart';

void main() => runApp(const FactoryApp());

class FactoryApp extends StatelessWidget {
  const FactoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Factory Dashboard',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xfff4f6f8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff263238)),
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int page = 0;
  int production = 8240;
  int workers = 186;
  String search = '';

  final machines = [
    {'name': 'CNC Machine A1', 'status': 'Running', 'progress': .92},
    {'name': 'Assembly Line 02', 'status': 'Running', 'progress': .86},
    {'name': 'Press Machine B4', 'status': 'Maintenance', 'progress': .42},
    {'name': 'Packaging Unit 03', 'status': 'Idle', 'progress': .65},
  ];

  final inventory = [
    {'name': 'Steel Sheets', 'qty': 820, 'unit': 'pcs', 'status': 'Good'},
    {'name': 'Aluminum Rolls', 'qty': 145, 'unit': 'rolls', 'status': 'Low'},
    {'name': 'Copper Wire', 'qty': 520, 'unit': 'kg', 'status': 'Good'},
    {'name': 'Plastic Parts', 'qty': 72, 'unit': 'boxes', 'status': 'Critical'},
  ];

  final orders = [
    {'id': '#1024', 'client': 'Nova Industries', 'items': 240, 'status': 'Completed'},
    {'id': '#1025', 'client': 'Prime Tech', 'items': 180, 'status': 'Processing'},
    {'id': '#1026', 'client': 'Urban Works', 'items': 320, 'status': 'Pending'},
    {'id': '#1027', 'client': 'Vertex Ltd', 'items': 150, 'status': 'Completed'},
  ];

  Color statusColor(String s) {
    if (s == 'Running' || s == 'Completed' || s == 'Good') return Colors.green;
    if (s == 'Maintenance' || s == 'Critical') return Colors.red;
    return Colors.orange;
  }

  void addProduction() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Production'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Production units',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text) ?? 0;
              setState(() => production += value);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void addOrder() {
    final client = TextEditingController();
    final items = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: client,
              decoration: const InputDecoration(
                labelText: 'Client name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: items,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of items',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (client.text.trim().isEmpty) return;

              setState(() {
                orders.insert(0, {
                  'id': '#${1000 + orders.length + 1}',
                  'client': client.text.trim(),
                  'items': int.tryParse(items.text) ?? 0,
                  'status': 'Pending',
                });
              });

              Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void updateMachine(int index) {
    final current = machines[index]['status'].toString();

    final next = current == 'Running'
        ? 'Idle'
        : current == 'Idle'
        ? 'Maintenance'
        : 'Running';

    setState(() {
      machines[index]['status'] = next;
      machines[index]['progress'] =
      next == 'Running' ? .90 : next == 'Idle' ? .60 : .40;
    });
  }

  void updateInventory(int index) {
    final controller = TextEditingController(
      text: inventory[index]['qty'].toString(),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Update ${inventory[index]['name']}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Quantity',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final q = int.tryParse(controller.text) ?? 0;

              setState(() {
                inventory[index]['qty'] = q;
                inventory[index]['status'] =
                q <= 80 ? 'Critical' : q <= 200 ? 'Low' : 'Good';
              });

              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final desktop = box.maxWidth >= 850;

        return Scaffold(
          drawer: desktop ? null : Drawer(child: sidebar()),
          body: SafeArea(
            child: Row(
              children: [
                if (desktop) SizedBox(width: 230, child: sidebar()),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(desktop ? 28 : 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        header(desktop),
                        const SizedBox(height: 24),
                        statCards(desktop),
                        const SizedBox(height: 20),
                        if (desktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: productionCard()),
                              const SizedBox(width: 18),
                              Expanded(child: machineCard()),
                            ],
                          )
                        else
                          Column(
                            children: [
                              productionCard(),
                              const SizedBox(height: 18),
                              machineCard(),
                            ],
                          ),
                        const SizedBox(height: 18),
                        if (desktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: inventoryCard()),
                              const SizedBox(width: 18),
                              Expanded(child: ordersCard()),
                            ],
                          )
                        else
                          Column(
                            children: [
                              inventoryCard(),
                              const SizedBox(height: 18),
                              ordersCard(),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget sidebar() {
    return Container(
      color: const Color(0xff172027),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.factory, color: Colors.white, size: 30),
              SizedBox(width: 10),
              Text(
                'FactoryPulse',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 35),
          item(Icons.dashboard_outlined, 'Dashboard', 0),
          item(Icons.precision_manufacturing_outlined, 'Production', 1),
          item(Icons.settings_outlined, 'Machines', 2),
          item(Icons.inventory_2_outlined, 'Inventory', 3),
          item(Icons.shopping_bag_outlined, 'Orders', 4),
          item(Icons.people_outline, 'Workers', 5),
          const Spacer(),
          item(Icons.notifications_none, 'Alerts', 6),
          item(Icons.settings, 'Settings', 7),
        ],
      ),
    );
  }

  Widget item(IconData icon, String text, int index) {
    final active = page == index;

    return InkWell(
      onTap: () {
        setState(() => page = index);
        if (MediaQuery.of(context).size.width < 850) {
          Navigator.pop(context);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white12 : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? Colors.white : Colors.white60, size: 20),
            const SizedBox(width: 12),
            Text(
              text,
              style: TextStyle(
                color: active ? Colors.white : Colors.white60,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget header(bool desktop) {
    return Row(
      children: [
        if (!desktop)
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu),
            ),
          ),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Factory Dashboard',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              Text(
                'Monitor your factory performance',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
        if (desktop)
          SizedBox(
            width: 220,
            child: TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: const InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        const SizedBox(width: 10),
        const CircleAvatar(
          backgroundColor: Color(0xff172027),
          child: Icon(Icons.person, color: Colors.white),
        ),
      ],
    );
  }

  Widget statCards(bool desktop) {
    final cards = [
      stat('Production', '$production', 'Units today', Icons.factory, Colors.blue),
      stat('Efficiency', '87.5%', 'Overall performance', Icons.speed, Colors.green),
      stat('Orders', '${orders.length}', 'Total orders', Icons.shopping_bag, Colors.orange),
      stat('Workers', '$workers', 'Active workers', Icons.people, Colors.purple),
    ];

    if (desktop) {
      return Row(
        children: cards
            .map((e) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: e,
          ),
        ))
            .toList(),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: cards,
    );
  }

  Widget stat(
      String title,
      String value,
      String sub,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            sub,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget productionCard() {
    return card(
      'Production Overview',
      FilledButton.icon(
        onPressed: addProduction,
        icon: const Icon(Icons.add, size: 17),
        label: const Text('Add'),
      ),
      SizedBox(
        height: 210,
        child: CustomPaint(
          painter: ChartPainter(),
          child: const Center(
            child: Text(
              'Weekly Production',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }

  Widget machineCard() {
    final list = machines.where((m) {
      return m['name']
          .toString()
          .toLowerCase()
          .contains(search.toLowerCase());
    }).toList();

    return card(
      'Machine Status',
      TextButton(onPressed: () {}, child: const Text('View All')),
      Column(
        children: List.generate(list.length, (i) {
          final m = list[i];
          final original = machines.indexOf(m);

          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              child: Icon(Icons.precision_manufacturing),
            ),
            title: Text(
              m['name'].toString(),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(m['status'].toString()),
            trailing: SizedBox(
              width: 100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    m['status'].toString(),
                    style: TextStyle(
                      color: statusColor(m['status'].toString()),
                      fontSize: 11,
                    ),
                  ),
                  LinearProgressIndicator(
                    value: m['progress'] as double,
                  ),
                ],
              ),
            ),
            onTap: () => updateMachine(original),
          );
        }),
      ),
    );
  }

  Widget inventoryCard() {
    return card(
      'Inventory',
      TextButton(onPressed: () {}, child: const Text('Manage')),
      Column(
        children: List.generate(inventory.length, (i) {
          final x = inventory[i];

          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(
              x['name'].toString(),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${x['qty']} ${x['unit']}'),
            trailing: Text(
              x['status'].toString(),
              style: TextStyle(
                color: statusColor(x['status'].toString()),
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () => updateInventory(i),
          );
        }),
      ),
    );
  }

  Widget ordersCard() {
    return card(
      'Recent Orders',
      FilledButton.icon(
        onPressed: addOrder,
        icon: const Icon(Icons.add, size: 17),
        label: const Text('New'),
      ),
      Column(
        children: orders.map((o) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xffeeeeee))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    o['id'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(o['client'].toString()),
                ),
                Text('${o['items']} items'),
                const SizedBox(width: 8),
                Text(
                  o['status'].toString(),
                  style: TextStyle(
                    color: statusColor(o['status'].toString()),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget card(String title, Widget action, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              action,
            ],
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }
}

class ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final points = [
      Offset(0, size.height * .70),
      Offset(size.width * .16, size.height * .55),
      Offset(size.width * .32, size.height * .65),
      Offset(size.width * .48, size.height * .35),
      Offset(size.width * .64, size.height * .45),
      Offset(size.width * .80, size.height * .20),
      Offset(size.width, size.height * .30),
    ];

    final path = Path()..moveTo(points[0].dx, points[0].dy);

    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paint);

    for (final p in points) {
      canvas.drawCircle(
        p,
        4,
        Paint()..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}