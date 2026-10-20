import 'package:flutter/material.dart';

import '../../data/local_workout_repository.dart';
import '../../domain/models.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onComplete});
  final Future<void> Function(AppData data) onComplete;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const green = Color(0xffB7F746);
  int step = 0;
  final name = TextEditingController();
  final email = TextEditingController();
  final age = TextEditingController(text: '27');
  final height = TextEditingController(text: '175');
  final weight = TextEditingController(text: '78');
  String goal = 'General Fitness';
  String gender = 'Prefer not to say';
  BroPersonality personality = BroPersonality.funny;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    age.dispose();
    height.dispose();
    weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: step == 0 ? _welcome() : _profile(),
      ),
    ),
  );

  Widget _welcome() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Spacer(),
      const CircleAvatar(
        radius: 24,
        backgroundColor: green,
        foregroundColor: Colors.black,
        child: Icon(Icons.bolt, size: 30),
      ),
      const SizedBox(height: 22),
      const Text(
        'Welcome to\nGym Bro',
        style: TextStyle(fontSize: 42, height: 1, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 16),
      const Text(
        'Your coach has the plan. Gym Bro helps you execute it, track it, and improve.',
        style: TextStyle(color: Color(0xff98A19C), fontSize: 16, height: 1.45),
      ),
      const Spacer(),
      FilledButton(
        onPressed: () => widget.onComplete(demoData()),
        style: _primary,
        child: const Text('START WITH SAMPLE DATA'),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        onPressed: () => setState(() => step = 1),
        style: _outline,
        child: const Text('START FRESH'),
      ),
    ],
  );

  Widget _profile() => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => setState(() => step = 0),
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tell us about you',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
        ),
        const Text(
          'Stored only on this device.',
          style: TextStyle(color: Color(0xff98A19C)),
        ),
        const SizedBox(height: 22),
        _field(name, 'Name'),
        _field(email, 'Email', type: TextInputType.emailAddress),
        Row(
          children: [
            Expanded(child: _field(age, 'Age', type: TextInputType.number)),
            const SizedBox(width: 10),
            Expanded(
              child: _field(height, 'Height (cm)', type: TextInputType.number),
            ),
          ],
        ),
        _field(weight, 'Current weight (kg)', type: TextInputType.number),
        _dropdown('Gender', gender, [
          'Male',
          'Female',
          'Prefer not to say',
        ], (v) => setState(() => gender = v)),
        _dropdown('Fitness goal', goal, [
          'Muscle Gain',
          'Fat Loss',
          'Strength',
          'General Fitness',
        ], (v) => setState(() => goal = v)),
        const SizedBox(height: 16),
        const Text(
          'Choose your Gym Bro',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SegmentedButton<BroPersonality>(
          segments: const [
            ButtonSegment(value: BroPersonality.chill, label: Text('Chill')),
            ButtonSegment(value: BroPersonality.funny, label: Text('Funny')),
            ButtonSegment(value: BroPersonality.savage, label: Text('Savage')),
          ],
          selected: {personality},
          onSelectionChanged: (v) => setState(() => personality = v.first),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _finish,
          style: _primary,
          child: const Text('CREATE LOCAL PROFILE'),
        ),
      ],
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? type,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(labelText: label),
    ),
  );

  Widget _dropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: options
          .map((v) => DropdownMenuItem(value: v, child: Text(v)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    ),
  );

  Future<void> _finish() async {
    final parsedAge = int.tryParse(age.text.trim());
    final parsedHeight = _parseDecimal(height.text);
    final parsedWeight = _parseDecimal(weight.text);
    final validEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
        .hasMatch(email.text.trim());
    if (name.text.trim().isEmpty ||
        !validEmail ||
        parsedAge == null ||
        parsedAge < 13 ||
        parsedAge > 100 ||
        parsedHeight == null ||
        parsedHeight < 100 ||
        parsedHeight > 250 ||
        parsedWeight == null ||
        parsedWeight < 20 ||
        parsedWeight > 400) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check your name, email, age, height, and weight.'),
        ),
      );
      return;
    }
    final profile = Profile(
      name: name.text.trim(),
      email: email.text.trim(),
      goal: goal,
      personality: personality,
      age: parsedAge,
      gender: gender,
      heightCm: parsedHeight,
      weightKg: parsedWeight,
    );
    await widget.onComplete(freshData(profile));
  }

  ButtonStyle get _primary => FilledButton.styleFrom(
    backgroundColor: green,
    foregroundColor: Colors.black,
    minimumSize: const Size.fromHeight(54),
    textStyle: const TextStyle(fontWeight: FontWeight.w900),
  );
  ButtonStyle get _outline =>
      OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54));

  double? _parseDecimal(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));
}
