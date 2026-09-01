import 'package:flutter/material.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    const faqs = [
      {
        'q': 'What is PlasmaX?',
        'a': 'PlasmaX helps donors and receivers connect securely, track availability, and manage plasma requests.'
      },
      {
        'q': 'Who can donate plasma?',
        'a': 'Healthy adults who meet medical screening criteria (age, weight, vitals) and pass infection testing can donate.'
      },
      {
        'q': 'How much plasma is taken per donation?',
        'a': 'Typically 600–800 mL per session depending on your weight and medical clearance.'
      },
      {
        'q': 'How often can I donate plasma?',
        'a': 'In most guidelines, every 2 weeks is allowed for eligible donors. Always follow your clinician’s advice.'
      },
      {
        'q': 'Is plasma donation safe?',
        'a': 'Yes. Single-use sterile kits are used, and medical staff monitor vitals throughout the process.'
      },
      {
        'q': 'How is plasma used for patients?',
        'a': 'Plasma is used for clotting disorders, burn care, immune deficiencies, and some critical therapies.'
      },
      {
        'q': 'What should I do before donating?',
        'a': 'Hydrate well, eat a light meal, avoid fatty foods, and bring a valid ID. Inform staff about medications.'
      },
      {
        'q': 'How do I track my requests in PlasmaX?',
        'a': 'Use the Requests or Dashboard sections to view request status, availability, and notifications.'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQs'),
        backgroundColor: const Color(0xFFDF2C2C),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: faqs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = faqs[index];
          return _FaqItem(question: item['q']!, answer: item['a']!);
        },
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        children: [
          Text(
            answer,
            style: const TextStyle(color: Colors.black87, height: 1.4),
          ),
        ],
      ),
    );
  }
}

