# Clear existing exercises
Exercise.destroy_all

puts "Seeding exercises..."

# Main Compound Lifts
exercises = [
  # Squat Variations
  {
    name: "Kniebeugen (Barbell Back Squat)",
    name_en: "Barbell Back Squat",
    category: :compound,
    movement_pattern: :squat,
    muscle_groups: ["Quadriceps", "Glutes", "Hamstrings", "Core"],
    equipment: ["Barbell", "Rack"],
    system_default: true
  },
  {
    name: "Front Squat",
    name_en: "Front Squat",
    category: :compound,
    movement_pattern: :squat,
    muscle_groups: ["Quadriceps", "Core", "Upper Back"],
    equipment: ["Barbell", "Rack"],
    system_default: true
  },
  {
    name: "Goblet Squat",
    name_en: "Goblet Squat",
    category: :compound,
    movement_pattern: :squat,
    muscle_groups: ["Quadriceps", "Glutes"],
    equipment: ["Kettlebell", "Dumbbell"],
    system_default: true
  },

  # Deadlift Variations
  {
    name: "Kreuzheben (Conventional Deadlift)",
    name_en: "Conventional Deadlift",
    category: :compound,
    movement_pattern: :hinge,
    muscle_groups: ["Hamstrings", "Glutes", "Lower Back", "Traps"],
    equipment: ["Barbell"],
    system_default: true
  },
  {
    name: "Sumo Deadlift",
    name_en: "Sumo Deadlift",
    category: :compound,
    movement_pattern: :hinge,
    muscle_groups: ["Hamstrings", "Glutes", "Adductors"],
    equipment: ["Barbell"],
    system_default: true
  },
  {
    name: "Romanian Deadlift",
    name_en: "Romanian Deadlift",
    category: :compound,
    movement_pattern: :hinge,
    muscle_groups: ["Hamstrings", "Glutes", "Lower Back"],
    equipment: ["Barbell"],
    system_default: true
  },

  # Bench Press Variations
  {
    name: "Bankdrücken (Flat Bench Press)",
    name_en: "Flat Bench Press",
    category: :compound,
    movement_pattern: :push,
    muscle_groups: ["Chest", "Triceps", "Front Delts"],
    equipment: ["Barbell", "Bench"],
    system_default: true
  },
  {
    name: "Incline Bench Press",
    name_en: "Incline Bench Press",
    category: :compound,
    movement_pattern: :push,
    muscle_groups: ["Upper Chest", "Front Delts", "Triceps"],
    equipment: ["Barbell", "Bench"],
    system_default: true
  },
  {
    name: "Dumbbell Bench Press",
    name_en: "Dumbbell Bench Press",
    category: :compound,
    movement_pattern: :push,
    muscle_groups: ["Chest", "Triceps", "Front Delts"],
    equipment: ["Dumbbells", "Bench"],
    system_default: true
  },

  # Overhead Press
  {
    name: "Schulterdrücken (Overhead Press)",
    name_en: "Overhead Press",
    category: :compound,
    movement_pattern: :push,
    muscle_groups: ["Shoulders", "Triceps", "Upper Chest"],
    equipment: ["Barbell"],
    system_default: true
  },
  {
    name: "Dumbbell Shoulder Press",
    name_en: "Dumbbell Shoulder Press",
    category: :compound,
    movement_pattern: :push,
    muscle_groups: ["Shoulders", "Triceps"],
    equipment: ["Dumbbells"],
    system_default: true
  },

  # Pull Exercises
  {
    name: "Klimmzüge (Pull-ups)",
    name_en: "Pull-ups",
    category: :compound,
    movement_pattern: :pull,
    muscle_groups: ["Lats", "Biceps", "Upper Back"],
    equipment: ["Pull-up Bar"],
    system_default: true
  },
  {
    name: "Chin-ups",
    name_en: "Chin-ups",
    category: :compound,
    movement_pattern: :pull,
    muscle_groups: ["Lats", "Biceps"],
    equipment: ["Pull-up Bar"],
    system_default: true
  },
  {
    name: "Barbell Row",
    name_en: "Barbell Row",
    category: :compound,
    movement_pattern: :pull,
    muscle_groups: ["Lats", "Rhomboids", "Traps", "Biceps"],
    equipment: ["Barbell"],
    system_default: true
  },
  {
    name: "Dumbbell Row",
    name_en: "Dumbbell Row",
    category: :compound,
    movement_pattern: :pull,
    muscle_groups: ["Lats", "Rhomboids", "Biceps"],
    equipment: ["Dumbbell", "Bench"],
    system_default: true
  },

  # Isolation - Arms
  {
    name: "Bizeps Curls",
    name_en: "Bicep Curls",
    category: :isolation,
    movement_pattern: :pull,
    muscle_groups: ["Biceps"],
    equipment: ["Barbell", "Dumbbells"],
    system_default: true
  },
  {
    name: "Hammer Curls",
    name_en: "Hammer Curls",
    category: :isolation,
    movement_pattern: :pull,
    muscle_groups: ["Biceps", "Forearms"],
    equipment: ["Dumbbells"],
    system_default: true
  },
  {
    name: "Triceps Pushdown",
    name_en: "Triceps Pushdown",
    category: :isolation,
    movement_pattern: :push,
    muscle_groups: ["Triceps"],
    equipment: ["Cable"],
    system_default: true
  },
  {
    name: "Skull Crushers",
    name_en: "Skull Crushers",
    category: :isolation,
    movement_pattern: :push,
    muscle_groups: ["Triceps"],
    equipment: ["Barbell", "EZ Bar"],
    system_default: true
  },

  # Isolation - Legs
  {
    name: "Leg Press",
    name_en: "Leg Press",
    category: :compound,
    movement_pattern: :squat,
    muscle_groups: ["Quadriceps", "Glutes"],
    equipment: ["Machine"],
    system_default: true
  },
  {
    name: "Leg Curl",
    name_en: "Leg Curl",
    category: :isolation,
    movement_pattern: :hinge,
    muscle_groups: ["Hamstrings"],
    equipment: ["Machine"],
    system_default: true
  },
  {
    name: "Leg Extension",
    name_en: "Leg Extension",
    category: :isolation,
    movement_pattern: :squat,
    muscle_groups: ["Quadriceps"],
    equipment: ["Machine"],
    system_default: true
  },
  {
    name: "Calf Raises",
    name_en: "Calf Raises",
    category: :isolation,
    movement_pattern: :squat,
    muscle_groups: ["Calves"],
    equipment: ["Machine", "Dumbbells"],
    system_default: true
  },

  # Core
  {
    name: "Plank",
    name_en: "Plank",
    category: :isolation,
    movement_pattern: :carry,
    muscle_groups: ["Core", "Abs"],
    equipment: ["Bodyweight"],
    system_default: true
  },
  {
    name: "Ab Wheel Rollout",
    name_en: "Ab Wheel Rollout",
    category: :isolation,
    movement_pattern: :push,
    muscle_groups: ["Core", "Abs"],
    equipment: ["Ab Wheel"],
    system_default: true
  },

  # Lunges
  {
    name: "Ausfallschritte (Lunges)",
    name_en: "Lunges",
    category: :compound,
    movement_pattern: :lunge,
    muscle_groups: ["Quadriceps", "Glutes", "Hamstrings"],
    equipment: ["Dumbbells", "Barbell"],
    system_default: true
  },
  {
    name: "Bulgarian Split Squat",
    name_en: "Bulgarian Split Squat",
    category: :compound,
    movement_pattern: :lunge,
    muscle_groups: ["Quadriceps", "Glutes"],
    equipment: ["Dumbbells", "Bench"],
    system_default: true
  }
]

exercises.each do |exercise_data|
  Exercise.create!(exercise_data)
  print "."
end

puts "\n✅ Created #{Exercise.count} exercises!"
puts "   - Compound: #{Exercise.category_compound.count}"
puts "   - Isolation: #{Exercise.category_isolation.count}"
puts "   - Cardio: #{Exercise.category_cardio.count}"
