import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../../../core/services/toaster_service.dart';
import '../../../core/services/api_service.dart';
import '../../common_widgets/smart_button.dart';

enum AuthMode { login, register }

class LoginModal extends ConsumerStatefulWidget {
  const LoginModal({super.key, this.prefilledRole, this.redirectLocation});

  final UserRole? prefilledRole;
  final String? redirectLocation;

  @override
  ConsumerState<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends ConsumerState<LoginModal> {
  final _formKey = GlobalKey<FormState>();
  late UserRole _role;
  late AuthMode _mode;
  bool _showSuccess = false;
  bool _isRegistrationSuccess = false;

  // Login fields
  final _phone = TextEditingController();
  final _password = TextEditingController();

  // Register user fields
  final _regName = TextEditingController();
  final _regMobile = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();
  final _regCity = TextEditingController();

  // Register designer fields
  final _regDesignerName = TextEditingController();
  final _regCompanyName = TextEditingController();
  final _regDesignerMobile = TextEditingController();
  final _regDesignerEmail = TextEditingController();
  final _regDesignerPassword = TextEditingController();
  final _regDesignerCity = TextEditingController();
  final _regStyles = TextEditingController();
  final _regMinBudget = TextEditingController();
  final _regMaxBudget = TextEditingController();
  final _regExperienceYears = TextEditingController();
  final _regAbout = TextEditingController();
  final _regImageUrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _role = widget.prefilledRole ?? UserRole.homeowner;
    _mode = AuthMode.login;
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    _regName.dispose();
    _regMobile.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    _regCity.dispose();
    _regDesignerName.dispose();
    _regCompanyName.dispose();
    _regDesignerMobile.dispose();
    _regDesignerEmail.dispose();
    _regDesignerPassword.dispose();
    _regDesignerCity.dispose();
    _regStyles.dispose();
    _regMinBudget.dispose();
    _regMaxBudget.dispose();
    _regExperienceYears.dispose();
    _regAbout.dispose();
    _regImageUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;
    final toaster = ref.read(toasterServiceProvider);

    ref.listen<AsyncValue<AuthState>>(authProvider, (previous, next) {
      if (next.hasError) {
        _showSuccess = false;
        _isRegistrationSuccess = false;

        // Extract error message from the error
        String errorMsg;
        final error = next.error;
        if (error is ApiException) {
          errorMsg = error.message;
        } else if (error != null) {
          errorMsg = error.toString();
          // Clean up common error prefixes
          if (errorMsg.startsWith('ApiException')) {
            final match = RegExp(r'ApiException\(\d+\): (.+)').firstMatch(errorMsg);
            errorMsg = match?.group(1) ?? errorMsg;
          }
        } else {
          errorMsg = _mode == AuthMode.login
              ? 'Invalid credentials. Please check your username and password.'
              : 'Registration failed. Please try again.';
        }

        toaster.showError(errorMsg);
        if (_mode == AuthMode.login) {
          _password.clear();
        }
      } else if (next.asData?.value.isAuthenticated == true) {
        final wasRegistering = _mode == AuthMode.register;
        _isRegistrationSuccess = wasRegistering;
        _showSuccess = true;

        if (wasRegistering) {
          // For registration, show success animation and CTA
          toaster.showSuccess('Registration successful!');
        } else {
          // For login, show success animation then close modal
          toaster.showSuccess('Logged in successfully');
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) {
              // Close bottom sheet - router will automatically redirect to user-details
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            }
          });
        }
      }
    });

    final theme = Theme.of(context);

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final safeAreaTop = MediaQuery.of(context).padding.top;
    // Login mode uses smaller height (0.65), register mode uses larger (0.85)
    final heightFactor = _mode == AuthMode.login ? 0.65 : 0.85;

    // Calculate safe upward movement - don't move beyond SafeArea top
    // We can move up by keyboard height, but not more than available space above SafeArea
    final availableSpace = safeAreaTop;
    final safeMovement = keyboardHeight > 0
        ? (keyboardHeight > availableSpace ? availableSpace : keyboardHeight)
        : 0.0;

    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside
        FocusScope.of(context).unfocus();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: const EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
        ),
        transform: safeMovement > 0
            ? Matrix4.translationValues(
                0,
                -safeMovement,
                0,
              )
            : null,
        child: Material(
          color: theme.colorScheme.surface,
          elevation: 4,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              constraints: BoxConstraints(
                maxHeight: screenHeight * heightFactor,
              ),
              width: double.infinity,
            child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
                ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: 5,
                        width: 60,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                      // Success animation or form content
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 400),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              alignment: Alignment.topCenter,
                              children: <Widget>[
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child: _showSuccess
                              ? _buildSuccessView(theme)
                              : _buildFormView(theme, isLoading),
                        ),
                      ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildFormView(ThemeData theme, bool isLoading) {
    return Column(
      key: const ValueKey('form_view'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Text(
            _mode == AuthMode.login ? 'Login' : 'Register',
            key: ValueKey(_mode),
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          child: Text(
            _mode == AuthMode.login
                ? 'Sign in to continue'
                : 'Create a new account',
            key: ValueKey('subtitle_$_mode'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Role toggle - show for both login and register
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: _buildRoleToggle(theme, isLoading),
        ),
        const SizedBox(height: 24),
        // Form fields with animation
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                )),
                child: child,
              ),
            );
          },
          child: _buildFormContent(theme),
        ),
        const SizedBox(height: 20),
        // Switch between login/register - link style
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          child: _buildModeSwitchLink(theme, isLoading),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SmartButton(
                            variant: SmartButtonVariant.outlined,
                            enabled: !isLoading,
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              context.pop();
                            },
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SmartButton(
                            variant: SmartButtonVariant.filled,
                            enabled: !isLoading,
                            loading: isLoading,
                            loadingText: 'Processing...',
                            onPressed: () async {
                              FocusScope.of(context).unfocus();
                              await _submit();
                            },
                            child: Text(_mode == AuthMode.login ? 'Login' : 'Register'),
                          ),
                        ),
                      ],
                    ),
                  ],
    );
  }

  Widget _buildSuccessView(ThemeData theme) {
    return Column(
      key: const ValueKey('success_view'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Match form view structure - title area (invisible to maintain height)
        Opacity(
          opacity: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Login',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to continue',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              _buildRoleToggle(theme, false),
              const SizedBox(height: 24),
            ],
          ),
        ),
        // Success content centered - use fixed height to match form
        SizedBox(
          height: 250,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Center(
                      child: Transform.scale(
                        scale: value,
                        alignment: Alignment.center,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_circle,
                            size: 60,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  _isRegistrationSuccess ? 'Registration Successful!' : 'Login Successful!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _isRegistrationSuccess
                      ? 'Your account has been created successfully'
                      : 'Welcome back!',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (_isRegistrationSuccess) ...[
                  Center(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: theme.textTheme.bodyLarge,
                        children: [
                          const TextSpan(text: 'Ready to get started? '),
                          WidgetSpan(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _showSuccess = false;
                                  _isRegistrationSuccess = false;
                                  _mode = AuthMode.login;
                                  // Clear registration form fields
                                  _regName.clear();
                                  _regMobile.clear();
                                  _regEmail.clear();
                                  _regPassword.clear();
                                  _regCity.clear();
                                  _regDesignerName.clear();
                                  _regCompanyName.clear();
                                  _regDesignerMobile.clear();
                                  _regDesignerEmail.clear();
                                  _regDesignerPassword.clear();
                                  _regDesignerCity.clear();
                                  _regStyles.clear();
                                  _regMinBudget.clear();
                                  _regMaxBudget.clear();
                                  _regExperienceYears.clear();
                                  _regAbout.clear();
                                  _regImageUrl.clear();
                                });
                                FocusScope.of(context).unfocus();
                              },
                              child: Text(
                                'Login now',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        // Match form view bottom spacing (invisible to maintain height)
        Opacity(
          opacity: 0,
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildModeSwitchLink(theme, false),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SmartButton(
                      variant: SmartButtonVariant.outlined,
                      onPressed: () {},
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SmartButton(
                      variant: SmartButtonVariant.filled,
                      onPressed: () {},
                      child: const Text('Login'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoleToggle(ThemeData theme, bool isLoading) {
    return Container(
      key: const ValueKey('role_toggle'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: _buildRoleButton(
              theme,
              UserRole.homeowner,
              'Homeowner',
              isLoading,
            ),
          ),
          Expanded(
            child: _buildRoleButton(
              theme,
              UserRole.designer,
              'Designer',
              isLoading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleButton(
    ThemeData theme,
    UserRole role,
    String label,
    bool isLoading,
  ) {
    final isSelected = _role == role;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.colorScheme.primaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: isLoading
            ? null
            : () {
                setState(() => _role = role);
                FocusScope.of(context).unfocus();
              },
        borderRadius: BorderRadius.circular(8),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: theme.textTheme.labelLarge!.copyWith(
              color: isSelected
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }

  Widget _buildFormContent(ThemeData theme) {
    if (_mode == AuthMode.login) {
      return Column(
        key: const ValueKey('login_form'),
        children: _buildLoginFields(theme),
      );
    } else if (_role == UserRole.homeowner) {
      return Column(
        key: const ValueKey('register_user_form'),
        children: _buildRegisterUserFields(theme),
      );
    } else {
      return Column(
        key: const ValueKey('register_designer_form'),
        children: _buildRegisterDesignerFields(theme),
      );
    }
  }

  Widget _buildModeSwitchLink(ThemeData theme, bool isLoading) {
    if (_mode == AuthMode.login) {
      return Center(
        key: const ValueKey('login_switch'),
        child: RichText(
          text: TextSpan(
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            children: [
              const TextSpan(text: "Don't have an account? "),
              WidgetSpan(
                child: InkWell(
                  onTap: isLoading
                      ? null
                      : () {
                          setState(() => _mode = AuthMode.register);
                          FocusScope.of(context).unfocus();
                        },
                  child: Text(
                    'Register here',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Center(
        key: const ValueKey('register_switch'),
        child: RichText(
          text: TextSpan(
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            children: [
              const TextSpan(text: 'Existing user? '),
              WidgetSpan(
                child: InkWell(
                  onTap: isLoading
                      ? null
                      : () {
                          setState(() => _mode = AuthMode.login);
                          FocusScope.of(context).unfocus();
                        },
                  child: Text(
                    'Login here',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  List<Widget> _buildLoginFields(ThemeData theme) {
    return [
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          labelText: 'Mobile',
          hintText: 'Enter your mobile number',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Mobile number is required';
          }
          if (value.trim().length < 10) {
            return 'Please enter a valid mobile number';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _password,
        obscureText: true,
        decoration: const InputDecoration(
          labelText: 'Password',
          hintText: 'Enter your password',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Password is required';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildRegisterUserFields(ThemeData theme) {
    return [
      TextFormField(
        controller: _regName,
        decoration: const InputDecoration(
          labelText: 'Name *',
          hintText: 'Enter your full name',
        ),
        textCapitalization: TextCapitalization.words,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Name is required';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regMobile,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          labelText: 'Mobile *',
          hintText: 'Enter your mobile number',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Mobile number is required';
          }
          if (value.trim().length < 10) {
            return 'Please enter a valid mobile number';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regEmail,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          labelText: 'Email *',
          hintText: 'Enter your email',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Email is required';
          }
          if (!value.contains('@')) {
            return 'Please enter a valid email';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regPassword,
        obscureText: true,
        decoration: const InputDecoration(
          labelText: 'Password *',
          hintText: 'Create a password',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Password is required';
          }
          if (value.length < 3) {
            return 'Password must be at least 3 characters';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regCity,
        decoration: const InputDecoration(
          labelText: 'City *',
          hintText: 'Enter your city',
        ),
        textCapitalization: TextCapitalization.words,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'City is required';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildRegisterDesignerFields(ThemeData theme) {
    return [
      TextFormField(
        controller: _regDesignerName,
        decoration: const InputDecoration(
          labelText: 'Name *',
          hintText: 'Enter your name',
        ),
        textCapitalization: TextCapitalization.words,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Name is required';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regCompanyName,
        decoration: const InputDecoration(
          labelText: 'Company Name *',
          hintText: 'Enter your company name',
        ),
        textCapitalization: TextCapitalization.words,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Company name is required';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regDesignerMobile,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          labelText: 'Mobile *',
          hintText: 'Enter your mobile number',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Mobile number is required';
          }
          if (value.trim().length < 10) {
            return 'Please enter a valid mobile number';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regDesignerEmail,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          labelText: 'Email *',
          hintText: 'Enter your email',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Email is required';
          }
          if (!value.contains('@')) {
            return 'Please enter a valid email';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regDesignerPassword,
        obscureText: true,
        decoration: const InputDecoration(
          labelText: 'Password *',
          hintText: 'Create a password',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Password is required';
          }
          if (value.length < 3) {
            return 'Password must be at least 3 characters';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regDesignerCity,
        decoration: const InputDecoration(
          labelText: 'City *',
          hintText: 'Enter your city',
        ),
        textCapitalization: TextCapitalization.words,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'City is required';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regStyles,
        decoration: const InputDecoration(
          labelText: 'Styles *',
          hintText: 'e.g., Modern,Minimal,Contemporary',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Styles are required';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: _regMinBudget,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Min Budget *',
                hintText: '50000',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Required';
                }
                if (int.tryParse(value) == null) {
                  return 'Invalid number';
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              controller: _regMaxBudget,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Max Budget *',
                hintText: '250000',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Required';
                }
                if (int.tryParse(value) == null) {
                  return 'Invalid number';
                }
                return null;
              },
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regExperienceYears,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          labelText: 'Experience (Years) *',
          hintText: '7',
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Experience is required';
          }
          if (int.tryParse(value) == null) {
            return 'Invalid number';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regAbout,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'About *',
          hintText: 'Tell us about yourself',
        ),
        textCapitalization: TextCapitalization.sentences,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'About is required';
          }
          return null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _regImageUrl,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          labelText: 'Image URL',
          hintText: 'https://yourdomain.com/images/profile.jpg',
        ),
      ),
    ];
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      if (_mode == AuthMode.login) {
        // Login flow
      if (_role == UserRole.homeowner) {
          await ref.read(authProvider.notifier).loginUser(
                _phone.text.trim(),
                _password.text.trim(),
              );
        } else {
          await ref.read(authProvider.notifier).loginDesigner(
                _phone.text.trim(),
                _password.text.trim(),
              );
        }
      } else {
        // Registration flow
        if (_role == UserRole.homeowner) {
          final payload = {
            'Name': _regName.text.trim(),
            'Mobile': _regMobile.text.trim(),
            'Email': _regEmail.text.trim(),
            'Password': _regPassword.text.trim(),
            'City': _regCity.text.trim(),
          };
          await ref.read(authProvider.notifier).registerUser(payload);
        } else {
          final payload = {
            'Name': _regDesignerName.text.trim(),
            'CompanyName': _regCompanyName.text.trim(),
            'City': _regDesignerCity.text.trim(),
            'Styles': _regStyles.text.trim(),
            'MinBudget': int.tryParse(_regMinBudget.text.trim()) ?? 0,
            'MaxBudget': int.tryParse(_regMaxBudget.text.trim()) ?? 0,
            'ExperienceYears': int.tryParse(_regExperienceYears.text.trim()) ?? 0,
            'About': _regAbout.text.trim(),
            'Password': _regDesignerPassword.text.trim(),
            'Email': _regDesignerEmail.text.trim(),
            'Mobile': _regDesignerMobile.text.trim(),
          };
          // Only add ImageUrl if provided
          if (_regImageUrl.text.trim().isNotEmpty) {
            payload['ImageUrl'] = _regImageUrl.text.trim();
          }
          await ref.read(authProvider.notifier).registerDesigner(payload);
        }
      }

      // Check if auth was successful (listener will handle navigation)
      final authState = ref.read(authProvider).value;
      if (authState?.isAuthenticated == true) {
        // Success - listener will navigate and close modal
        return;
      }
    } catch (e) {
      // Error handling is done by the listener
    }
  }

}
