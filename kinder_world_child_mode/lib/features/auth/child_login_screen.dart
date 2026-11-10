// ignore_for_file: prefer_const_constructors
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/app.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/data/child_avatar_catalog.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/child_profile.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/core/providers/auth_controller.dart';
import 'package:kinder_world/core/providers/maintenance_mode_provider.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/services/child_profiles_view_service.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/core/utils/email_validation.dart';
import 'package:kinder_world/core/widgets/avatar_view.dart';
import 'package:kinder_world/core/widgets/picture_password_row.dart';
import 'package:kinder_world/features/child_mode/paywall/child_paywall_screen.dart';
import 'package:kinder_world/features/auth/widgets/child_login_picture_password_picker.dart';
import 'package:kinder_world/router.dart';
import 'package:kinder_world/core/utils/color_compat.dart';

class ChildLoginScreen extends ConsumerStatefulWidget {
  const ChildLoginScreen({super.key});

  @override
  ConsumerState<ChildLoginScreen> createState() => _ChildLoginScreenState();
}

class _ChildLoginScreenState extends ConsumerState<ChildLoginScreen> {
  final TextEditingController _childNameController = TextEditingController();
  final TextEditingController _childIdController = TextEditingController();
  late Future<List<ChildProfile>> _childrenFuture;
  int _childrenRequestId = 0;

  final List<String> _selectedPictures = [];
  String? _selectedChildId;
  ChildProfile? _selectedChildProfile;
  bool _isLoading = false;
  String? _error;
  OverlayEntry? _topMessageEntry;

  final List<PicturePasswordOption> _pictureOptions = picturePasswordOptions;

  OutlineInputBorder _loginBorder(ColorScheme colors) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.outlineVariant),
      );

  InputDecoration _buildLoginDecoration(
    BuildContext context, {
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: colors.onSurfaceVariant),
      suffixIcon: suffix,
      filled: true,
      fillColor: colors.surfaceContainerHighest,
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
      ),
      enabledBorder: _loginBorder(colors),
      focusedBorder: _loginBorder(colors).copyWith(
        borderSide: BorderSide(color: colors.primary, width: 1.6),
      ),
      errorBorder: _loginBorder(colors).copyWith(
        borderSide: BorderSide(color: colors.error, width: 1.6),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _childrenFuture = _loadChildren();
  }

  @override
  void dispose() {
    try {
      _topMessageEntry?.remove();
    } catch (_) {
      // ignore: overlay may already be detached when widget is disposed
    }
    _topMessageEntry = null;
    _childNameController.dispose();
    _childIdController.dispose();
    super.dispose();
  }

  Future<List<ChildProfile>> _loadChildren() async {
    final requestId = ++_childrenRequestId;
    return ref.read(childProfilesViewServiceProvider).loadAllChildren(
          defaultAvatar: defaultChildAvatarId,
          onRemoteSynced: (children) {
            if (!mounted || requestId != _childrenRequestId) return;
            setState(() {
              _childrenFuture = Future<List<ChildProfile>>.value(children);
            });
          },
        );
  }

  void _refreshChildren() {
    setState(() {
      _childrenFuture = _loadChildren();
    });
  }

  void _showTopMessage(String message, {bool isError = true}) {
    if (!mounted) return;
    try {
      _topMessageEntry?.remove();
    } catch (_) {
      // ignore: entry may already be detached
    }
    _topMessageEntry = null;
    final textDirection = Directionality.of(context);
    _topMessageEntry = OverlayEntry(
      builder: (overlayContext) {
        return Positioned(
          top: MediaQuery.of(overlayContext).padding.top + 12,
          left: 16,
          right: 16,
          child: Directionality(
            textDirection: textDirection,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isError
                      ? Theme.of(context).colorScheme.error
                      : context.successColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context)
                          .colorScheme
                          .shadow
                          .withValuesCompat(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.surface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      _topMessageEntry = null;
      return;
    }
    final entry = _topMessageEntry!;
    try {
      overlay.insert(entry);
    } catch (_) {
      _topMessageEntry = null;
      return;
    }
    Future.delayed(const Duration(seconds: 3), () {
      if (_topMessageEntry == entry) {
        try {
          entry.remove();
        } catch (_) {
          // Overlay already disposed (e.g. widget rebuilt in tests)
        }
        _topMessageEntry = null;
      }
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final isInMaintenance = ref.read(maintenanceModeProvider);
    final displayMessage = isInMaintenance ? l10n.maintenanceMode : message;

    setState(() {
      _isLoading = false;
      _error = displayMessage;
    });
    _showTopMessage(displayMessage);
  }

  void _resetSelection() {
    setState(() {
      _selectedChildId = null;
      _selectedChildProfile = null;
      _selectedPictures.clear();
      _error = null;
    });
  }

  void _selectChild(ChildProfile child) {
    setState(() {
      _selectedChildId = child.id;
      _selectedChildProfile = child;
      _selectedPictures.clear();
      _error = null;
    });
  }

  void _queueSelectChild(ChildProfile child) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selectedChildId != null) return;
      _selectChild(child);
    });
  }

  void _togglePicture(String pictureId) {
    if (_isLoading) return;
    setState(() {
      if (_selectedPictures.contains(pictureId)) {
        _selectedPictures.remove(pictureId);
      } else if (_selectedPictures.length < 3) {
        _selectedPictures.add(pictureId);
      }
    });
  }

  ChildProfile? _resolveSelectedChild(List<ChildProfile> children) {
    if (_selectedChildId == null) return null;
    if (_selectedChildProfile != null &&
        _selectedChildProfile!.id == _selectedChildId) {
      return _selectedChildProfile;
    }
    for (final child in children) {
      if (child.id == _selectedChildId) {
        return child;
      }
    }
    return null;
  }

  String _mapChildLoginError(AppLocalizations l10n, String? error) {
    switch (error) {
      case 'child_login_404':
        return l10n.childLoginNotFound;
      case 'child_login_invalid_name':
        return l10n.childLoginInvalidName;
      case 'child_login_401':
        return l10n.childLoginIncorrectPictures;
      case 'child_login_422':
        return l10n.childLoginMissingData;
      case 'child_login_failed':
        return l10n.connectionError;
      default:
        return l10n.loginError;
    }
  }

  String _mapChildRegisterError(AppLocalizations l10n, String? error) {
    switch (error) {
      case 'child_register_404':
        return l10n.childRegisterParentNotFound;
      case 'child_register_401':
        return l10n.childRegisterForbidden;
      case 'child_register_422':
        return l10n.childLoginMissingData;
      case 'child_register_limit':
        return l10n.childRegisterLimitReached;
      default:
        return l10n.registerError;
    }
  }

  Future<bool> _openPaywall() async {
    if (!mounted) return false;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => const ChildPaywallScreen(),
      ),
    );
    return result == true;
  }

  Future<ChildProfile?> _ensureLocalChildProfile(
    String childId,
    ChildProfile? childProfile, {
    String? fallbackName,
  }) async {
    final profile = await ref
        .read(childProfilesViewServiceProvider)
        .ensureLocalChildProfile(
          childId: childId,
          selectedPictures: _selectedPictures,
          defaultAvatar: defaultChildAvatarId,
          childProfile: childProfile,
          fallbackName: fallbackName,
        );
    if (profile != null) {
      _refreshChildren();
    }
    return profile;
  }

  Future<void> _loginWithChildId({
    required String childId,
    required String childName,
    ChildProfile? childProfile,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final trimmedId = childId.trim();
    final trimmedName = childName.trim();

    if (trimmedId.isEmpty ||
        trimmedName.isEmpty ||
        _selectedPictures.length != 3) {
      _showError(l10n.childLoginMissingData);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authController = ref.read(authControllerProvider.notifier);
      final authSuccess = await authController.loginChild(
        childId: trimmedId,
        childName: trimmedName,
        picturePassword: List<String>.from(_selectedPictures),
      );

      if (!authSuccess) {
        final authError = ref.read(authControllerProvider).error;
        _showError(_mapChildLoginError(l10n, authError));
        return;
      }

      final loggedInName = ref.read(authControllerProvider).user?.name;
      final storedProfile = await _ensureLocalChildProfile(
        trimmedId,
        childProfile,
        fallbackName: loggedInName ?? trimmedName,
      );
      if (storedProfile == null) {
        _showError(l10n.childProfileNotFound);
        return;
      }

      final sessionController =
          ref.read(childSessionControllerProvider.notifier);
      final sessionSuccess = await sessionController.startChildSession(
        childId: trimmedId,
        childProfile: storedProfile,
      );

      if (!sessionSuccess) {
        _showError(l10n.failedToStartSession);
        return;
      }

      if (mounted) {
        context.go('/child/home');
      }
    } catch (_) {
      _showError(l10n.loginError);
    }
  }

  Future<void> _showCreateProfileDialog(AppLocalizations l10n) async {
    if (!mounted) return;
    final parentContext = context;
    // Creating a child requires an authenticated parent: the backend ties the
    // new child to the parent's auth token. Typing a parent email is NOT enough
    // (otherwise anyone could add children under someone else's account), so
    // without a signed-in parent the request always fails with 401. Detect that
    // up front and send the user to the parent login instead of letting them
    // fill the whole form and hit a confusing failure at the end.
    final parentAccessToken =
        await ref.read(secureStorageProvider).getParentAccessToken();
    if (!mounted) return;
    if (parentAccessToken == null || parentAccessToken.trim().isEmpty) {
      final goToLogin = await showDialog<bool>(
        // ignore: use_build_context_synchronously
        context: parentContext,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.createChildProfile),
          content: Text(l10n.childRegisterForbidden),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.parentLogin),
            ),
          ],
        ),
      );
      if (goToLogin == true && mounted) {
        // ignore: use_build_context_synchronously
        parentContext.go(Routes.parentLogin);
      }
      return;
    }
    final storedParentEmail =
        await ref.read(secureStorageProvider).getParentEmail();
    if (!mounted) return;
    final parentEmailController =
        TextEditingController(text: storedParentEmail ?? '');
    final childNameController = TextEditingController();
    final repo = ref.read(childRepositoryProvider);
    int? age;
    String selectedAvatar = defaultChildAvatarId;
    final selectedPassword = <String>[];
    bool nameTouched = false;
    bool emailTouched = false;
    bool passwordTouched = false;
    bool isSaving = false;

    bool isValidEmail(String value) {
      return isValidEmailFormat(value);
    }

    void togglePicture(
      String pictureId,
      void Function(void Function()) setDialogState,
    ) {
      if (isSaving) return;
      setDialogState(() {
        passwordTouched = true;
        if (selectedPassword.contains(pictureId)) {
          selectedPassword.remove(pictureId);
        } else if (selectedPassword.length < 3) {
          selectedPassword.add(pictureId);
        }
      });
    }

    // ignore: use_build_context_synchronously
    await showDialog<void>(
      // ignore: use_build_context_synchronously
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final childName = childNameController.text.trim();
            final parentEmail = parentEmailController.text.trim();
            final isValidName = childName.isNotEmpty &&
                childName.toLowerCase() != 'child' &&
                childName.length >= 2;
            final canSave = isValidName &&
                isValidEmail(parentEmail) &&
                selectedPassword.length == 3 &&
                !isSaving;
            final nameError = nameTouched
                ? (childName.isEmpty
                    ? l10n.fieldRequired
                    : (childName.toLowerCase() == 'child'
                        ? l10n.pleaseEnterRealName
                        : (childName.length < 2 ? l10n.nameTooShort : null)))
                : null;
            final emailError = emailTouched && !isValidEmail(parentEmail)
                ? (parentEmail.isEmpty ? l10n.fieldRequired : l10n.invalidEmail)
                : null;
            final showPasswordError =
                passwordTouched && selectedPassword.length != 3;

            return Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.createChildProfile,
                          style: TextStyle(
                            fontSize: AppConstants.fontSize,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: childNameController,
                          decoration: InputDecoration(
                            labelText: l10n.childName,
                            errorText: nameError,
                            prefixIcon: const Icon(Icons.person),
                          ),
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) => setDialogState(() {
                            nameTouched = true;
                          }),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: parentEmailController,
                          decoration: InputDecoration(
                            labelText: l10n.parentEmail,
                            errorText: emailError,
                            prefixIcon: const Icon(Icons.email),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          textCapitalization: TextCapitalization.none,
                          onChanged: (_) => setDialogState(() {
                            emailTouched = true;
                          }),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text('${l10n.childAge}:'),
                            const SizedBox(width: 12),
                            DropdownButton<int>(
                              value: age,
                              items: List.generate(8, (i) => i + 5)
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value,
                                      child: Text('$value'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) => setDialogState(() {
                                age = value;
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(l10n.avatar),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 320,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: childAvatarOptions.map((option) {
                              final isSelected = selectedAvatar == option.id;
                              // A newly created child starts at level 1, so
                              // higher-level avatars stay locked until the child
                              // levels up (mirrors the child management and
                              // profile customization screens).
                              final isUnlocked = option.isUnlockedForLevel(1);
                              final avatarImage = ClipOval(
                                child: option.assetPath.isNotEmpty
                                    ? Image.asset(
                                        option.assetPath,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          option.icon,
                                          color: option.iconColor,
                                          size: 26,
                                        ),
                                      )
                                    : Icon(
                                        option.icon,
                                        color: option.iconColor,
                                        size: 26,
                                      ),
                              );
                              return InkWell(
                                onTap: isUnlocked
                                    ? () {
                                        setDialogState(() {
                                          selectedAvatar = option.id;
                                        });
                                      }
                                    : null,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValuesCompat(alpha: 0.2)
                                        : Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                          : Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: isUnlocked
                                        ? avatarImage
                                        : Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Opacity(
                                                opacity: 0.35,
                                                child: avatarImage,
                                              ),
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.lock_rounded,
                                                    size: 18,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                  if (option.unlockLevel !=
                                                      null)
                                                    Text(
                                                      'LV${option.unlockLevel}',
                                                      style: TextStyle(
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(l10n.selectPicturePassword),
                        const SizedBox(height: 8),
                        PicturePasswordRow(
                          picturePassword: selectedPassword,
                          size: 22,
                          showPlaceholders: true,
                        ),
                        if (showPasswordError) ...[
                          const SizedBox(height: 6),
                          Text(
                            l10n.picturePasswordError,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 320,
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _pictureOptions.map((option) {
                              final isSelected =
                                  selectedPassword.contains(option.id);
                              final optionColor =
                                  resolvePicturePasswordColor(context, option);
                              return InkWell(
                                onTap: () =>
                                    togglePicture(option.id, setDialogState),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? optionColor.withValuesCompat(
                                            alpha: 0.2)
                                        : Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelected
                                          ? optionColor
                                          : Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    option.icon,
                                    size: 26,
                                    color: optionColor,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: isSaving
                                    ? null
                                    : () => Navigator.of(dialogContext).pop(),
                                child: Text(l10n.cancel),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: canSave
                                    ? () async {
                                        setDialogState(() {
                                          isSaving = true;
                                          nameTouched = true;
                                          emailTouched = true;
                                          passwordTouched = true;
                                        });

                                        final trimmedName =
                                            childNameController.text.trim();
                                        final trimmedEmail =
                                            parentEmailController.text.trim();

                                        if (trimmedName.isEmpty ||
                                            trimmedName.toLowerCase() ==
                                                'child' ||
                                            trimmedName.length < 2 ||
                                            !isValidEmail(trimmedEmail) ||
                                            age == null ||
                                            age! < 5 ||
                                            age! > 12 ||
                                            selectedPassword.length != 3) {
                                          setDialogState(() {
                                            isSaving = false;
                                          });
                                          _showTopMessage(
                                            l10n.childLoginMissingData,
                                          );
                                          return;
                                        }

                                        final authController = ref.read(
                                            authControllerProvider.notifier);
                                        var response =
                                            await authController.registerChild(
                                          name: trimmedName,
                                          picturePassword: List<String>.from(
                                              selectedPassword),
                                          parentEmail: trimmedEmail,
                                          age: age ?? 0,
                                          avatar: selectedAvatar,
                                        );

                                        if (response == null &&
                                            ref
                                                    .read(
                                                        authControllerProvider)
                                                    .error ==
                                                'child_register_limit') {
                                          setDialogState(() {
                                            isSaving = false;
                                          });
                                          _showTopMessage(
                                            l10n.childRegisterLimitReached,
                                          );
                                          final upgraded = await _openPaywall();
                                          if (!upgraded) {
                                            return;
                                          }
                                          if (!mounted) return;
                                          setDialogState(() {
                                            isSaving = true;
                                          });
                                          response = await authController
                                              .registerChild(
                                            name: trimmedName,
                                            picturePassword: List<String>.from(
                                              selectedPassword,
                                            ),
                                            parentEmail: trimmedEmail,
                                            age: age ?? 0,
                                            avatar: selectedAvatar,
                                          );
                                        }

                                        if (response == null) {
                                          setDialogState(() {
                                            isSaving = false;
                                          });
                                          final error = ref
                                              .read(authControllerProvider)
                                              .error;
                                          _showTopMessage(
                                            _mapChildRegisterError(l10n, error),
                                          );
                                          return;
                                        }

                                        await ref
                                            .read(secureStorageProvider)
                                            .saveUserEmail(trimmedEmail);

                                        final resolvedName =
                                            response.name?.trim().isNotEmpty ==
                                                    true
                                                ? response.name!.trim()
                                                : trimmedName;
                                        final now = DateTime.now();
                                        final existing =
                                            await repo.getChildProfile(
                                          response.childId,
                                        );
                                        final updatedProfile = (existing ??
                                                ChildProfile(
                                                  id: response.childId,
                                                  name: resolvedName,
                                                  age: age ?? 0,
                                                  avatar: selectedAvatar,
                                                  avatarPath: selectedAvatar,
                                                  interests: const [],
                                                  level: 1,
                                                  xp: 0,
                                                  streak: 0,
                                                  favorites: const [],
                                                  parentId: trimmedEmail,
                                                  parentEmail: trimmedEmail,
                                                  picturePassword:
                                                      List<String>.from(
                                                    selectedPassword,
                                                  ),
                                                  createdAt: now,
                                                  updatedAt: now,
                                                  lastSession: null,
                                                  totalTimeSpent: 0,
                                                  activitiesCompleted: 0,
                                                  currentMood: null,
                                                  learningStyle: null,
                                                  specialNeeds: null,
                                                  accessibilityNeeds: null,
                                                ))
                                            .copyWith(
                                          name: resolvedName,
                                          age: age ?? existing?.age ?? 0,
                                          avatar: selectedAvatar,
                                          avatarPath: selectedAvatar,
                                          parentId: trimmedEmail,
                                          parentEmail: trimmedEmail,
                                          picturePassword: List<String>.from(
                                            selectedPassword,
                                          ),
                                          updatedAt: now,
                                        );

                                        final saved = existing == null
                                            ? await repo.createChildProfile(
                                                updatedProfile,
                                              )
                                            : await repo.updateChildProfile(
                                                updatedProfile,
                                              );

                                        if (saved == null) {
                                          setDialogState(() {
                                            isSaving = false;
                                          });
                                          _showTopMessage(
                                              l10n.childProfileAddFailed);
                                          return;
                                        }

                                        if (mounted) {
                                          // Pop dialog first while dialogContext is valid
                                          // ignore: use_build_context_synchronously
                                          Navigator.of(dialogContext).pop();
                                        }
                                        if (mounted) {
                                          _refreshChildren();
                                          _selectChild(saved);
                                        }
                                      }
                                    : null,
                                child: isSaving
                                    ? const SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(
                                          color: Color(0xFFFFFFFF),
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(l10n.save),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted) return;

    childNameController.dispose();
    parentEmailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: ChildSkyBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            child: KwMaxWidth(
              maxWidth: AppBreakpoints.formMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Inside the width-capped column, so on wide screens the
                  // arrow sits with the form instead of the far corner.
                  SizedBox(
                    height: 56,
                    child: _isLoading
                        ? null
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: AppBackButton(
                              fallback: Routes.selectUserType,
                              icon: Icons.arrow_back,
                              iconSize: 24,
                              color: ChildPalette.text(brightness),
                            ),
                          ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.childLogin,
                              style: textTheme.headlineMedium?.copyWith(
                                color: ChildPalette.text(brightness),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.chooseProfileToContinue,
                              style: textTheme.bodyLarge?.copyWith(
                                color: ChildPalette.textSoft(brightness),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const KwMascot(
                        height: 130,
                        motion: KwMascotMotion.wave,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FutureBuilder<List<ChildProfile>>(
                    future: _childrenFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: CircularProgressIndicator(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildErrorState(l10n);
                      }

                      final children = ref
                          .read(childProfilesViewServiceProvider)
                          .dedupeChildren(
                              snapshot.data ?? const <ChildProfile>[]);
                      return _buildLoginFlow(l10n, children);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginFlow(AppLocalizations l10n, List<ChildProfile> children) {
    if (children.isEmpty) {
      return _buildManualLogin(context, l10n);
    }

    final selectedChild = _resolveSelectedChild(children);
    if (selectedChild == null) {
      if (_selectedChildId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _resetSelection();
        });
      }
      if (children.length == 1) {
        _queueSelectChild(children.first);
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        );
      }
      return _buildChildSelection(l10n, children);
    }

    return _buildSelectedChildLogin(
      l10n,
      selectedChild,
      canChangeChild: children.length > 1,
    );
  }

  Widget _buildErrorState(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(top: 32.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.child_care_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            _error ?? l10n.noChildProfilesFound,
            style: TextStyle(
              fontSize: AppConstants.fontSize,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 220,
            height: 48,
            child: ElevatedButton(
              onPressed:
                  _isLoading ? null : () => context.go('/select-user-type'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(l10n.goBack),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualLogin(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final canLogin = !_isLoading &&
        _childNameController.text.trim().isNotEmpty &&
        _childIdController.text.trim().isNotEmpty &&
        _selectedPictures.length == 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.childName,
          style: textTheme.titleMedium?.copyWith(
            fontSize: AppConstants.fontSize,
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _childNameController,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(color: colors.onSurface),
          decoration: _buildLoginDecoration(
            context,
            label: l10n.childName,
            icon: Icons.person,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.childId,
          style: textTheme.titleMedium?.copyWith(
            fontSize: AppConstants.fontSize,
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _childIdController,
          keyboardType: TextInputType.text,
          textCapitalization: TextCapitalization.none,
          style: TextStyle(color: colors.onSurface),
          decoration: _buildLoginDecoration(
            context,
            label: l10n.childId,
            icon: Icons.badge,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_-]')),
          ],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        ChildLoginPicturePasswordPicker(
          l10n: l10n,
          selectedPictures: _selectedPictures,
          pictureOptions: _pictureOptions,
          onTogglePicture: _togglePicture,
        ),
        const SizedBox(height: 24),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 14,
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: canLogin
                ? () => _loginWithChildId(
                      childId: _childIdController.text,
                      childName: _childNameController.text,
                    )
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _isLoading
                ? CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.surface)
                : Text(
                    l10n.login,
                    style: TextStyle(
                      fontSize: AppConstants.fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed:
                _isLoading ? null : () => context.go('/child/forgot-password'),
            child: Text(l10n.forgotPassword),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : () => _showCreateProfileDialog(l10n),
            icon: const Icon(Icons.add),
            label: Text(l10n.createChildProfile),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              side: BorderSide(color: Theme.of(context).colorScheme.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChildSelection(
      AppLocalizations l10n, List<ChildProfile> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.chooseYourProfile,
          style: TextStyle(
            fontSize: AppConstants.fontSize,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: [
            ...children.map((child) => _buildChildCard(child, l10n)),
            _buildCreateProfileCard(l10n),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectedChildLogin(
    AppLocalizations l10n,
    ChildProfile child, {
    required bool canChangeChild,
  }) {
    final canLogin = !_isLoading && _selectedPictures.length == 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .primary
                .withValuesCompat(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValuesCompat(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              _buildAvatarCircle(
                avatarId: child.avatar,
                avatarPath: child.avatarPath,
                size: 50,
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name.isNotEmpty ? child.name : child.id,
                      style: TextStyle(
                        fontSize: AppConstants.fontSize,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    if (child.age > 0)
                      Text(
                        l10n.yearsOld(child.age),
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (canChangeChild)
                IconButton(
                  icon: Icon(Icons.close,
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                  onPressed: _isLoading ? null : _resetSelection,
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ChildLoginPicturePasswordPicker(
          l10n: l10n,
          selectedPictures: _selectedPictures,
          pictureOptions: _pictureOptions,
          onTogglePicture: _togglePicture,
        ),
        const SizedBox(height: 24),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 14,
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: canLogin
                ? () => _loginWithChildId(
                      childId: child.id,
                      childName: child.name,
                      childProfile: child,
                    )
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: context.childTheme.kindness,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _isLoading
                ? CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.surface)
                : Text(
                    l10n.login,
                    style: TextStyle(
                      fontSize: AppConstants.fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed:
                _isLoading ? null : () => context.go('/child/forgot-password'),
            child: Text(l10n.forgotPassword),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarCircle({
    required String? avatarId,
    required String? avatarPath,
    required double size,
    required Color backgroundColor,
  }) {
    final option = childAvatarOptionForValue(avatarId ?? avatarPath);
    final resolvedBackground = option?.backgroundColor ?? backgroundColor;
    final resolvedPath =
        option?.assetPath.isNotEmpty == true ? option!.assetPath : avatarPath;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: resolvedBackground,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: ClipOval(
        child: AvatarView(
          avatarId: avatarId,
          avatarPath: resolvedPath,
          radius: size / 2,
          backgroundColor: Colors.transparent,
        ),
      ),
    );
  }

  Widget _buildChildCard(ChildProfile child, AppLocalizations l10n) {
    final isSelected = _selectedChildId == child.id;

    return InkWell(
      onTap: _isLoading ? null : () => _selectChild(child),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context)
                  .colorScheme
                  .primary
                  .withValuesCompat(alpha: 0.1)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            _buildAvatarCircle(
              avatarId: child.avatar,
              avatarPath: child.avatarPath,
              size: 64,
              backgroundColor:
                  context.childTheme.kindness.withValuesCompat(alpha: 0.2),
            ),
            const SizedBox(height: 12),
            Text(
              child.name.isNotEmpty ? child.name : child.id,
              style: TextStyle(
                fontSize: AppConstants.fontSize,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (child.age > 0) ...[
              const SizedBox(height: 4),
              Text(
                l10n.yearsOld(child.age),
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ] else ...[
              const SizedBox(height: 4),
              Text(
                '-',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: context.childTheme.xp.withValuesCompat(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${l10n.level} ${child.level}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.childTheme.xp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateProfileCard(AppLocalizations l10n) {
    return InkWell(
      onTap: _isLoading ? null : () => _showCreateProfileDialog(l10n),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: Theme.of(context).colorScheme.surfaceContainerHighest),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValuesCompat(alpha: 0.12),
                borderRadius: BorderRadius.circular(32),
                border:
                    Border.all(color: Theme.of(context).colorScheme.primary),
              ),
              child: Icon(
                Icons.add,
                color: Theme.of(context).colorScheme.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.createChildProfile,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
