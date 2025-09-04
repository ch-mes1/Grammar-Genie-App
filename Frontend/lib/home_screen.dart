import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:grammar_genie_app/api/grammar_api_service.dart';
import 'package:grammar_genie_app/login_screen.dart';
import 'package:grammar_genie_app/theme.dart';

class HomeScreen extends StatefulWidget {
  // This is the parameter that allows the screen to know if the user is a guest.
  // It's set to 'false' by default for logged-in users.
  final bool isGuest;

  const HomeScreen({Key? key, this.isGuest = false}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATE VARIABLES ---
  final TextEditingController _inputController = TextEditingController();
  String _selectedLanguage = 'english';
  String _correctedText = '';
  bool _isLoading = false;

  // State for guest usage tracking
  int _guestCorrectionCount = 0;
  static const int _guestCorrectionLimit = 10;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  // --- CORE LOGIC ---

  Future<void> _getCorrection() async {
    // 1. Check if the user is a guest and has reached their limit.
    if (widget.isGuest && _guestCorrectionCount >= _guestCorrectionLimit) {
      _showGuestLimitDialog();
      return;
    }

    if (_inputController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _correctedText = '';
    });

    try {
      final result = await GrammarApiService.correctText(
        _inputController.text,
        _selectedLanguage,
      );

      // 2. If the user is a guest, increment their usage count.
      if (widget.isGuest) {
        setState(() {
          _guestCorrectionCount++;
        });
      }
      setState(() {
        _correctedText = result;
      });
    } catch (e) {
      setState(() {
        _correctedText = 'An error occurred. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  void _showGuestLimitDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: kCardColor,
          title: Text("Guest Limit Reached",
              style:
                  AppTextStyles.bodyText.copyWith(fontWeight: FontWeight.bold)),
          content: Text(
              "You've used your 10 free corrections. Please sign up to continue using Grammar Genie!",
              style: AppTextStyles.bodyText),
          actions: <Widget>[
            TextButton(
              child: Text("Sign Up / Login",
                  style: AppTextStyles.bodyText.copyWith(
                      color: kPrimaryColor, fontWeight: FontWeight.bold)),
              onPressed: () {
                // The _signOut function will take them to the login screen
                _signOut();
              },
            ),
            TextButton(
              child: Text("Later",
                  style: AppTextStyles.bodyText.copyWith(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // --- BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Grammar Genie',
            style: AppTextStyles.headline1.copyWith(fontSize: 20)),
        backgroundColor: kBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false, // Prevents a back button
        actions: [
          // The logout button is ONLY visible if the user is NOT a guest.
          if (!widget.isGuest)
            IconButton(
              icon: const Icon(Icons.logout, color: kTextColorPrimary),
              onPressed: _signOut,
              tooltip: 'Sign Out',
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kBackgroundColor, kGradientEndColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildLanguageSelector(),
            const SizedBox(height: 16),
            _buildInputCard(),
            const SizedBox(height: 24),
            _buildCorrectButton(),
            const SizedBox(height: 24),
            // The remaining corrections counter is ONLY visible if the user is a guest.
            if (widget.isGuest)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Center(
                  child: Text(
                    '${_guestCorrectionLimit - _guestCorrectionCount} of $_guestCorrectionLimit corrections remaining',
                    style: AppTextStyles.subtitle1.copyWith(fontSize: 14),
                  ),
                ),
              ),
            _buildOutputCard(),
          ],
        ),
      ),
    );
  }

  // --- UI BUILDER WIDGETS ---

  Widget _buildLanguageSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: kGradientEndColor,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedLanguage,
          isExpanded: true,
          dropdownColor: kGradientEndColor,
          icon: const Icon(Icons.arrow_drop_down, color: kAccentColor),
          style: AppTextStyles.subtitle1,
          items: const [
            DropdownMenuItem(value: 'english', child: Text('English')),
            DropdownMenuItem(value: 'french', child: Text('French')),
            DropdownMenuItem(value: 'spanish', child: Text('Spanish')),
          ],
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedLanguage = newValue;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      color: kCardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _inputController,
          style: AppTextStyles.bodyText,
          maxLines: 8,
          minLines: 5,
          decoration: InputDecoration(
            hintText: 'Enter text to correct...',
            hintStyle:
                AppTextStyles.subtitle1.copyWith(color: Colors.grey[500]),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCorrectButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        shadowColor: Colors.transparent,
      ),
      onPressed: _isLoading ? null : _getCorrection,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kAccentColor, kPrimaryColor]),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Container(
          alignment: Alignment.center,
          height: 50,
          child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text('Correct Grammar', style: AppTextStyles.buttonText),
        ),
      ),
    );
  }

  Widget _buildOutputCard() {
    return Card(
      color: kSuccessColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 48, 16),
                  child: Text(
                    _correctedText.isEmpty
                        ? 'Your corrected text will appear here.'
                        : _correctedText,
                    style: AppTextStyles.bodyText
                        .copyWith(color: kSuccessTextColor),
                  ),
                ),
              ),
            ],
          ),
          if (_correctedText.isNotEmpty && !_correctedText.startsWith('Error:'))
            IconButton(
              icon: const Icon(Icons.copy, color: kSuccessTextColor, size: 22),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _correctedText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Copied to clipboard!'),
                    duration: Duration(seconds: 2),
                    backgroundColor: kPrimaryColor,
                  ),
                );
              },
              tooltip: 'Copy Text',
            ),
        ],
      ),
    );
  }
}
