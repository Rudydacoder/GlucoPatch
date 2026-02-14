class FoodDatabase {
  static final Map<String, Map<String, dynamic>> foods = {
    'biryani': {'carbs': 78.0, 'protein': 32.0, 'fat': 24.0, 'calories': 620},
    'rice': {'carbs': 45.0, 'protein': 4.0, 'fat': 1.0, 'calories': 206},
    'roti': {'carbs': 18.0, 'protein': 3.0, 'fat': 3.0, 'calories': 104},
    'chapati': {'carbs': 15.0, 'protein': 3.0, 'fat': 3.7, 'calories': 104},
    'dal': {'carbs': 20.0, 'protein': 9.0, 'fat': 1.0, 'calories': 116},
    'chicken': {'carbs': 0.0, 'protein': 31.0, 'fat': 3.6, 'calories': 165},
    'paneer': {'carbs': 3.6, 'protein': 18.0, 'fat': 20.0, 'calories': 265},
    'pizza': {'carbs': 33.0, 'protein': 12.0, 'fat': 10.0, 'calories': 266},
    'pasta': {'carbs': 43.0, 'protein': 8.0, 'fat': 1.3, 'calories': 221},
    'burger': {'carbs': 28.0, 'protein': 15.0, 'fat': 12.0, 'calories': 295},
    'salad': {'carbs': 8.0, 'protein': 3.0, 'fat': 5.0, 'calories': 90},
    'idli': {'carbs': 17.0, 'protein': 2.0, 'fat': 0.2, 'calories': 78},
    'dosa': {'carbs': 28.0, 'protein': 4.0, 'fat': 4.0, 'calories': 168},
    'samosa': {'carbs': 23.0, 'protein': 3.0, 'fat': 13.0, 'calories': 252},
    'paratha': {'carbs': 25.0, 'protein': 4.0, 'fat': 9.0, 'calories': 200},
    'egg': {'carbs': 0.6, 'protein': 6.0, 'fat': 5.0, 'calories': 78},
    'bread': {'carbs': 49.0, 'protein': 9.0, 'fat': 3.2, 'calories': 265},
    'banana': {'carbs': 23.0, 'protein': 1.1, 'fat': 0.3, 'calories': 89},
    'apple': {'carbs': 14.0, 'protein': 0.3, 'fat': 0.2, 'calories': 52},
    'milk': {'carbs': 5.0, 'protein': 3.4, 'fat': 1.0, 'calories': 42},
    'yogurt': {'carbs': 4.7, 'protein': 3.5, 'fat': 3.3, 'calories': 61},
    'oats': {'carbs': 66.0, 'protein': 17.0, 'fat': 7.0, 'calories': 389},
    'sandwich': {'carbs': 35.0, 'protein': 12.0, 'fat': 10.0, 'calories': 280},
    'soup': {'carbs': 15.0, 'protein': 5.0, 'fat': 3.0, 'calories': 110},
    'fish': {'carbs': 0.0, 'protein': 22.0, 'fat': 12.0, 'calories': 206},
    'steak': {'carbs': 0.0, 'protein': 25.0, 'fat': 19.0, 'calories': 271},
    'rice_bowl': {'carbs': 60.0, 'protein': 15.0, 'fat': 10.0, 'calories': 400},
    'noodles': {'carbs': 40.0, 'protein': 7.0, 'fat': 15.0, 'calories': 320},
    'coffee': {'carbs': 0.0, 'protein': 0.0, 'fat': 0.0, 'calories': 2},
    'tea': {'carbs': 0.0, 'protein': 0.0, 'fat': 0.0, 'calories': 2},
    'juice': {'carbs': 25.0, 'protein': 0.5, 'fat': 0.2, 'calories': 110},
    'soda': {'carbs': 35.0, 'protein': 0.0, 'fat': 0.0, 'calories': 140},
    'chocolate': {'carbs': 60.0, 'protein': 5.0, 'fat': 30.0, 'calories': 530},
    'ice_cream': {'carbs': 24.0, 'protein': 4.0, 'fat': 11.0, 'calories': 207},
    'cake': {'carbs': 50.0, 'protein': 4.0, 'fat': 15.0, 'calories': 350},
    'biscuit': {'carbs': 65.0, 'protein': 7.0, 'fat': 18.0, 'calories': 450},
    'poha': {'carbs': 25.0, 'protein': 3.0, 'fat': 5.0, 'calories': 160},
    'upma': {'carbs': 28.0, 'protein': 4.0, 'fat': 6.0, 'calories': 190},
    'vada': {'carbs': 15.0, 'protein': 4.0, 'fat': 12.0, 'calories': 180},
    'puri': {'carbs': 20.0, 'protein': 3.0, 'fat': 8.0, 'calories': 160},
    'khichdi': {'carbs': 25.0, 'protein': 6.0, 'fat': 4.0, 'calories': 170},
    'rajma': {'carbs': 22.0, 'protein': 9.0, 'fat': 2.0, 'calories': 140},
    'chole': {'carbs': 25.0, 'protein': 8.0, 'fat': 5.0, 'calories': 180},
    'naan': {'carbs': 45.0, 'protein': 8.0, 'fat': 6.0, 'calories': 260},
    'lassi': {'carbs': 25.0, 'protein': 6.0, 'fat': 5.0, 'calories': 180},
    'mango': {'carbs': 15.0, 'protein': 0.8, 'fat': 0.4, 'calories': 60},
    'grape': {'carbs': 18.0, 'protein': 0.6, 'fat': 0.2, 'calories': 69},
    'orange': {'carbs': 12.0, 'protein': 0.9, 'fat': 0.1, 'calories': 47},
    'watermelon': {'carbs': 8.0, 'protein': 0.6, 'fat': 0.2, 'calories': 30},
    'papaya': {'carbs': 11.0, 'protein': 0.5, 'fat': 0.3, 'calories': 43},
    'pineapple': {'carbs': 13.0, 'protein': 0.5, 'fat': 0.1, 'calories': 50},
    'strawberry': {'carbs': 8.0, 'protein': 0.7, 'fat': 0.3, 'calories': 32},
    'blueberry': {'carbs': 14.0, 'protein': 0.7, 'fat': 0.3, 'calories': 57},
    'avocado': {'carbs': 9.0, 'protein': 2.0, 'fat': 15.0, 'calories': 160},
    'tomato': {'carbs': 3.9, 'protein': 0.9, 'fat': 0.2, 'calories': 18},
    'potato': {'carbs': 17.0, 'protein': 2.0, 'fat': 0.1, 'calories': 77},
    'onion': {'carbs': 9.0, 'protein': 1.1, 'fat': 0.1, 'calories': 40},
    'cucumber': {'carbs': 3.6, 'protein': 0.7, 'fat': 0.1, 'calories': 15},
    'carrot': {'carbs': 10.0, 'protein': 0.9, 'fat': 0.2, 'calories': 41},
    'spinach': {'carbs': 3.6, 'protein': 2.9, 'fat': 0.4, 'calories': 23},
    'broccoli': {'carbs': 7.0, 'protein': 2.8, 'fat': 0.4, 'calories': 34},
    'cauliflower': {'carbs': 5.0, 'protein': 1.9, 'fat': 0.3, 'calories': 25},
    'capsicum': {'carbs': 6.0, 'protein': 1.0, 'fat': 0.2, 'calories': 30},
    'mushroom': {'carbs': 3.0, 'protein': 3.0, 'fat': 0.3, 'calories': 22},
    'corn': {'carbs': 19.0, 'protein': 3.0, 'fat': 1.0, 'calories': 86},
    'peas': {'carbs': 14.0, 'protein': 5.0, 'fat': 0.4, 'calories': 81},
    'beans': {'carbs': 7.0, 'protein': 1.8, 'fat': 0.1, 'calories': 31},
    'lentils': {'carbs': 20.0, 'protein': 9.0, 'fat': 0.4, 'calories': 116},
    'chickpeas': {'carbs': 27.0, 'protein': 9.0, 'fat': 2.6, 'calories': 164},
    'almonds': {'carbs': 22.0, 'protein': 21.0, 'fat': 49.0, 'calories': 576},
    'walnuts': {'carbs': 14.0, 'protein': 15.0, 'fat': 65.0, 'calories': 654},
    'peanuts': {'carbs': 16.0, 'protein': 26.0, 'fat': 49.0, 'calories': 567},
    'cashews': {'carbs': 30.0, 'protein': 18.0, 'fat': 44.0, 'calories': 553},
    'pistachios': {
      'carbs': 28.0,
      'protein': 20.0,
      'fat': 45.0,
      'calories': 562,
    },
  };

  static Map<String, dynamic>? findFood(String query) {
    String lowerQuery = query.toLowerCase();

    // Exact match first
    if (foods.containsKey(lowerQuery)) {
      return foods[lowerQuery];
    }

    // Partial match
    for (var entry in foods.entries) {
      if (entry.key.contains(lowerQuery) || lowerQuery.contains(entry.key)) {
        return entry.value;
      }
    }

    return null;
  }

  static double calculateGlycemicScore(Map<String, dynamic> nutrition) {
    double carbLoad = (nutrition['carbs'] ?? 0) / 10;
    return carbLoad.clamp(0.0, 10.0);
  }

  static double predictSpike(Map<String, dynamic> nutrition) {
    double baseSpike = (nutrition['carbs'] ?? 0) * 0.5;
    double proteinReduction = (nutrition['protein'] ?? 0) * 0.2;
    double fatReduction = (nutrition['fat'] ?? 0) * 0.1;
    return (baseSpike - proteinReduction - fatReduction).clamp(10.0, 100.0);
  }
}
