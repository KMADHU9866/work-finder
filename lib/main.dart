import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const WorkFinderApp());

class Worker {
  Worker({
    required this.name,
    required this.skill,
    required this.city,
    required this.state,
    required this.phone,
    required this.wage,
    required this.experience,
  });

  final String name, skill, city, state, phone, wage, experience;
}

class WorkFinderApp extends StatefulWidget {
  const WorkFinderApp({super.key});

  @override
  State<WorkFinderApp> createState() => _WorkFinderAppState();
}

class _WorkFinderAppState extends State<WorkFinderApp> {
  bool telugu = false;
  final List<Worker> workers = [];

  String tr(String en, String te) => telugu ? te : en;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Work Finder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769AA)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F8FC),
      ),
      home: HomePage(
        telugu: telugu,
        workers: workers,
        tr: tr,
        onLanguageChanged: (value) => setState(() => telugu = value),
        onWorkerAdded: (worker) => setState(() => workers.insert(0, worker)),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.telugu,
    required this.workers,
    required this.tr,
    required this.onLanguageChanged,
    required this.onWorkerAdded,
  });

  final bool telugu;
  final List<Worker> workers;
  final String Function(String, String) tr;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<Worker> onWorkerAdded;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final searchController = TextEditingController();
  String selectedSkill = 'All';
  final categories = const [
  'All',
  'Electrician',
  'Plumber',
  'Carpenter',
  'Painter',
  'Mason',
  'Construction Helper',
  'Welder',
  'Agricultural Labour',
  'Farm Worker',
  'Driver',
  'Delivery Worker',
  'Cook',
  'Hotel Staff',
  'House Cleaner',
  'Domestic Worker',
  'Tailor',
  'Security Guard',
  'Gardener',
  'Factory Worker',
  'Shop Assistant',
  'Mechanic',
  'AC Technician',
  'Home Nurse',
  'Care Worker',
  'Other Skilled Worker',
  'Other Unskilled Worker',
  'Other'
];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String get translatedTitle => widget.tr('Work Finder', 'వర్క్ ఫైండర్');

  @override
  Widget build(BuildContext context) {
    final q = searchController.text.trim().toLowerCase();
    final filtered = widget.workers.where((w) {
      final skillMatch = selectedSkill == 'All' || w.skill == selectedSkill;
      final textMatch = q.isEmpty ||
          '${w.name} ${w.skill} ${w.city} ${w.state}'.toLowerCase().contains(q);
      return skillMatch && textMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(translatedTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('EN')),
                ButtonSegment(value: true, label: Text('తె')),
              ],
              selected: {widget.telugu},
              onSelectionChanged: (s) => widget.onLanguageChanged(s.first),
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF1769AA), Color(0xFF3396D3)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.tr('Find skilled workers near you',
                    'మీ దగ్గరలో నైపుణ్యం కలిగిన కార్మికులను కనుగొనండి'),
                  style: const TextStyle(color: Colors.white, fontSize: 21,
                    fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(widget.tr('Connect directly. No registration fee.',
                    'నేరుగా సంప్రదించండి. రిజిస్ట్రేషన్ ఫీజు లేదు.'),
                  style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 16),
                TextField(
                  controller: searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: widget.tr('Search skill, worker or location',
                        'పని, కార్మికుడు లేదా ప్రాంతం కోసం వెతకండి'),
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
                    FilledButton.icon(
            onPressed: _getCurrentLocation,
            icon: const Icon(Icons.my_location),
            label: Text(widget.tr(
              'Find Workers Near Me',
              'నా దగ్గర కార్మికులను కనుగొనండి',
            )),
          ),
          const SizedBox(height: 20),
          Text(widget.tr('Browse by work', 'పని రకం ద్వారా వెతకండి'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((c) => ChoiceChip(
              label: Text(c == 'All' ? widget.tr('All', 'అన్నీ') : c),
              selected: selectedSkill == c,
              onSelected: (_) => setState(() => selectedSkill = c),
            )).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text(widget.tr('Available workers', 'అందుబాటులో ఉన్న కార్మికులు'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
              Text('${filtered.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            _emptyState()
          else
            ...filtered.map((w) => WorkerCard(worker: w, tr: widget.tr)),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.tr('Are you a skilled worker?', 'మీరు నైపుణ్యం కలిగిన కార్మికులా?'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(widget.tr('Register for free and let customers find you.',
                    'ఉచితంగా నమోదు చేసుకోండి. కస్టమర్లు మిమ్మల్ని కనుగొంటారు.')),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: FilledButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => RegisterPage(tr: widget.tr, onSave: widget.onWorkerAdded))),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: Text(widget.tr('Register as a worker', 'కార్మికుడిగా నమోదు చేసుకోండి')),
                )),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          Center(child: Text(widget.tr(
            'Work Finder • Free at launch • India',
            'వర్క్ ఫైండర్ • ప్రారంభంలో ఉచితం • భారతదేశం'),
            style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }

   Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please turn on phone location')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission is required')),
      );
      return;
    }

    final position = await Geolocator.getCurrentPosition();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Your location: ${position.latitude}, ${position.longitude}',
        ),
      ),
    );
   }
  Widget _emptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Center(child: Text(widget.tr('No workers found. Try another search.',
        'కార్మికులు కనబడలేదు. వేరే విధంగా వెతకండి.'))),
  );
}

class WorkerCard extends StatelessWidget {
  const WorkerCard({super.key, required this.worker, required this.tr});
  final Worker worker;
  final String Function(String, String) tr;

  Future<void> _contact(BuildContext context, bool whatsapp) async {
    final digits = worker.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = whatsapp
        ? Uri.parse('https://wa.me/${digits.replaceAll('+', '')}')
        : Uri(scheme: 'tel', path: digits);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Could not open contact app', 'సంప్రదింపు యాప్ తెరవలేకపోయాము'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(child: Text(worker.name.isEmpty ? '?' : worker.name[0].toUpperCase())),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(worker.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(worker.skill, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
          ])),
          const Chip(avatar: Icon(Icons.check_circle, size: 16, color: Colors.green),
              label: Text('Sample')),
        ]),
        const SizedBox(height: 10),
        Text('📍 ${worker.city}, ${worker.state}'),
        Text('💰 ${worker.wage}  •  ${worker.experience}'),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton.icon(
            onPressed: () => _contact(context, false),
            icon: const Icon(Icons.call), label: Text(tr('Call', 'కాల్')),
          )),
          const SizedBox(width: 8),
          Expanded(child: FilledButton.icon(
            onPressed: () => _contact(context, true),
            icon: const Icon(Icons.chat), label: const Text('WhatsApp'),
          )),
        ]),
      ]),
    ),
  );
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.tr, required this.onSave});
  final String Function(String, String) tr;
  final ValueChanged<Worker> onSave;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(), phone = TextEditingController(),
      city = TextEditingController(), state = TextEditingController(),
      wage = TextEditingController(), experience = TextEditingController();
  String skill = 'Electrician';

  @override
  void dispose() {
    for (final c in [name, phone, city, state, wage, experience]) {
      c.dispose();
    }
    super.dispose();
  }

  String? requiredField(String? v) =>
      (v == null || v.trim().isEmpty) ? widget.tr('Required', 'తప్పనిసరి') : null;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.tr('Worker registration', 'కార్మికుల నమోదు'))),
    body: Form(
      key: formKey,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Text(widget.tr('Register for free', 'ఉచితంగా నమోదు చేసుకోండి'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(widget.tr('Enter your details so customers can contact you.',
            'కస్టమర్లు మిమ్మల్ని సంప్రదించడానికి మీ వివరాలు నమోదు చేయండి.')),
        const SizedBox(height: 18),
        _field(name, widget.tr('Full name', 'పూర్తి పేరు')),
        _field(phone, widget.tr('Mobile number', 'మొబైల్ నంబర్'),
            keyboard: TextInputType.phone, validator: (v) {
          if (v == null || !RegExp(r'^[0-9]{10}$').hasMatch(v.trim())) {
            return widget.tr('Enter a valid 10-digit number', 'సరైన 10 అంకెల నంబర్ నమోదు చేయండి');
          }
          return null;
        }),
        DropdownButtonFormField<String>(
          value: skill,
          decoration: InputDecoration(labelText: widget.tr('Work category', 'పని రకం'),
              border: const OutlineInputBorder()),
          items: const ['Electrician','Plumber','Carpenter','Painter','Mason',
            'Welder','Agricultural Labour','Other']
            .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => skill = v ?? skill),
        ),
        const SizedBox(height: 14),
        _field(city, widget.tr('Village / City', 'గ్రామం / నగరం')),
        _field(state, widget.tr('State', 'రాష్ట్రం')),
        _field(wage, widget.tr('Expected daily wage (e.g. ₹700)', 'రోజువారీ కూలి (ఉదా: ₹700)')),
        _field(experience, widget.tr('Experience (e.g. 3 years)', 'అనుభవం (ఉదా: 3 సంవత్సరాలు)')),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            widget.onSave(Worker(
              name: name.text.trim(), skill: skill, city: city.text.trim(),
              state: state.text.trim(), phone: phone.text.trim(),
              wage: wage.text.trim(), experience: experience.text.trim(),
            ));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(widget.tr('Added to this demo session. Online publishing needs setup.',
                  'డెమోలో నమోదు అయింది. ఆన్‌లైన్‌లో చూపించడానికి సెటప్ అవసరం.'))));
            Navigator.pop(context);
          },
          child: Text(widget.tr('Submit registration', 'నమోదు సమర్పించండి')),
        ),
        const SizedBox(height: 10),
        Text(widget.tr(
          'Demo notice: this starter app stores registrations only in memory. Add Firebase, OTP verification and privacy consent before publishing.',
          'డెమో గమనిక: ఈ ప్రాథమిక యాప్ వివరాలను తాత్కాలికంగా మాత్రమే నిల్వ చేస్తుంది. ప్రచురించే ముందు Firebase, OTP ధృవీకరణ మరియు గోప్యతా అనుమతి జోడించాలి.'),
          style: Theme.of(context).textTheme.bodySmall),
      ]),
    ),
  );

  Widget _field(TextEditingController c, String label,
      {TextInputType keyboard = TextInputType.text, String? Function(String?)? validator}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c, keyboardType: keyboard,
        validator: validator ?? requiredField,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
}
