import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../../../core/services/toaster_service.dart';

class LoginModal extends ConsumerStatefulWidget {
  const LoginModal({super.key, this.prefilledRole});

  final UserRole? prefilledRole;

  @override
  ConsumerState<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends ConsumerState<LoginModal> {
  final _formKey = GlobalKey<FormState>();
  late UserRole _role;
  final _phone = TextEditingController(text: '9999999999');
  final _password = TextEditingController(text: '123');

  @override
  void initState() {
    super.initState();
    _role = widget.prefilledRole ?? UserRole.homeowner;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;
    final toaster = ref.read(toasterServiceProvider);

    ref.listen<AsyncValue<AuthState>>(authProvider, (previous, next) {
      if (next.hasError) {
        toaster.showError('Invalid credentials');
      } else if (next.asData?.value.isAuthenticated == true) {
        toaster.showSuccess('Logged in');
        context.go('/dashboard');
      }
    });

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 5,
                width: 60,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              Text(
                'Login / Register',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              const Text('Variant switches between Homeowner & Designer flows'),
              const SizedBox(height: 12),
              SegmentedButton<UserRole>(
                segments: const [
                  ButtonSegment(value: UserRole.homeowner, label: Text('Homeowner')),
                  ButtonSegment(value: UserRole.designer, label: Text('Designer')),
                ],
                selected: {_role},
                onSelectionChanged: (value) {
                  setState(() => _role = value.first);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isLoading ? null : () => context.pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: isLoading ? null : _submit,
                      child: Text(isLoading ? 'Signing in...' : 'Continue'),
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_role == UserRole.homeowner) {
      await ref
          .read(authProvider.notifier)
          .loginUser(_phone.text.trim(), _password.text.trim());
    } else {
      await ref
          .read(authProvider.notifier)
          .loginDesigner(_phone.text.trim(), _password.text.trim());
    }
  }
}

