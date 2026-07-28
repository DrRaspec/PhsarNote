import 'package:phsar_note/features/onboarding/data/sources/onboarding_local_source.dart';
import 'package:phsar_note/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._localSource);

  final OnboardingLocalSource _localSource;

  @override
  Future<bool> isCompleted() => _localSource.isCompleted();

  @override
  Future<void> markCompleted() => _localSource.markCompleted();

  @override
  Future<void> reset() => _localSource.reset();
}
