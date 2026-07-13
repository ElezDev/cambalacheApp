import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../models/proposal.dart';
import '../../providers/auth_provider.dart';
import '../../services/proposal_service.dart';
import '../../widgets/cards/proposal_card.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/navigation/app_bottom_nav.dart';

class ProposalsScreen extends StatefulWidget {
  const ProposalsScreen({super.key});

  @override
  State<ProposalsScreen> createState() => _ProposalsScreenState();
}

class _ProposalsScreenState extends State<ProposalsScreen> {
  final _service = ProposalService();
  int _tab = 0;
  List<Proposal> _sent = [];
  List<Proposal> _received = [];
  bool _loading = true;
  int? _actingOnId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final sent = await _service.fetchSent();
      final received = await _service.fetchReceived();
      if (mounted) {
        setState(() {
          _sent = sent;
          _received = received;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        AppToast.error(context, e);
      }
    }
  }

  Future<void> _accept(Proposal proposal) async {
    setState(() => _actingOnId = proposal.id);
    try {
      await _service.accept(proposal.id);
      if (mounted) {
        AppToast.success(context, 'Propuesta aceptada');
        await _load();
      }
    } catch (e) {
      if (mounted) AppToast.error(context, e);
    } finally {
      if (mounted) setState(() => _actingOnId = null);
    }
  }

  Future<void> _reject(Proposal proposal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechazar propuesta'),
        content: const Text('¿Seguro que quieres rechazar esta propuesta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _actingOnId = proposal.id);
    try {
      await _service.reject(proposal.id);
      if (mounted) {
        AppToast.success(context, 'Propuesta rechazada');
        await _load();
      }
    } catch (e) {
      if (mounted) AppToast.error(context, e);
    } finally {
      if (mounted) setState(() => _actingOnId = null);
    }
  }

  Future<void> _complete(Proposal proposal) async {
    setState(() => _actingOnId = proposal.id);
    try {
      await _service.complete(proposal.id);
      if (mounted) {
        AppToast.success(context, 'Trueque completado');
        await _load();
      }
    } catch (e) {
      if (mounted) AppToast.error(context, e);
    } finally {
      if (mounted) setState(() => _actingOnId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final proposals = _tab == 0 ? _sent : _received;
    final myUserId = context.watch<AuthProvider>().user?.id;

    return MainShell(
      currentIndex: 1,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mis propuestas',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 24),
            UnderlineTabs(
              tabs: const ['Enviadas', 'Recibidas'],
              selectedIndex: _tab,
              onSelected: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.forestDeep,
                      ),
                    )
                  : proposals.isEmpty
                      ? Center(
                          child: Text(
                            _tab == 0
                                ? 'No has enviado propuestas'
                                : 'No tienes propuestas recibidas',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.forestDeep,
                          onRefresh: _load,
                          child: ListView.builder(
                            itemCount: proposals.length,
                            itemBuilder: (_, i) {
                              final proposal = proposals[i];
                              final isReceiver =
                                  proposal.receiver?.id == myUserId;
                              final isParticipant =
                                  proposal.proposer?.id == myUserId ||
                                      isReceiver;
                              final isPending =
                                  proposal.status == 'pendiente';
                              final isAccepted =
                                  proposal.status == 'aceptada';

                              return ProposalCard(
                                proposal: proposal,
                                isLoading: _actingOnId == proposal.id,
                                subtitle: _tab == 1
                                    ? 'De ${proposal.proposer?.name ?? 'usuario'}'
                                    : 'Para ${proposal.receiver?.name ?? 'usuario'}',
                                onAccept: _tab == 1 && isReceiver && isPending
                                    ? () => _accept(proposal)
                                    : null,
                                onReject: _tab == 1 && isReceiver && isPending
                                    ? () => _reject(proposal)
                                    : null,
                                onComplete: isParticipant && isAccepted
                                    ? () => _complete(proposal)
                                    : null,
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
