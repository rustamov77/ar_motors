import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/car.dart';
import '../models/inquiry.dart';
import '../data/app_state.dart';
import '../theme/locale_provider.dart';
import '../widgets/app_theme.dart';

class InquiryScreen extends StatefulWidget {
  final Car? car;
  const InquiryScreen({super.key, this.car});

  @override
  State<InquiryScreen> createState() => _InquiryScreenState();
}

class _InquiryScreenState extends State<InquiryScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  bool _submitted = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppState state, AppStrings s) async {
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.fillNamePhone),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
      await state.addInquiry(
        Inquiry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          carId: widget.car?.id ?? '',
          carName: widget.car?.fullName ?? s.generalRequest,
          carPrice: widget.car?.priceFormatted ?? '',
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          message: _messageController.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
      setState(() {
        _loading = false;
        _submitted = true;
      });
    } catch (_) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.read<LocaleProvider>().s.sendError,
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final s = context.watch<LocaleProvider>().s;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(s.leaveRequest, style: GoogleFonts.nunito()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _submitted ? _successView(s) : _formView(state, s),
    );
  }

  Widget _successView(AppStrings s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.success, width: 2),
              ),
              child:
                  const Icon(Icons.check, color: AppTheme.success, size: 40),
            ),
            const SizedBox(height: 24),
            Text(
              s.applicationSent,
              style: GoogleFonts.nunito(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              s.managerWillContact,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.returnToCatalog),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formView(AppState state, AppStrings s) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.car != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppTheme.accent.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        widget.car!.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.directions_car,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.car!.fullName,
                          style: GoogleFonts.nunito(
                            color:
                                Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.car!.priceFormatted,
                          style: GoogleFonts.nunito(
                            color: AppTheme.accent,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          Text(
            s.yourDetails,
            style: GoogleFonts.nunito(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),

          _label(s.yourName),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            style:
                TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: s.enterName,
              prefixIcon: Icon(
                Icons.person_outline,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.3),
              ),
            ),
          ),
          const SizedBox(height: 16),

          _label(s.phoneNumber),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneController,
            style:
                TextStyle(color: Theme.of(context).colorScheme.onSurface),
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '+998 90 000 00 00',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 16),

          _label(s.messageOptional),
          const SizedBox(height: 8),
          TextField(
            controller: _messageController,
            style:
                TextStyle(color: Theme.of(context).colorScheme.onSurface),
            maxLines: 4,
            decoration: InputDecoration(
              hintText: s.messagePlaceholder,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : () => _submit(state, s),
              child: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                    )
                  : Text(s.sendApplication),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              s.privacyAgreement,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.3),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: GoogleFonts.nunito(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
