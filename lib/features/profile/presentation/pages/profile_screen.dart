import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'User');
  final _ageController = TextEditingController(text: '30');
  final _weightController = TextEditingController(text: '70');
  final _heightController = TextEditingController(text: '175');

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent, // Allow ThemeScaffold gradient
      appBar: AppBar(
        title: Text(
          'My Profile',
          style: TextStyle(color: AppColors.getTextPrimary(isDark)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(isDark)),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: AppColors.primaryAccent),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Profile Saved')));
                // TODO: Save to database
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildAvatar(isDark),
              const SizedBox(height: 32),
              NeumorphicCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildTextField(
                      'Name',
                      _nameController,
                      TextInputType.name,
                      isDark,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      'Age',
                      _ageController,
                      TextInputType.number,
                      isDark,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      'Weight (kg)',
                      _weightController,
                      TextInputType.number,
                      isDark,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      'Height (cm)',
                      _heightController,
                      TextInputType.number,
                      isDark,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(bool isDark) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? AppColors.darkBackgroundCenter : AppColors.background,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.white.withOpacity(0.8),
            offset: const Offset(-4, -4),
            blurRadius: 8,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.5 : 0.1),
            offset: const Offset(4, 4),
            blurRadius: 8,
          ),
        ],
        border: isDark
            ? Border.all(color: Colors.blue.withOpacity(0.3), width: 2)
            : null,
      ),
      child: Icon(
        Icons.person,
        size: 64,
        color: AppColors.getTextSecondary(isDark),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    TextInputType type,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.getTextSecondary(isDark),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: isDark
                ? Border.all(color: Colors.white.withOpacity(0.1))
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                offset: const Offset(2, 2),
                blurRadius: 4,
                spreadRadius: 1,
              ),
              if (!isDark)
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-2, -2),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: type,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter $label';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
