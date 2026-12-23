import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'clients_tab.dart';

/// A new invite. The API returns the code and the link only once.
class NewInvite {
  const NewInvite({
    required this.clientName,
    required this.token,
    this.link = '',
  });

  final String clientName;
  final String token;

  /// Empty until the API has an address for invite links.
  final String link;

  factory NewInvite.fromJson(Map<String, dynamic> json) => NewInvite(
    clientName: json['client_name'] as String? ?? '',
    token: json['token'] as String? ?? '',
    link: json['link'] as String? ?? '',
  );

  /// What the trainer sends. The client can paste the whole message.
  String message(AppLocalizations l10n) =>
      link.isEmpty ? l10n.inviteMessageCode(token) : l10n.inviteMessage(link);
}

/// Opens the phone's share sheet.
Future<void> shareText(String text) =>
    SharePlus.instance.share(ShareParams(text: text));

/// The trainer names a client and gets one invite to send.
class AddClientPage extends StatefulWidget {
  const AddClientPage({required this.desk, this.share = shareText, super.key});

  final Desk desk;
  final Future<void> Function(String text) share;

  @override
  State<AddClientPage> createState() => _AddClientPageState();
}

class _AddClientPageState extends State<AddClientPage> with Acting {
  final _name = TextEditingController();
  NewInvite? _invite;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) return refuse(context.l10n.enterClientName);
    NewInvite? invite;
    final done = await act(() async {
      invite = NewInvite.fromJson(
        await widget.desk.api.post('/v1/client-invites', {'client_name': name}),
      );
    });
    widget.desk.changes.ring();
    if (done && mounted) setState(() => _invite = invite);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invite = _invite;
    if (invite == null) {
      return PageFrame(
        eyebrow: l10n.clients,
        title: l10n.addClient,
        lead: l10n.addClientLead,
        error: error,
        actions: [
          PrimaryButton(
            label: l10n.createInvite,
            onPressed: busy ? null : _create,
          ),
        ],
        children: [
          AppTextField(
            label: l10n.clientName,
            hint: 'Nina Hart',
            controller: _name,
            maxLength: 80,
          ),
        ],
      );
    }
    final message = invite.message(l10n);
    return PageFrame(
      eyebrow: l10n.clients,
      title: l10n.inviteReady,
      lead: l10n.inviteReadyLead(invite.clientName),
      error: error,
      actions: [
        PrimaryButton(
          label: invite.link.isEmpty ? l10n.shareInvite : l10n.shareLink,
          onPressed: () => act(() => widget.share(message)),
        ),
        if (invite.link.isNotEmpty)
          CardButton(
            label: l10n.showQr,
            onPressed: () => open<void>(
              context,
              InviteQrPage(invite: invite, share: widget.share),
            ),
          ),
        TextLink(
          label: l10n.copyMessage,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: message));
            if (context.mounted) say(context, l10n.copied);
          },
        ),
      ],
      children: [
        CardSurface(child: SelectableText(message, style: rowTitle)),
        Text(l10n.worksOnce, style: rowQuiet),
        const SizedBox(height: 8),
        Text(l10n.addBalanceLater, style: rowQuiet),
      ],
    );
  }
}

/// The client points a phone camera at it.
class InviteQrPage extends StatelessWidget {
  const InviteQrPage({required this.invite, this.share = shareText, super.key});

  final NewInvite invite;
  final Future<void> Function(String text) share;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.clients,
      title: l10n.scanToJoin,
      lead: l10n.scanLead(firstName(invite.clientName)),
      actions: [
        PrimaryButton(
          label: l10n.shareLink,
          onPressed: () => share(invite.message(l10n)),
        ),
        TextLink(label: l10n.done, onPressed: () => Navigator.pop(context)),
      ],
      children: [
        Center(
          child: Container(
            // A camera needs a light code with a quiet edge.
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(12),
            ),
            child: QrImageView(
              data: invite.link,
              size: 240,
              padding: EdgeInsets.zero,
              semanticsLabel: l10n.scanToJoin,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.charcoal,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.charcoal,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Invites that nobody used yet.
class InvitesPage extends StatefulWidget {
  const InvitesPage({required this.desk, super.key});

  final Desk desk;

  @override
  State<InvitesPage> createState() => _InvitesPageState();
}

class _InvitesPageState extends State<InvitesPage> with Acting {
  String? _picked;

  Future<void> _cancel() async {
    final id = _picked;
    if (id == null) return;
    final done = await act(
      () => widget.desk.api.delete('/v1/client-invites/$id'),
    );
    if (done && mounted) setState(() => _picked = null);
    widget.desk.changes.ring();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Loader(
      listen: widget.desk.changes,
      load: () async =>
          await loadInvites(widget.desk.api) ?? const <OpenInvite>[],
      builder: (context, invites, reload) => PageFrame(
        eyebrow: l10n.clients,
        title: invites.isEmpty ? l10n.nobodyWaits : l10n.waitingToJoin,
        lead: invites.isEmpty ? '' : l10n.waitingLead2,
        error: error,
        actions: [
          PrimaryButton(
            label: l10n.addClient,
            onPressed: () =>
                open<void>(context, AddClientPage(desk: widget.desk)),
          ),
          if (_picked != null)
            TextLink(
              label: l10n.cancelInvite,
              ends: true,
              onPressed: busy ? null : _cancel,
            ),
        ],
        children: [
          for (final invite in invites)
            LinkRow(
              title: invite.clientName,
              sub: _expires(l10n, invite.expiresAt),
              selected: invite.id == _picked,
              onTap: () => setState(
                () => _picked = _picked == invite.id ? null : invite.id,
              ),
            ),
          if (invites.isNotEmpty && _picked == null)
            Text(l10n.tapInvite, style: rowQuiet),
        ],
      ),
    );
  }

  String _expires(AppLocalizations l10n, DateTime at) {
    final now = widget.desk.now();
    final days = DateTime(
      at.year,
      at.month,
      at.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    return days <= 0
        ? l10n.expiresToday
        : days == 1
        ? l10n.expiresTomorrow
        : l10n.expiresIn(days);
  }
}
