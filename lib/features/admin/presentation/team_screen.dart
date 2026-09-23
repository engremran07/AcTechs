import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/secure_screen.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/core/utils/whatsapp_launcher.dart';
import 'package:ac_techs/features/admin/providers/admin_providers.dart';
import 'package:ac_techs/features/admin/providers/company_providers.dart';
import 'package:ac_techs/features/admin/data/user_repository.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/presentation/monthly_statement_screen.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  String _search = '';
  final Set<String> _selectedIds = {};
  bool _selectMode = false;

  @override
  void initState() {
    super.initState();
    SecureScreen.enable();
  }

  @override
  void dispose() {
    SecureScreen.disable();
    super.dispose();
  }

  Future<void> _bulkToggleActive(bool activate) async {
    if (_selectedIds.isEmpty) return;
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    try {
      await ref
          .read(userRepositoryProvider)
          .bulkToggleActive(_selectedIds.toList(), activate);
      if (!mounted) return;
      // Invalidate provider to refresh the list after bulk action
      ref.invalidate(allUsersProvider);
      _clearSelection();
      AppFeedback.success(
        context,
        message: activate ? l.usersActivated : l.usersDeactivated,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  Future<void> _showAddTechnicianDialog() async {
    final l = AppLocalizations.of(context)!;
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String selectedRole = AppConstants.roleTechnician;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocalState) => AlertDialog(
          title: Text(l.addTechnician),
          scrollable: true,
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    textInputAction: TextInputAction.next,
                    enableInteractiveSelection: true,
                    decoration: InputDecoration(
                      hintText: l.name,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l.required : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enableInteractiveSelection: true,
                    decoration: InputDecoration(
                      hintText: l.email,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return l.required;
                      if (!v.contains('@')) return l.invalidEmail;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passCtrl,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    enableInteractiveSelection: true,
                    decoration: InputDecoration(
                      hintText: l.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    validator: (v) {
                      if (v == null || v.length < 6) return l.minChars(6);
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  PhoneInputField(
                    initialValue: phoneCtrl.text,
                    onChanged: (e164) => phoneCtrl.text = e164,
                    optional: true,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    decoration: InputDecoration(
                      hintText: l.role,
                      prefixIcon: const Icon(Icons.security_rounded),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: AppConstants.roleTechnician,
                        child: Text(l.technician),
                      ),
                      DropdownMenuItem(
                        value: AppConstants.roleAdmin,
                        child: Text(l.admin),
                      ),
                      DropdownMenuItem(
                        value: AppConstants.roleSupervisor,
                        child: Text(l.supervisor),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setLocalState(() => selectedRole = value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );

    if (result != true) return;
    if (!mounted) return;

    final locale = Localizations.localeOf(context).languageCode;
    try {
      await ref
          .read(userRepositoryProvider)
          .createUser(
            name: nameCtrl.text.trim(),
            email: emailCtrl.text.trim(),
            password: passCtrl.text,
            role: selectedRole,
            phone: phoneCtrl.text.trim(),
          );
      if (!mounted) return;
      // Invalidate provider to show new user in team list
      ref.invalidate(allUsersProvider);
      AppFeedback.success(
        context,
        message: AppLocalizations.of(context)?.userCreated ?? 'User created!',
      );
    } on AppException catch (e) {
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  Future<void> _showEditDialog(UserModel user) async {
    final l = AppLocalizations.of(context)!;
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    final phoneCtrl = TextEditingController(text: user.phone);
    final formKey = GlobalKey<FormState>();
    final selectedCompanyIds = <String>{...user.supervisorCompanyIds};
    final companies =
        ref.read(activeCompaniesProvider).value ?? const <CompanyModel>[];
    String selectedRole = user.isAdmin
        ? AppConstants.roleAdmin
        : user.isSupervisor
        ? AppConstants.roleSupervisor
        : AppConstants.roleTechnician;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l.editTechnician),
          scrollable: true,
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    textInputAction: TextInputAction.next,
                    enableInteractiveSelection: true,
                    decoration: InputDecoration(
                      hintText: l.name,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l.required : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    enabled: false,
                    decoration: InputDecoration(
                      hintText: l.email,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  PhoneInputField(
                    initialValue: phoneCtrl.text,
                    onChanged: (e164) => phoneCtrl.text = e164,
                    optional: true,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    decoration: InputDecoration(
                      hintText: l.role,
                      prefixIcon: const Icon(Icons.security_rounded),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: AppConstants.roleTechnician,
                        child: Text(l.technician),
                      ),
                      DropdownMenuItem(
                        value: AppConstants.roleAdmin,
                        child: Text(l.admin),
                      ),
                      DropdownMenuItem(
                        value: AppConstants.roleSupervisor,
                        child: Text(l.supervisor),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      selectedRole = value;
                      setDialogState(() {});
                    },
                  ),
                  if (selectedRole == AppConstants.roleSupervisor) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l.companies,
                        style: Theme.of(dialogContext).textTheme.titleSmall,
                      ),
                    ),
                    ...companies.map(
                      (company) => StatefulBuilder(
                        builder: (context, setState) => CheckboxListTile(
                          value: selectedCompanyIds.contains(company.id),
                          title: Text(company.name),
                          contentPadding: EdgeInsets.zero,
                          onChanged: (selected) {
                            setState(() {
                              if (selected == true) {
                                selectedCompanyIds.add(company.id);
                              } else {
                                selectedCompanyIds.remove(company.id);
                              }
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );

    if (result != true) return;
    if (!mounted) return;

    final locale = Localizations.localeOf(context).languageCode;
    try {
      await ref
          .read(userRepositoryProvider)
          .updateUser(
            uid: user.uid,
            name: nameCtrl.text.trim(),
            role: selectedRole,
            phone: phoneCtrl.text.trim(),
            supervisorCompanyIds: selectedRole == AppConstants.roleSupervisor
                ? selectedCompanyIds.toList(growable: false)
                : const <String>[],
            changedBy: ref.read(currentUserProvider).value?.uid,
            changedByName: ref.read(currentUserProvider).value?.name,
            reason: 'Team role and scope update',
          );
      if (!mounted) return;
      // Invalidate provider to refresh the list if needed
      ref.invalidate(allUsersProvider);
      AppFeedback.success(
        context,
        message: AppLocalizations.of(context)?.userUpdated ?? 'User updated!',
      );
    } on AppException catch (e) {
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  Future<void> _handlePasswordReset(UserModel user) async {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    // Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.passwordResetConfirmTitle),
        content: Text(l.passwordResetConfirmBody(user.email)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.send),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(userRepositoryProvider).sendPasswordReset(user.email);
      if (!mounted) return;
      // Rich success dialog with spam-folder guidance
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.mark_email_read_outlined, size: 48),
          title: Text(l.passwordResetEmailSentTitle),
          content: Text(l.passwordResetEmailSentBody(user.email)),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.confirm),
            ),
          ],
        ),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  Future<void> _handleDeleteUser(UserModel user) async {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteTechnician),
        content: Text(l.confirmDeleteUser(user.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ArcticTheme.arcticError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    try {
      await ref.read(userRepositoryProvider).deleteUser(user.uid);
      if (!mounted) return;
      // Invalidate the provider to force a fresh fetch from Firestore
      ref.invalidate(allUsersProvider);
      AppFeedback.success(context, message: l.userDeleted);
    } on AppException catch (e) {
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  Future<void> _handlePurgeEmailDuplicate(UserModel user) async {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.duplicateEmailWarningTitle),
        content: Text(l.confirmDeleteUser(user.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ArcticTheme.arcticError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(userRepositoryProvider).hardDeleteUser(user.uid);
      if (!mounted) return;
      ref.invalidate(allUsersProvider);
      AppFeedback.success(context, message: l.userPermanentlyDeleted);
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  Future<void> _toggleUserStatus(UserModel user) async {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    try {
      await ref
          .read(userRepositoryProvider)
          .toggleUserActive(user.uid, !user.isActive);
      if (!mounted) return;

      ref.invalidate(allUsersProvider);
      AppFeedback.success(
        context,
        message: user.isActive ? l.usersDeactivated : l.usersActivated,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _selectMode = false;
    });
  }

  void _toggleSelect(String uid) {
    setState(() {
      if (_selectedIds.contains(uid)) {
        _selectedIds.remove(uid);
      } else {
        _selectedIds.add(uid);
      }
      _selectMode = _selectedIds.isNotEmpty;
    });
  }

  void _bulkActivate(bool activate) {
    _bulkToggleActive(activate);
  }

  List<UserModel> _filter(List<UserModel> users) {
    if (_search.isEmpty) return users;
    final query = _search.toLowerCase();
    return users
        .where(
          (u) =>
              u.name.toLowerCase().contains(query) ||
              u.email.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final technicians = ref.watch(allUsersProvider);
    final l = AppLocalizations.of(context)!;

    return AppShortcuts(
      onRefresh: () => ref.invalidate(allUsersProvider),
      child: Scaffold(
        appBar: AppBar(
          title: _selectMode
              ? Text(l.selectedCount(_selectedIds.length))
              : Text(l.team),
          leading: _selectMode
              ? IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: _clearSelection,
                )
              : null,
          actions: [
            if (_selectMode) ...[
              IconButton(
                icon: const Icon(Icons.check_circle_outline),
                tooltip: l.bulkActivate,
                onPressed: () => _bulkActivate(true),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: l.delete,
                onPressed: () => _bulkActivate(false),
              ),
            ],
          ],
        ),
        floatingActionButton: _selectMode
            ? null
            : FloatingActionButton.extended(
                    onPressed: _showAddTechnicianDialog,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    icon: const Icon(Icons.person_add_rounded),
                    label: Text(l.addTechnician),
                  )
                  .animate()
                  .fadeIn(delay: 300.ms)
                  .scale(begin: const Offset(0.8, 0.8)),
        body: SafeArea(
          child: technicians.when(
            data: (techs) {
              final filtered = _filter(techs);
              final active = filtered.where((t) => t.isActive).toList();
              final inactive = filtered.where((t) => !t.isActive).toList();

              return Column(
                children: [
                  _DuplicateEmailBanner(onRemove: _handlePurgeEmailDuplicate),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      16,
                      8,
                    ),
                    child: ArcticSearchBar(
                      hint: l.searchByNameOrEmail,
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  // Summary
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ArcticCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _CountBadge(
                            count: techs.length,
                            label: l.total,
                            color: ArcticTheme.arcticBlue,
                          ),
                          _CountBadge(
                            count: techs.where((t) => t.isActive).length,
                            label: l.active,
                            color: ArcticTheme.arcticSuccess,
                          ),
                          _CountBadge(
                            count: techs.where((t) => !t.isActive).length,
                            label: l.inactive,
                            color: ArcticTheme.arcticTextSecondary,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              _search.isNotEmpty
                                  ? l.noMatchingMembers
                                  : l.noTeamMembers,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          )
                        : ArcticRefreshIndicator(
                            onRefresh: () async =>
                                ref.invalidate(allUsersProvider),
                            child: ListView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              children: [
                                if (active.isNotEmpty) ...[
                                  Text(
                                    l.active,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ).animate().fadeIn(delay: 100.ms),
                                  const SizedBox(height: 12),
                                  ...active
                                      .map((tech) => _buildTechItem(tech))
                                      .toList()
                                      .animate(interval: 80.ms)
                                      .fadeIn()
                                      .slideX(begin: 0.03),
                                ],
                                if (inactive.isNotEmpty) ...[
                                  const SizedBox(height: 24),
                                  Text(
                                    l.inactive,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ).animate().fadeIn(delay: 200.ms),
                                  const SizedBox(height: 12),
                                  ...inactive
                                      .map((tech) => _buildTechItem(tech))
                                      .toList()
                                      .animate(interval: 80.ms)
                                      .fadeIn()
                                      .slideX(begin: 0.03),
                                ],
                                // Space for FAB
                                const SizedBox(height: 80),
                              ],
                            ),
                          ),
                  ),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: ArcticShimmer(count: 5),
            ),
            error: (error, _) => error is AppException
                ? Center(child: ErrorCard(exception: error))
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Future<void> _openStatement(UserModel tech) async {
    final now = DateTime.now();
    await context.push(
      '/admin/statement',
      extra: MonthlyStatementArgs(
        techId: tech.uid,
        techName: tech.name,
        month: DateTime(now.year, now.month),
        isAdminView: true,
      ),
    );
  }

  Widget _buildTechItem(UserModel tech) {
    final isSelected = _selectedIds.contains(tech.uid);
    final l = AppLocalizations.of(context)!;
    return ContextMenuRegion(
      menuItems: [
        ContextMenuItem(
          id: 'statement',
          label: l.viewMonthlyStatement,
          icon: Icons.receipt_long_rounded,
          color: ArcticTheme.arcticBlue,
        ),
        ContextMenuItem(
          id: 'edit',
          label: l.editTechnician,
          icon: Icons.edit_rounded,
          color: ArcticTheme.arcticBlue,
        ),
        ContextMenuItem(
          id: 'resetPassword',
          label: l.resetPassword,
          icon: Icons.lock_reset_rounded,
          color: ArcticTheme.arcticWarning,
        ),
        ContextMenuItem(
          id: 'toggleActive',
          label: tech.isActive ? l.inactive : l.active,
          icon: tech.isActive
              ? Icons.person_off_rounded
              : Icons.person_add_alt_1_rounded,
          color: tech.isActive
              ? ArcticTheme.arcticTextSecondary
              : ArcticTheme.arcticSuccess,
        ),
        ContextMenuItem(
          id: 'delete',
          label: l.deleteTechnician,
          icon: Icons.delete_outline_rounded,
          color: ArcticTheme.arcticError,
        ),
      ],
      onSelected: (action) {
        if (action == 'statement') {
          _openStatement(tech);
        } else if (action == 'edit') {
          _showEditDialog(tech);
        } else if (action == 'resetPassword') {
          _handlePasswordReset(tech);
        } else if (action == 'toggleActive') {
          _toggleUserStatus(tech);
        } else if (action == 'delete') {
          _handleDeleteUser(tech);
        }
      },
      child: GestureDetector(
        onLongPress: () => _toggleSelect(tech.uid),
        onTap: _selectMode
            ? () => _toggleSelect(tech.uid)
            : () => _showEditDialog(tech),
        child: _TechCard(
          user: tech,
          selected: isSelected,
          onEdit: () => _showEditDialog(tech),
          onResetPassword: () => _handlePasswordReset(tech),
          onToggleActive: () => _toggleUserStatus(tech),
          onDelete: () => _handleDeleteUser(tech),
          onWhatsApp: tech.phone.isNotEmpty
              ? () => WhatsAppLauncher.showChooser(context, tech.phone)
              : null,
        ),
      ),
    );
  }
}

class _TechCard extends ConsumerWidget {
  const _TechCard({
    required this.user,
    this.selected = false,
    this.onEdit,
    this.onResetPassword,
    this.onToggleActive,
    this.onDelete,
    this.onWhatsApp,
  });

  final UserModel user;
  final bool selected;
  final VoidCallback? onEdit;
  final VoidCallback? onResetPassword;
  final VoidCallback? onToggleActive;
  final VoidCallback? onDelete;
  final VoidCallback? onWhatsApp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return ArcticCard(
      child: DecoratedBox(
        decoration: selected
            ? BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              )
            : const BoxDecoration(),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: user.isActive
                    ? Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.15)
                    : ArcticTheme.arcticTextSecondary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'T',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: user.isActive
                        ? Theme.of(context).colorScheme.primary
                        : ArcticTheme.arcticTextSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (user.isAdmin
                                  ? ArcticTheme.arcticWarning
                                  : Theme.of(context).colorScheme.primary)
                              .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      user.isAdmin ? l.admin : l.technician,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: user.isAdmin
                            ? ArcticTheme.arcticWarning
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (user.phone.isNotEmpty)
              IconButton(
                icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 20),
                color: ArcticTheme.arcticSuccess,
                tooltip: l.whatsApp,
                onPressed: onWhatsApp,
              ),
            PopupMenuButton<String>(
              tooltip: l.editTechnician,
              onSelected: (action) {
                if (action == 'edit') {
                  onEdit?.call();
                } else if (action == 'reset') {
                  onResetPassword?.call();
                } else if (action == 'toggle') {
                  onToggleActive?.call();
                } else if (action == 'delete') {
                  onDelete?.call();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text(l.editTechnician)),
                PopupMenuItem(value: 'reset', child: Text(l.resetPassword)),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(user.isActive ? l.inactive : l.active),
                ),
                PopupMenuItem(value: 'delete', child: Text(l.deleteTechnician)),
              ],
              icon: const Icon(Icons.more_vert_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({
    required this.count,
    required this.label,
    required this.color,
  });

  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(color: color),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Shows a warning banner when inactive users share an email with an active
/// user. Derived from [duplicateEmailUsersProvider] — zero extra Firestore
/// listeners.
class _DuplicateEmailBanner extends ConsumerWidget {
  const _DuplicateEmailBanner({required this.onRemove});

  final void Function(UserModel user) onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duplicates = ref.watch(duplicateEmailUsersProvider);
    return duplicates.when(
      data: (users) {
        if (users.isEmpty) return const SizedBox.shrink();
        final l = AppLocalizations.of(context)!;
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ArcticTheme.arcticWarning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ArcticTheme.arcticWarning.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: ArcticTheme.arcticWarning,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.duplicateEmailWarningTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: ArcticTheme.arcticWarning,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l.duplicateEmailWarningBody(users.length),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              ...users.map(
                (u) => Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${u.name} (${u.email})',
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () => onRemove(u),
                      style: TextButton.styleFrom(
                        foregroundColor: ArcticTheme.arcticError,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Text(l.removeDuplicateUser),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 280.ms);
      },
      loading: () => const SizedBox.shrink(),
      error: (e, _) => ErrorCard(
        exception: e is AppException ? e : NetworkException.syncFailed(),
      ),
    );
  }
}
