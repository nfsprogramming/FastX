import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../core/motion/fastx_motion.dart';
import '../core/widgets/fastx_loader.dart';

class CreateShipmentScreen extends StatefulWidget {
  const CreateShipmentScreen({super.key});

  @override
  State<CreateShipmentScreen> createState() => _CreateShipmentScreenState();
}

class _CreateShipmentScreenState extends State<CreateShipmentScreen> {
  int _currentStep = 0;
  int _previousStep = -1;
  final int _totalSteps = 4;

  bool _isSubmitting = false;
  bool _isSuccess = false;

  // Shared Form State
  final TextEditingController _originCtrl = TextEditingController();
  final TextEditingController _destCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  bool _isParcel = true;
  bool _isFragile = false;
  String _selectedSpeed = "Express";

  // Validation State
  String? _validationError;

  @override
  void dispose() {
    _originCtrl.dispose();
    _destCtrl.dispose();
    _phoneCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  bool _validateCurrentStep() {
    setState(() => _validationError = null);
    if (_currentStep == 0) {
      if (_originCtrl.text.trim().isEmpty) {
        setState(() => _validationError = "Enter a valid origin address.");
        return false;
      }
    } else if (_currentStep == 1) {
      if (_destCtrl.text.trim().isEmpty) {
        setState(() => _validationError = "Enter a valid destination address.");
        return false;
      }
    } else if (_currentStep == 2) {
      if (_weightCtrl.text.trim().isEmpty) {
        setState(() => _validationError = "Enter a valid package weight.");
        return false;
      }
    }
    return true;
  }

  void _nextStep() async {
    if (!_validateCurrentStep()) return;

    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _previousStep = _currentStep;
        _currentStep++;
      });
    } else {
      // Simulate Submit
      setState(() => _isSubmitting = true);
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _isSuccess = true;
      });
    }
  }

  void _prevStep() {
    if (_isSubmitting || _isSuccess) return;
    setState(() => _validationError = null);

    if (_currentStep > 0) {
      setState(() {
        _previousStep = _currentStep;
        _currentStep--;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: FastXTheme.textMain),
          onPressed: _prevStep,
        ),
        title: _isSuccess
            ? const SizedBox.shrink()
            : _ShippingJourneyProgress(
                current: _currentStep,
                total: _totalSteps,
              ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: AnimatedSwitcher(
                  duration: FastXMotion.standard,
                  switchInCurve: FastXMotion.smoothTransition,
                  switchOutCurve: FastXMotion.smoothTransition,
                  layoutBuilder:
                      (Widget? currentChild, List<Widget> previousChildren) {
                        return Stack(
                          alignment: Alignment.topCenter,
                          children: <Widget>[
                            ...previousChildren,
                            ?currentChild,
                          ],
                        );
                      },
                  transitionBuilder: (child, animation) {
                    bool isMovingForward = _currentStep > _previousStep;
                    bool isAppearing = false;
                    if (child.key is ValueKey<int>) {
                      isAppearing =
                          (child.key as ValueKey<int>).value == _currentStep;
                    } else if (child.key == const ValueKey('success')) {
                      isAppearing = _isSuccess;
                    }

                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: isAppearing
                              ? Offset(0, isMovingForward ? 0.05 : -0.05)
                              : Offset(0, isMovingForward ? -0.05 : 0.05),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _buildCurrentStep(),
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    if (_isSuccess) {
      return _SuccessStateScreen(key: const ValueKey('success'));
    }

    Widget content;
    switch (_currentStep) {
      case 0:
        content = _StepOrigin(
          key: const ValueKey(0),
          ctrl: _originCtrl,
          onSavedAddressTap: (address) {
            setState(() {
              _originCtrl.text = address;
              _validationError = null;
            });
          },
        );
        break;
      case 1:
        content = _StepDestination(
          key: const ValueKey(1),
          originText: _originCtrl.text,
          destCtrl: _destCtrl,
          phoneCtrl: _phoneCtrl,
        );
        break;
      case 2:
        content = _StepPackage(
          key: const ValueKey(2),
          weightCtrl: _weightCtrl,
          isParcel: _isParcel,
          onTypeChanged: (val) => setState(() => _isParcel = val),
          isFragile: _isFragile,
          onFragileChanged: (val) => setState(() => _isFragile = val),
        );
        break;
      case 3:
        content = _StepReview(
          key: const ValueKey(3),
          origin: _originCtrl.text,
          destination: _destCtrl.text,
          isParcel: _isParcel,
          weight: _weightCtrl.text,
          selectedSpeed: _selectedSpeed,
          onSpeedChanged: (val) => setState(() => _selectedSpeed = val),
        );
        break;
      default:
        content = const SizedBox.shrink();
    }

    return Column(
      key: ValueKey(_currentStep),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        content,
        if (_validationError != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.alertCircle,
                  color: Colors.redAccent,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  _validationError!,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Colors.redAccent),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBottomBar() {
    if (_isSuccess) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FastXTheme.canvas,
        border: Border(
          top: BorderSide(color: FastXTheme.border.withValues(alpha: 0.5)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: FastXPressAnimation(
          onTap: _isSubmitting ? null : _nextStep,
          child: AnimatedContainer(
            duration: FastXMotion.standard,
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: FastXTheme.textMain,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: FastXMotion.standard,
                child: _isSubmitting
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const FastXLoader(
                            size: 20,
                            color: FastXTheme.surface,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "Creating...",
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: FastXTheme.surface),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _currentStep == _totalSteps - 1
                                ? "Create Shipment"
                                : "Continue",
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: FastXTheme.surface,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          if (_currentStep < _totalSteps - 1) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              LucideIcons.arrowRight,
                              size: 18,
                              color: FastXTheme.surface,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShippingJourneyProgress extends StatelessWidget {
  final int current;
  final int total;

  const _ShippingJourneyProgress({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total * 2 - 1, (index) {
        if (index % 2 == 0) {
          final stepIndex = index ~/ 2;
          final isActive = stepIndex <= current;
          final isCompleted = stepIndex < current;

          return AnimatedContainer(
            duration: FastXMotion.standard,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? FastXTheme.textMain : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive ? FastXTheme.textMain : FastXTheme.border,
              ),
            ),
            child: Row(
              children: [
                if (isCompleted)
                  const Padding(
                    padding: EdgeInsets.only(right: 4.0),
                    child: Icon(
                      LucideIcons.check,
                      size: 12,
                      color: FastXTheme.surface,
                    ),
                  ),
                Text(
                  "0${stepIndex + 1}",
                  style: TextStyle(
                    color: isActive ? FastXTheme.surface : FastXTheme.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        } else {
          final stepIndex = index ~/ 2;
          final isActive = stepIndex < current;
          return AnimatedContainer(
            duration: FastXMotion.standard,
            width: 16,
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color: isActive ? FastXTheme.textMain : FastXTheme.borderLight,
          );
        }
      }),
    );
  }
}

class _StepOrigin extends StatelessWidget {
  final TextEditingController ctrl;
  final Function(String) onSavedAddressTap;

  const _StepOrigin({
    super.key,
    required this.ctrl,
    required this.onSavedAddressTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "WHERE IS IT STARTING?",
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        Text("Origin", style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 32),
        TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: "Search address",
            prefixIcon: Icon(LucideIcons.search),
          ),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 32),
        Text("Saved Addresses", style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 16),
        _buildAddressCard(
          context,
          "Home",
          "123 Ocean Avenue, CA 90401",
          ctrl.text == "123 Ocean Avenue, CA 90401",
        ),
        _buildAddressCard(
          context,
          "Office",
          "555 Tech Square, CA 94107",
          ctrl.text == "555 Tech Square, CA 94107",
        ),
      ],
    );
  }

  Widget _buildAddressCard(
    BuildContext context,
    String title,
    String address,
    bool isSelected,
  ) {
    return FastXPressAnimation(
      onTap: () => onSavedAddressTap(address),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? FastXTheme.accentBlue.withValues(alpha: 0.05)
              : FastXTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? FastXTheme.accentBlue : FastXTheme.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              LucideIcons.mapPin,
              color: isSelected ? FastXTheme.accentBlue : FastXTheme.textMuted,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(address, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            if (isSelected)
              const Icon(LucideIcons.check, color: FastXTheme.accentBlue),
          ],
        ),
      ),
    );
  }
}

class _StepDestination extends StatelessWidget {
  final String originText;
  final TextEditingController destCtrl;
  final TextEditingController phoneCtrl;

  const _StepDestination({
    super.key,
    required this.originText,
    required this.destCtrl,
    required this.phoneCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "WHERE IS IT GOING?",
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        Text("Destination", style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 32),

        // Vertical Route Indicator
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: FastXTheme.textMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      originText,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: FastXTheme.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Container(
                margin: const EdgeInsets.only(left: 3, top: 4, bottom: 4),
                width: 2,
                height: 24,
                color: FastXTheme.borderLight,
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: FastXTheme.textMain,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    "F+X DESTINATION",
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: FastXTheme.textMain),
                  ),
                ],
              ),
            ],
          ),
        ),

        TextField(
          controller: destCtrl,
          decoration: const InputDecoration(
            hintText: "Search or enter address",
            prefixIcon: Icon(LucideIcons.map),
          ),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: phoneCtrl,
          decoration: const InputDecoration(
            hintText: "Recipient's phone",
            prefixIcon: Icon(LucideIcons.phone),
          ),
          keyboardType: TextInputType.phone,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _StepPackage extends StatelessWidget {
  final TextEditingController weightCtrl;
  final bool isParcel;
  final Function(bool) onTypeChanged;
  final bool isFragile;
  final Function(bool) onFragileChanged;

  const _StepPackage({
    super.key,
    required this.weightCtrl,
    required this.isParcel,
    required this.onTypeChanged,
    required this.isFragile,
    required this.onFragileChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "PACKAGE DETAILS",
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        Text("Package", style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => onTypeChanged(false),
                child: _buildTypeCard(
                  context,
                  "Document",
                  LucideIcons.fileText,
                  !isParcel,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => onTypeChanged(true),
                child: _buildTypeCard(
                  context,
                  "Parcel",
                  LucideIcons.package,
                  isParcel,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text("Weight (kg)", style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 12),
        TextField(
          controller: weightCtrl,
          decoration: const InputDecoration(hintText: "e.g. 2.5"),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: FastXTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: FastXTheme.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Fragile Items",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Requires extra care",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              Switch(
                value: isFragile,
                onChanged: onFragileChanged,
                activeTrackColor: FastXTheme.accentBlue.withValues(alpha: 0.5),
                activeThumbColor: FastXTheme.accentBlue,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypeCard(
    BuildContext context,
    String title,
    IconData icon,
    bool isSelected,
  ) {
    return FastXPressAnimation(
      child: AnimatedContainer(
        duration: FastXMotion.standard,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? FastXTheme.accentBlue.withValues(alpha: 0.05)
              : FastXTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? FastXTheme.accentBlue : FastXTheme.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? FastXTheme.accentBlue : FastXTheme.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: isSelected ? FastXTheme.accentBlue : FastXTheme.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepReview extends StatelessWidget {
  final String origin;
  final String destination;
  final bool isParcel;
  final String weight;
  final String selectedSpeed;
  final Function(String) onSpeedChanged;

  const _StepReview({
    super.key,
    required this.origin,
    required this.destination,
    required this.isParcel,
    required this.weight,
    required this.selectedSpeed,
    required this.onSpeedChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "ALMOST DONE",
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        Text("Review", style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 32),

        // Delivery Journey Summary
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: FastXTheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: FastXTheme.borderLight),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: FastXTheme.canvas,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: FastXTheme.textMain,
                            width: 2,
                          ),
                        ),
                      ),
                      Container(
                        width: 2,
                        height: 32,
                        color: FastXTheme.textMain,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: FastXTheme.textMain,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "F+X",
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: FastXTheme.surface,
                                fontSize: 8,
                              ),
                        ),
                      ),
                      Container(
                        width: 2,
                        height: 32,
                        color: FastXTheme.textMain,
                      ),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: FastXTheme.textMain,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "ORIGIN",
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          origin,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 38),
                        Text(
                          "DESTINATION",
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          destination,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "PACKAGE",
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isParcel ? "Parcel" : "Document",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "WEIGHT",
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${weight}kg",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),
        Text("Delivery Speed", style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        _buildSpeedOption(context, "Express", "Arrives today", "\$24.00"),
        _buildSpeedOption(context, "Standard", "Arrives in 2 days", "\$12.00"),
      ],
    );
  }

  Widget _buildSpeedOption(
    BuildContext context,
    String title,
    String subtitle,
    String price,
  ) {
    final isSelected = selectedSpeed == title;
    return FastXPressAnimation(
      onTap: () => onSpeedChanged(title),
      child: AnimatedContainer(
        duration: FastXMotion.standard,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? FastXTheme.accentBlue.withValues(alpha: 0.05)
              : FastXTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? FastXTheme.accentBlue : FastXTheme.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            Text(price, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _SuccessStateScreen extends StatelessWidget {
  const _SuccessStateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: FastXTheme.textMain,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: FastXTheme.textMain.withValues(alpha: 0.2),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: const Icon(
                LucideIcons.check,
                size: 48,
                color: FastXTheme.surface,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "Shipment Created",
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: FastXTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: FastXTheme.borderLight),
              ),
              child: Column(
                children: [
                  Text(
                    "FX10294",
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(letterSpacing: 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: FastXTheme.surface,
                foregroundColor: FastXTheme.textMain,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: FastXTheme.border),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Return to Home"),
            ),
          ],
        ),
      ),
    );
  }
}
