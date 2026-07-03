import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/app_models.dart';
import '../../core/routing/app_router.dart';
import '../../core/widgets/app_loader.dart';
import '../../theme.dart';
import 'auth_cubit.dart';
import 'models/phone_login_otp_response.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppTheme.decoratedPage(
        includeBottomGlow: false,
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse = 1 + (_controller.value * 0.06);
              return Transform.scale(scale: pulse, child: child);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    gradient: AppTheme.heroGradient,
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: AppTheme.panelShadow,
                  ),
                  child: const Icon(
                    Icons.delivery_dining_rounded,
                    size: 56,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Food Order Hub',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  'Fresh meals, blazing delivery, beautiful flow.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                const AppLoader(label: 'Preparing your table...'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _verificationCodeController = TextEditingController();
  String _loginMode = 'phone';
  PhoneLoginOtpResponse? _phoneOtp;
  bool _passwordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _verificationCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthCubit cubit) => cubit.state.status == AuthStatus.loading,
    );
    return _AuthSuccessListener(
      child: Scaffold(
        body: AppTheme.decoratedPage(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heroBadge('Live kitchen. Fast lanes. Better cravings.'),
                    const SizedBox(height: 20),
                    Text(
                      'Your city\'s tastiest corners, all in one place.',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Browse as a guest, sign in when you want, and jump into the exact dashboard your role needs.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    Container(
                      decoration: AppTheme.glassCardDecoration(),
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(
                                  value: 'phone',
                                  icon: Icon(Icons.phone_iphone_outlined),
                                  label: Text('Phone OTP'),
                                ),
                                ButtonSegment(
                                  value: 'email',
                                  icon: Icon(Icons.alternate_email_rounded),
                                  label: Text('Email'),
                                ),
                              ],
                              selected: {_loginMode},
                              onSelectionChanged: isLoading
                                  ? null
                                  : (value) {
                                      setState(() {
                                        _loginMode = value.first;
                                        _phoneOtp = null;
                                        _verificationCodeController.clear();
                                      });
                                    },
                            ),
                            const SizedBox(height: 16),
                            if (_loginMode == 'phone') ...[
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Phone number',
                                  prefixIcon: Icon(Icons.phone_outlined),
                                ),
                                onChanged: (_) {
                                  if (_phoneOtp != null) {
                                    setState(() {
                                      _phoneOtp = null;
                                      _verificationCodeController.clear();
                                    });
                                  }
                                },
                                validator: (value) =>
                                    (value == null || value.trim().isEmpty)
                                    ? 'Enter your phone number'
                                    : null,
                              ),
                              if (_phoneOtp != null) ...[
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _verificationCodeController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'Verification code',
                                    prefixIcon: const Icon(
                                      Icons.verified_user_outlined,
                                    ),
                                    helperText: _phoneOtp!.debugCode == null
                                        ? _phoneOtp!.ttlSeconds > 0
                                              ? 'OTP sent to ${_phoneOtp!.phone}. Valid for ${_phoneOtp!.ttlSeconds} seconds.'
                                              : 'OTP sent to ${_phoneOtp!.phone}'
                                        : 'Development code: ${_phoneOtp!.debugCode}',
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty)
                                      ? 'Enter the OTP'
                                      : null,
                                ),
                              ],
                            ] else ...[
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(
                                    Icons.alternate_email_rounded,
                                  ),
                                ),
                                validator: (value) =>
                                    (value == null || value.isEmpty)
                                    ? 'Enter your email'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: !_passwordVisible,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                  ),
                                  suffixIcon: IconButton(
                                    tooltip: _passwordVisible
                                        ? 'Hide password'
                                        : 'Show password',
                                    onPressed: () => setState(
                                      () =>
                                          _passwordVisible = !_passwordVisible,
                                    ),
                                    icon: Icon(
                                      _passwordVisible
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                                ),
                                validator: (value) =>
                                    (value == null || value.length < 6)
                                    ? 'Use at least 6 characters'
                                    : null,
                              ),
                            ],
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: isLoading ? null : _submit,
                              child: Text(
                                isLoading
                                    ? 'Signing in...'
                                    : _loginMode == 'phone' && _phoneOtp == null
                                    ? 'Send OTP'
                                    : 'Enter dashboard',
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      AppRouter.push(
                                        context,
                                        const SignupRoleScreen(),
                                      );
                                    },
                              child: const Text('Create account'),
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: isLoading ? null : _goBackHome,
                              icon: const Icon(Icons.home_outlined),
                              label: const Text('Continue browsing'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _goBackHome() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.popUntil((route) => route.isFirst);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_loginMode == 'phone') {
      if (_phoneOtp == null) {
        _requestPhoneOtp();
        return;
      }
      context.read<AuthCubit>().loginWithPhone(
        phone: _phoneController.text.trim(),
        verificationCode: _verificationCodeController.text.trim(),
      );
      return;
    }
    context.read<AuthCubit>().login(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
  }

  Future<void> _requestPhoneOtp() async {
    final otp = await context.read<AuthCubit>().requestPhoneLoginOtp(
      phone: _phoneController.text.trim(),
    );
    if (!mounted || otp == null) {
      return;
    }
    setState(() => _phoneOtp = otp);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('OTP sent to ${otp.phone}')));
  }
}

class SignupRoleScreen extends StatelessWidget {
  const SignupRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your lane')),
      body: AppTheme.decoratedPage(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _heroBadge('Each role gets a tuned experience.'),
            const SizedBox(height: 20),
            _RoleTile(
              title: 'Customer',
              subtitle: 'Browse restaurants, build carts, track orders.',
              icon: Icons.ramen_dining_rounded,
              onTap: () =>
                  AppRouter.push(context, const CustomerSignupScreen()),
            ),
            const SizedBox(height: 16),
            _RoleTile(
              title: 'Restaurant Owner',
              subtitle:
                  'Manage restaurants, menu categories, items, and incoming orders.',
              icon: Icons.storefront_rounded,
              onTap: () =>
                  AppRouter.push(context, const RestaurantSignupScreen()),
            ),
            const SizedBox(height: 16),
            _RoleTile(
              title: 'Delivery Partner',
              subtitle: 'Claim deliveries and update final delivery status.',
              icon: Icons.two_wheeler_rounded,
              onTap: () =>
                  AppRouter.push(context, const DeliveryPartnerSignupScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomerSignupScreen extends StatelessWidget {
  const CustomerSignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SignupFormScreen(
      role: UserRole.customer,
      title: 'Customer signup',
    );
  }
}

class RestaurantSignupScreen extends StatelessWidget {
  const RestaurantSignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SignupFormScreen(
      role: UserRole.restaurant,
      title: 'Restaurant owner signup',
    );
  }
}

class DeliveryPartnerSignupScreen extends StatelessWidget {
  const DeliveryPartnerSignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SignupFormScreen(
      role: UserRole.deliveryPartner,
      title: 'Delivery partner signup',
    );
  }
}

class _SignupFormScreen extends StatefulWidget {
  const _SignupFormScreen({required this.role, required this.title});

  final UserRole role;
  final String title;

  @override
  State<_SignupFormScreen> createState() => _SignupFormScreenState();
}

class _SignupFormScreenState extends State<_SignupFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _razorpayLinkedAccountController = TextEditingController();
  bool _passwordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _razorpayLinkedAccountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthCubit cubit) => cubit.state.status == AuthStatus.loading,
    );
    return _AuthSuccessListener(
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: AppTheme.decoratedPage(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              decoration: AppTheme.glassCardDecoration(),
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Enter a phone number'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Enter an email'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_passwordVisible,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _passwordVisible
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () => setState(
                            () => _passwordVisible = !_passwordVisible,
                          ),
                          icon: Icon(
                            _passwordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => (value == null || value.length < 6)
                          ? 'Use at least 6 characters'
                          : null,
                    ),
                    if (widget.role == UserRole.deliveryPartner) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _razorpayLinkedAccountController,
                        decoration: const InputDecoration(
                          labelText: 'Razorpay linked account ID',
                          prefixIcon: Icon(
                            Icons.account_balance_wallet_outlined,
                          ),
                        ),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Enter Razorpay linked account ID'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: isLoading ? null : _submit,
                      child: Text(
                        isLoading ? 'Creating account...' : 'Create account',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<AuthCubit>().signup(
      role: widget.role,
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      razorpayLinkedAccountId: widget.role == UserRole.deliveryPartner
          ? _razorpayLinkedAccountController.text.trim()
          : null,
    );
  }
}

class _AuthSuccessListener extends StatelessWidget {
  const _AuthSuccessListener({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == AuthStatus.authenticated,
      listener: (context, state) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      child: child,
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: AppTheme.glassCardDecoration(),
      child: ListTile(
        enabled: onTap != null,
        contentPadding: const EdgeInsets.all(22),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppTheme.heroGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(subtitle),
        ),
        trailing: Icon(
          onTap == null
              ? Icons.admin_panel_settings_outlined
              : Icons.arrow_forward_rounded,
        ),
        onTap: onTap,
      ),
    );
  }
}

Widget _heroBadge(String text) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: AppTheme.plum,
        letterSpacing: 0.1,
      ),
    ),
  );
}
