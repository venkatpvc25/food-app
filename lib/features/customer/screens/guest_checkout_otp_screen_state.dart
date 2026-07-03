part of '../screens.dart';

class _GuestCheckoutOtpScreenState extends State<GuestCheckoutOtpScreen> {
  late final TextEditingController _codeController;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(
      text: widget.otp.debugVerificationCode ?? '',
    );
    _codeController.addListener(_onCodeChanged);
  }

  @override
  void dispose() {
    _codeController
      ..removeListener(_onCodeChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final otp = widget.otp;
    return Scaffold(
      appBar: AppBar(title: const Text('OTP verification')),
      body: AppTheme.decoratedPage(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Container(
              decoration: AppTheme.glassCardDecoration(radius: 8),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: AppTheme.heroGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.sms_outlined,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Verify your phone',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the 6-digit code sent to ${otp.phone}.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (otp.expiresInSeconds > 0) ...[
                    const SizedBox(height: 10),
                    _InfoPill(
                      icon: Icons.timer_outlined,
                      label: 'Expires in ${otp.expiresInSeconds ~/ 60} minutes',
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.pureWhite.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderGray),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x146C3117),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Verification code',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  _buildCodePreview(context),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _codeController,
                    enabled: !_isVerifying,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Enter OTP',
                      counterText: '',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  if (otp.debugVerificationCode != null &&
                      otp.debugVerificationCode!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _InfoPill(
                      icon: Icons.code_rounded,
                      label: 'Development code: ${otp.debugVerificationCode}',
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _isVerifying ? null : _submit,
                    icon: const Icon(Icons.verified_user_outlined),
                    label: Text(_isVerifying ? 'Verifying...' : 'Verify OTP'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _isVerifying
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel checkout'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCodePreview(BuildContext context) {
    final code = _codeController.text;
    return Row(
      children: List.generate(6, (index) {
        final digit = index < code.length ? code[index] : '';
        return Expanded(
          child: Container(
            height: 52,
            margin: EdgeInsets.only(right: index == 5 ? 0 : 8),
            decoration: BoxDecoration(
              color: AppTheme.cream.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: digit.isEmpty ? AppTheme.borderGray : AppTheme.emberRed,
                width: digit.isEmpty ? 1 : 1.6,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              digit.isEmpty ? '-' : digit,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: digit.isEmpty
                    ? AppTheme.darkCarbon.withValues(alpha: 0.38)
                    : AppTheme.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
      }),
    );
  }

  void _submit() {
    if (_isVerifying) {
      return;
    }
    final code = _codeController.text.trim();
    if (code.length != 6) {
      showErrorSnackBar(context, 'Enter the 6-digit OTP');
      return;
    }
    setState(() => _isVerifying = true);
    Navigator.of(context).pop(code);
  }

  void _onCodeChanged() {
    if (mounted) {
      setState(() {});
    }
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.moss),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppTheme.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
