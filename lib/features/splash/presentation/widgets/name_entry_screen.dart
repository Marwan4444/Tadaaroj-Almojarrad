import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

/// Required full-screen name entry. System back cannot dismiss this screen.
class NameEntryScreen extends StatefulWidget {
  const NameEntryScreen({required this.onSubmit, super.key});

  final Future<void> Function(String name) onSubmit;

  @override
  State<NameEntryScreen> createState() => _NameEntryScreenState();
}

class _NameEntryScreenState extends State<NameEntryScreen> {
  final _nameController = TextEditingController();
  final _nameFocusNode = FocusNode();
  String? _errorText;
  bool _isSubmitting = false;

  static final RegExp _nameRegex = RegExp(
    r'^[\u0600-\u065F\u0660-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFFa-zA-Z\s]+$',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final name = _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) {
      setState(() => _errorText = 'الاسم مطلوب للمتابعة.');
      _nameFocusNode.requestFocus();
      return;
    }
    if (!_nameRegex.hasMatch(name)) {
      setState(() => _errorText = 'اكتب الاسم بحروف عربية أو إنجليزية فقط.');
      _nameFocusNode.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      await widget.onSubmit(name);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorText = 'تعذر حفظ الاسم. حاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                AppColors.backgroundGradientStart,
                AppColors.background,
                AppColors.backgroundGradientEnd,
              ],
            ),
          ),
          child: Stack(
            children: [
              const _NameScreenOrb(
                alignment: Alignment(-1.15, -0.95),
                size: 230,
                color: Color(0x1F648FF5),
              ),
              const _NameScreenOrb(
                alignment: Alignment(1.18, 0.95),
                size: 280,
                color: Color(0x1A9B8AF4),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(26, 32, 26, 26),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.95),
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x18213B68),
                              blurRadius: 36,
                              offset: Offset(0, 18),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0.14),
                                    AppColors.glowViolet.withValues(
                                      alpha: 0.18,
                                    ),
                                  ],
                                ),
                                border: Border.all(
                                  color: AppColors.primaryLight,
                                ),
                              ),
                              child: const Icon(
                                Icons.person_outline_rounded,
                                color: AppColors.primaryDark,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              AppStrings.appName,
                              style: TextStyle(
                                color: AppColors.primaryDark.withValues(
                                  alpha: 0.85,
                                ),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'أهلاً بك',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'الاسم مطلوب للدخول إلى التطبيق واستخدامه. أدخل اسمك للمتابعة.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                                height: 1.8,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'الاسم',
                                style: TextStyle(
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.9,
                                  ),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 9),
                            TextField(
                              controller: _nameController,
                              focusNode: _nameFocusNode,
                              enabled: !_isSubmitting,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              keyboardType: TextInputType.name,
                              maxLength: 50,
                              onSubmitted: (_) => _submit(),
                              onChanged: (_) {
                                if (_errorText != null) {
                                  setState(() => _errorText = null);
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'اكتب اسمك هنا',
                                errorText: _errorText,
                                counterText: '',
                                prefixIcon: const Icon(
                                  Icons.badge_outlined,
                                  color: AppColors.primaryDark,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFF),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 17,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.6,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.error,
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.error,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: _isSubmitting ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: AppColors.primary
                                      .withValues(alpha: 0.65),
                                  elevation: 5,
                                  shadowColor: AppColors.primary.withValues(
                                    alpha: 0.25,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 23,
                                        height: 23,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'متابعة',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          SizedBox(width: 9),
                                          Icon(
                                            Icons.arrow_back_rounded,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'أدخل الاسم للمتابعة إلى التطبيق',
                              style: TextStyle(
                                color: AppColors.textMuted.withValues(
                                  alpha: 0.95,
                                ),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameScreenOrb extends StatelessWidget {
  const _NameScreenOrb({
    required this.alignment,
    required this.size,
    required this.color,
  });

  final Alignment alignment;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
