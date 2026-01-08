import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _pinController = TextEditingController();
  bool _showPinField = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _loginAsStudent() {
    context.read<AuthProvider>().loginAsStudent();
  }

  void _loginAsCounselor() {
    if (!_showPinField) {
      setState(() {
        _showPinField = true;
        _errorMessage = null;
      });
      return;
    }

    final pin = _pinController.text;
    if (pin.length != 4) {
      setState(() => _errorMessage = 'PIN must be 4 digits');
      return;
    }

    final success = context.read<AuthProvider>().loginAsCounselor(pin);
    if (!success) {
      setState(() => _errorMessage = 'Incorrect PIN');
      _pinController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Icon
              Icon(
                Icons.school,
                size: 80.sp,
                color: Theme.of(context).colorScheme.primary,
              ),
              SizedBox(height: 16.h),

              // App Title
              Text(
                'UniCriteria',
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              SizedBox(height: 8.h),

              // Subtitle
              Text(
                'University Admission Criteria',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 48.h),

              // Student Mode Button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: _loginAsStudent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'Continue as Student',
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Counselor Mode Button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: OutlinedButton(
                  onPressed: _loginAsCounselor,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'Sign in as Counselor',
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ),
              ),

              // PIN Field (shown when counselor is selected)
              if (_showPinField) ...[
                SizedBox(height: 24.h),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24.sp, letterSpacing: 8.w),
                  decoration: InputDecoration(
                    hintText: 'Enter PIN',
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    errorText: _errorMessage,
                  ),
                  onSubmitted: (_) => _loginAsCounselor(),
                ),
                SizedBox(height: 16.h),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showPinField = false;
                      _errorMessage = null;
                      _pinController.clear();
                    });
                  },
                  child: const Text('Cancel'),
                ),
              ],

              const Spacer(),

              // Footer
              Text(
                'Paul Valery School, Meknes',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
