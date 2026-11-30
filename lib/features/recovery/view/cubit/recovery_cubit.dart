import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:found_it/core/events/reports_changed_notifier.dart';
import 'package:found_it/features/recovery/domain/entities/handover_contact_entity.dart';
import 'package:found_it/features/recovery/domain/entities/recovery_failure.dart';
import 'package:found_it/features/recovery/domain/use_cases/get_match_contact_use_case.dart';
import 'package:found_it/features/recovery/domain/use_cases/mark_item_recovered_use_case.dart';
import 'package:found_it/features/recovery/view/cubit/recovery_state.dart';

class RecoveryCubit extends Cubit<RecoveryState> {
  final GetMatchContactUseCase getMatchContact;
  final MarkItemRecoveredUseCase markItemRecovered;
  final ReportsChangedNotifier? reportsChangedNotifier;

  HandoverContactEntity? _lastContact;

  RecoveryCubit({
    required this.getMatchContact,
    required this.markItemRecovered,
    this.reportsChangedNotifier,
  }) : super(const RecoveryInitial());

  HandoverContactEntity? get _activeContact {
    return switch (state) {
      HandoverContactLoaded(:final contact) => contact,
      RecoverySubmitting(:final contact) => contact ?? _lastContact,
      RecoverySuccess(:final contact) => contact ?? _lastContact,
      RecoveryError(:final contact) => contact ?? _lastContact,
      _ => _lastContact,
    };
  }

  Future<void> loadContact(String matchId) async {
    _lastContact = null;
    emit(const RecoveryLoading());

    try {
      final contact = await getMatchContact(matchId);
      _lastContact = contact;
      emit(HandoverContactLoaded(contact));
    } on RecoveryFailure catch (f) {
      emit(RecoveryError(f.type, f.message));
    } catch (_) {
      emit(const RecoveryError(RecoveryFailureType.unknown));
    }
  }

  Future<bool> confirmRecovery(String matchId) async {
    final contact = _activeContact;
    if (contact != null) {
      _lastContact = contact;
    }
    emit(RecoverySubmitting(contact));

    try {
      await markItemRecovered(matchId);
      reportsChangedNotifier?.notify();
      emit(RecoverySuccess(contact));
      return true;
    } on RecoveryFailure catch (f) {
      emit(RecoveryError(f.type, f.message, contact));
      return false;
    } catch (_) {
      emit(RecoveryError(RecoveryFailureType.unknown, null, contact));
      return false;
    }
  }
}
