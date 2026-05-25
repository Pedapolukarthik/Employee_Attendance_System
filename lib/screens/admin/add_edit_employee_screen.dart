import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/employee.dart';
import '../../providers/employee_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class AddEditEmployeeScreen extends StatefulWidget {
  final Employee? employee;

  const AddEditEmployeeScreen({
    Key? key,
    this.employee,
  }) : super(key: key);

  @override
  State<AddEditEmployeeScreen> createState() => _AddEditEmployeeScreenState();
}

class _AddEditEmployeeScreenState extends State<AddEditEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  
  String _selectedDept = 'Engineering';
  String _selectedRole = 'employee';

  final List<String> _departments = [
    'Engineering',
    'Human Resources',
    'Finance',
    'Marketing',
    'Product Management',
    'Sales',
    'Operations'
  ];

  final List<String> _roles = ['employee', 'admin'];

  bool get isEditMode => widget.employee != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final emp = widget.employee!;
      _nameController.text = emp.name;
      _emailController.text = emp.email;
      _selectedDept = emp.department;
      _selectedRole = emp.role;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);

    Employee targetEmployee;
    if (isEditMode) {
      targetEmployee = widget.employee!.copyWith(
        name: _nameController.text.trim(),
        department: _selectedDept,
        role: _selectedRole,
      );
    } else {
      // Auto generate a Firestore document ID to register pre-saved profile
      final mockId = FirebaseFirestore.instance.collection('employees').doc().id;
      targetEmployee = Employee(
        employeeId: mockId,
        name: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        department: _selectedDept,
        role: _selectedRole,
        createdAt: DateTime.now(),
      );
    }

    bool success;
    if (isEditMode) {
      success = await employeeProvider.editEmployee(targetEmployee);
    } else {
      success = await employeeProvider.addEmployee(targetEmployee);
    }

    if (success && mounted) {
      AppConstants.showSnackBar(
        context,
        isEditMode ? 'Employee updated successfully!' : 'Employee pre-profile created!',
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      AppConstants.showSnackBar(
        context,
        employeeProvider.errorMessage ?? 'Operation failed. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final employeeProvider = Provider.of<EmployeeProvider>(context);

    return Scaffold(
      backgroundColor: isDark ? AppConstants.darkBg : AppConstants.lightBg,
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Employee Details' : 'Add Employee Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isEditMode) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppConstants.accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, color: AppConstants.accentColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Note: Creating a profile pre-configures details for an employee email. When the employee registers through the app using this exact email, their account links automatically.',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Full Name field
                Text(
                  'Full Name',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _nameController,
                  labelText: 'Employee name',
                  hintText: 'John Doe',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Email field
                Text(
                  'Email Address',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  enabled: !isEditMode,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.inter(
                    color: !isEditMode
                        ? (isDark ? AppConstants.darkTextPrimary : AppConstants.lightTextPrimary)
                        : Colors.grey,
                    fontSize: 15,
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Email is required';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Employee email',
                    hintText: 'name@company.com',
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                    ),
                    filled: true,
                    fillColor: isEditMode
                        ? (isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02))
                        : (isDark ? AppConstants.darkCard : Colors.white),
                    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.white12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Department Select
                Text(
                  'Department',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedDept,
                  items: _departments.map((dept) {
                    return DropdownMenuItem<String>(
                      value: dept,
                      child: Text(dept, style: GoogleFonts.inter()),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedDept = val;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.corporate_fare_rounded,
                      color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                    ),
                    filled: true,
                    fillColor: isDark ? AppConstants.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Role Select
                Text(
                  'Access Role',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  items: _roles.map((role) {
                    return DropdownMenuItem<String>(
                      value: role,
                      child: Text(role.toUpperCase(), style: GoogleFonts.inter()),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedRole = val;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.admin_panel_settings_rounded,
                      color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                    ),
                    filled: true,
                    fillColor: isDark ? AppConstants.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 36),

                // Save button
                CustomButton(
                  text: isEditMode ? 'Update Employee Profile' : 'Pre-register Employee Profile',
                  isLoading: employeeProvider.isLoading,
                  onPressed: _handleSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
