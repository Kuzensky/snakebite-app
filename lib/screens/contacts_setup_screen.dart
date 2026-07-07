import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/contact.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ContactsSetupScreen extends StatefulWidget {
  const ContactsSetupScreen({super.key});

  @override
  State<ContactsSetupScreen> createState() => _ContactsSetupScreenState();
}

class _ContactsSetupScreenState extends State<ContactsSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _relationshipController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts')),
      body: ValueListenableBuilder(
        valueListenable: StorageService.contacts.listenable(),
        builder: (context, box, _) {
          final contacts = StorageService.getContacts();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              _Header(count: contacts.length),
              const SizedBox(height: 16),
              if (contacts.isEmpty)
                const _EmptyContacts()
              else
                for (final contact in contacts) ...[
                  _ContactTile(contact: contact),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 10),
              _ContactForm(
                formKey: _formKey,
                nameController: _nameController,
                phoneController: _phoneController,
                relationshipController: _relationshipController,
                onSubmit: _addContact,
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addContact() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await StorageService.addContact(EmergencyContact(
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      relationship: _relationshipController.text.trim().isEmpty
          ? 'Contact'
          : _relationshipController.text.trim(),
    ));

    _nameController.clear();
    _phoneController.clear();
    _relationshipController.clear();

    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Emergency contact added')),
      );
    }
  }
}

class _Header extends StatelessWidget {
  final int count;

  const _Header({required this.count});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.emergency,
              foregroundColor: Colors.white,
              child: Icon(Icons.contact_phone),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count saved contact${count == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'SMS alerts are sent to these numbers during SOS.',
                    style: TextStyle(color: AppColors.muted, height: 1.25),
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

class _EmptyContacts extends StatelessWidget {
  const _EmptyContacts();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(Icons.person_add_alt_1, color: AppColors.warning),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Add at least one family member, barangay health worker, or responder.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final EmergencyContact contact;

  const _ContactTile({required this.contact});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.care.withValues(alpha: 0.12),
          foregroundColor: AppColors.care,
          child: const Icon(Icons.person),
        ),
        title: Text(
          contact.name,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text('${contact.relationship} - ${contact.phoneNumber}'),
        trailing: IconButton(
          tooltip: 'Delete contact',
          onPressed: () => contact.delete(),
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}

class _ContactForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController relationshipController;
  final VoidCallback onSubmit;

  const _ContactForm({
    required this.formKey,
    required this.nameController,
    required this.phoneController,
    required this.relationshipController,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add Contact',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: relationshipController,
                decoration: const InputDecoration(
                  labelText: 'Relationship',
                  hintText: 'Family, BHW, responder',
                  prefixIcon: Icon(Icons.group_outlined),
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => onSubmit(),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onSubmit,
                icon: const Icon(Icons.add),
                label: const Text('Save Contact'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
