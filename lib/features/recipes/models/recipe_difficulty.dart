enum RecipeDifficulty { easy, medium, hard }

extension RecipeDifficultyOrder on RecipeDifficulty {
  int get sortOrder {
    return switch (this) {
      RecipeDifficulty.easy => 0,
      RecipeDifficulty.medium => 1,
      RecipeDifficulty.hard => 2,
    };
  }
}
