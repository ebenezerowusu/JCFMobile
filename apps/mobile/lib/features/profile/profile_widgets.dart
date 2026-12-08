import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import 'profile_models.dart';

/// The profile's light page: a back (or close) button, a title, a body and
/// an optional pinned bottom.
class ProfileScaffold extends StatelessWidget {
  const ProfileScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
    this.close = false,
    this.background = JcfColors.sky25,
    this.fallback = '/profile',
  });

  final String title;
  final Widget body;
  final Widget? bottom;
  final bool close;
  final Color background;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: background,
      bottomNavigationBar: bottom,
      body: SafeArea(
        bottom: bottom == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 6),
              child: Row(
                children: [
                  JcfIconButton(
                    key: const ValueKey('pf-back'),
                    icon: close
                        ? Icons.close_rounded
                        : Icons.arrow_back_rounded,
                    tooltip: close ? t.pfClose : t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go(fallback),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.appBar,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// A white bottom bar holding one or two buttons.
class ProfileBottom extends StatelessWidget {
  const ProfileBottom({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gutter = homeGutter(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 12),
        decoration: const BoxDecoration(
          color: JcfColors.white,
          border: Border(top: BorderSide(color: JcfColors.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

EdgeInsets profilePadding(
  BuildContext context, {
  double top = 4,
  double bottom = 24,
}) {
  final gutter = homeGutter(context);
  return EdgeInsets.fromLTRB(gutter, top, gutter, bottom);
}

/// A round (or rounded-square) avatar: the photo when there is one, else
/// initials on the brand gradient (D-81).
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.photo,
    this.size = 84,
    this.square = false,
    this.border = true,
  });

  final String name;
  final String? photoUrl;
  final Uint8List? photo;
  final double size;
  final bool square;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final initials = profileInitials(name);
    final fallback = Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [JcfColors.blue600, JcfColors.purple],
        ),
      ),
      child: initials.isEmpty
          ? Icon(Icons.person_rounded, color: JcfColors.white, size: size / 2)
          : Text(
              initials,
              textScaler: TextScaler.noScaling,
              style: JcfText.h2.copyWith(
                fontSize: size / 3,
                fontWeight: FontWeight.w800,
                color: JcfColors.white,
              ),
            ),
    );
    Widget child = fallback;
    if (photo != null) {
      child = Image.memory(
        photo!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (photoUrl != null && photoUrl!.isNotEmpty) {
      child = Image.network(
        photoUrl!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    final radius = square ? BorderRadius.circular(size * 0.27) : null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: radius,
        border: border
            ? Border.all(color: Colors.white.withValues(alpha: 0.7), width: 3)
            : null,
      ),
      child: square
          ? ClipRRect(borderRadius: radius!, child: child)
          : ClipOval(child: child),
    );
  }
}

/// Loading, an error with Try again, or the data.
class ProfileAsync<T> extends StatelessWidget {
  const ProfileAsync({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => ProfileMessage(
        icon: Icons.wifi_off_rounded,
        title: t.pfLoadError,
        body: t.pfLoadErrorBody,
        actionLabel: t.pfTryAgain,
        onAction: onRetry,
      ),
      data: builder,
    );
  }
}

/// An icon, a title, words and an optional button.
class ProfileMessage extends StatelessWidget {
  const ProfileMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.tone = JcfTone.blue,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final JcfTone tone;

  @override
  Widget build(BuildContext context) {
    // The shared empty / error layout (design 22.1, 22.3).
    return ListView(
      shrinkWrap: true,
      padding: profilePadding(context, top: 24),
      children: [
        JcfStateMessage(
          icon: icon,
          tone: tone,
          title: title,
          body: body,
          actionLabel: actionLabel,
          onAction: onAction,
          actionKey: actionKey,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

/// The signed-out state for every profile screen.
class ProfileSignIn extends StatelessWidget {
  const ProfileSignIn({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ProfileMessage(
      icon: Icons.person_outline_rounded,
      title: t.pfSignInTitle,
      body: t.pfSignInBody,
      actionLabel: t.signIn,
      actionKey: const ValueKey('pf-sign-in'),
      onAction: () => context.push('/login'),
    );
  }
}

void profileSnack(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), action: action, persist: false),
    );
}

/// A section heading in small capitals.
class ProfileEyebrow extends StatelessWidget {
  const ProfileEyebrow(this.text, {super.key, this.color = JcfColors.ink500});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: JcfText.eyebrow.copyWith(color: color),
    ),
  );
}

/// "Status ……… Active" rows on a flat card.
class ProfileInfoRow extends StatelessWidget {
  const ProfileInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = JcfColors.ink900,
    this.last = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool last;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: last
          ? null
          : const Border(bottom: BorderSide(color: Color(0xFFEEF3FB))),
    ),
    child: MergeSemantics(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 2,
        children: [
          Text(label, style: JcfText.meta),
          Text(
            value,
            textAlign: TextAlign.end,
            style: JcfText.small.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Words
// ---------------------------------------------------------------------------

/// A field's name, as the edit and review screens say it.
String fieldLabel(AppLocalizations t, String field) => switch (field) {
  'full_name' => t.pfFullName,
  'gender' => t.pfGender,
  'date_of_birth' => t.pfDateOfBirth,
  'profession' => t.pfProfession,
  'residence' => t.pfResidence,
  'hometown' => t.pfHometown,
  'country' => t.pfCountry,
  'phone' => t.pfPhone,
  'telephone' => t.pfOtherPhone,
  'email' => t.pfEmail,
  'centre' => t.pfPreferredCentre,
  'photo' => t.pfPhoto,
  _ => field,
};

/// A value as a person reads it: dates in the reader's language, gender
/// translated, a centre by name, empty as "Not given".
String displayValue(
  AppLocalizations t,
  String field,
  String value, {
  String? label,
}) {
  if (field == photoField) {
    return value.isEmpty ? t.pfInitialsOnly : t.pfNewPhoto;
  }
  if (field == centreField) {
    if (value.isEmpty) return t.pfNoCentre;
    return (label != null && label.isNotEmpty) ? label : value;
  }
  if (value.isEmpty) return t.pfNotGiven;
  if (field == 'gender') {
    return switch (value) {
      'Female' => t.pfFemale,
      'Male' => t.pfMale,
      _ => value,
    };
  }
  if (field == 'date_of_birth') {
    final date = DateTime.tryParse(value);
    return date == null ? value : DateFormat.yMMMMd(t.localeName).format(date);
  }
  return value;
}

/// A refusal from the server, in the reader's words.
String profileError(AppLocalizations t, Object error) {
  if (error is ProfileRejected) {
    return switch (error.code) {
      'field_pending' => t.pfErrFieldPending,
      'email_in_use' => t.pfErrEmailInUse,
      'email_not_verified' => t.pfErrEmailNotVerified,
      'invalid_code' => t.pfErrInvalidCode,
      'too_many_attempts' => t.pfErrTooManyAttempts,
      'invalid_value' => t.pfErrInvalidValue(fieldLabel(t, error.field)),
      'nothing_changed' => t.pfErrNothingChanged,
      'photos_unavailable' => t.pfPhotosUnavailable,
      'invalid_photo' || 'photo_too_large' => t.pfErrPhoto,
      'not_pending' => t.pfErrNotPending,
      _ => t.pfErrGeneric,
    };
  }
  return t.pfErrGeneric;
}
