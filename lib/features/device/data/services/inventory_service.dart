import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final inventoryProvider =
    AsyncNotifierProvider<InventoryNotifier, InventoryState>(() {
      return InventoryNotifier();
    });

class InventoryState {
  final int pilocarpineDoses;
  final int maxPilocarpine;
  final int wasteWickLevel;
  final int maxWasteWick;
  final int ampulesRemaining;

  InventoryState({
    this.pilocarpineDoses = 500,
    this.maxPilocarpine = 500,
    this.wasteWickLevel = 0,
    this.maxWasteWick = 100,
    this.ampulesRemaining = 10,
  });

  InventoryState copyWith({
    int? pilocarpineDoses,
    int? wasteWickLevel,
    int? ampulesRemaining,
  }) {
    return InventoryState(
      pilocarpineDoses: pilocarpineDoses ?? this.pilocarpineDoses,
      wasteWickLevel: wasteWickLevel ?? this.wasteWickLevel,
      ampulesRemaining: ampulesRemaining ?? this.ampulesRemaining,
      maxPilocarpine: maxPilocarpine,
      maxWasteWick: maxWasteWick,
    );
  }
}

class InventoryNotifier extends AsyncNotifier<InventoryState> {
  static const _keyPilocarpine = 'inv_pilocarpine';
  static const _keyWaste = 'inv_waste';
  static const _keyAmpules = 'inv_ampules';

  @override
  Future<InventoryState> build() async {
    return _loadInventory();
  }

  Future<InventoryState> _loadInventory() async {
    final prefs = await SharedPreferences.getInstance();
    return InventoryState(
      pilocarpineDoses: prefs.getInt(_keyPilocarpine) ?? 500,
      wasteWickLevel: prefs.getInt(_keyWaste) ?? 0,
      ampulesRemaining: prefs.getInt(_keyAmpules) ?? 10,
    );
  }

  Future<void> consumeDose() async {
    final currentState = state.value ?? InventoryState();
    if (currentState.pilocarpineDoses > 0) {
      final newState = currentState.copyWith(
        pilocarpineDoses: currentState.pilocarpineDoses - 1,
        wasteWickLevel: (currentState.wasteWickLevel + 1).clamp(
          0,
          currentState.maxWasteWick,
        ),
      );
      state = AsyncData(newState);
      await _saveState(newState);
    }
  }

  Future<void> replaceAmpule() async {
    final currentState = state.value ?? InventoryState();
    if (currentState.ampulesRemaining > 0) {
      final newState = currentState.copyWith(
        ampulesRemaining: currentState.ampulesRemaining - 1,
      );
      state = AsyncData(newState);
      await _saveState(newState);
    }
  }

  Future<void> _saveState(InventoryState inventory) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPilocarpine, inventory.pilocarpineDoses);
    await prefs.setInt(_keyWaste, inventory.wasteWickLevel);
    await prefs.setInt(_keyAmpules, inventory.ampulesRemaining);
  }
}
