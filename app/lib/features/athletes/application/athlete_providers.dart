import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../workouts/domain/workout_models.dart';
import '../domain/athlete_models.dart';

/// Offline-first famous athlete catalog seeded in Drift.
final athleteCatalogProvider = FutureProvider<List<AthleteProfile>>((
  ref,
) async {
  final db = ref.watch(appDatabaseProvider);
  final rows = await db.getAllAthletePrograms();
  return rows.map(AthleteProfile.fromRow).toList();
});

@immutable
class AthleteHubState {
  const AthleteHubState({
    this.searchQuery = '',
    this.disciplineFilter,
    this.realityTier = RealityTier.amateur,
    this.showFuelingSplits = false,
  });

  final String searchQuery;
  final TrainingDiscipline? disciplineFilter;
  final RealityTier realityTier;
  final bool showFuelingSplits;

  AthleteHubState copyWith({
    String? searchQuery,
    TrainingDiscipline? disciplineFilter,
    bool clearDisciplineFilter = false,
    RealityTier? realityTier,
    bool? showFuelingSplits,
  }) {
    return AthleteHubState(
      searchQuery: searchQuery ?? this.searchQuery,
      disciplineFilter: clearDisciplineFilter
          ? null
          : (disciplineFilter ?? this.disciplineFilter),
      realityTier: realityTier ?? this.realityTier,
      showFuelingSplits: showFuelingSplits ?? this.showFuelingSplits,
    );
  }
}

class AthleteHubNotifier extends Notifier<AthleteHubState> {
  @override
  AthleteHubState build() => const AthleteHubState();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void selectDisciplineFilter(TrainingDiscipline? discipline) {
    if (discipline == null) {
      state = state.copyWith(clearDisciplineFilter: true);
    } else {
      state = state.copyWith(disciplineFilter: discipline);
    }
  }

  void setRealityTier(RealityTier tier) {
    state = state.copyWith(realityTier: tier);
  }

  void setShowFuelingSplits(bool value) {
    state = state.copyWith(showFuelingSplits: value);
  }
}

final athleteHubProvider =
    NotifierProvider<AthleteHubNotifier, AthleteHubState>(
      AthleteHubNotifier.new,
    );

/// Filtered athlete profiles matching live search query and discipline filter.
final filteredAthletesProvider = Provider<AsyncValue<List<AthleteProfile>>>((
  ref,
) {
  final hub = ref.watch(athleteHubProvider);
  final catalogAsync = ref.watch(athleteCatalogProvider);
  final query = hub.searchQuery.trim().toLowerCase();

  return catalogAsync.whenData((athletes) {
    return athletes.where((athlete) {
      if (hub.disciplineFilter != null &&
          athlete.discipline != hub.disciplineFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return athlete.athleteName.toLowerCase().contains(query) ||
          athlete.sport.toLowerCase().contains(query) ||
          athlete.title.toLowerCase().contains(query) ||
          athlete.discipline.label.toLowerCase().contains(query) ||
          athlete.focusTags.any((t) => t.toLowerCase().contains(query));
    }).toList();
  });
});
