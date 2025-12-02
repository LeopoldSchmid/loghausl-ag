# Find exercises
squat = Exercise.find_by(name_en: "Barbell Back Squat")
bench = Exercise.find_by(name_en: "Flat Bench Press")
deadlift = Exercise.find_by(name_en: "Conventional Deadlift")
ohp = Exercise.find_by(name_en: "Overhead Press")

# 5/3/1 BBB Template
template = ProgramTemplate.find_or_create_by!(name: "5/3/1 Boring But Big") do |t|
  t.description = "The classic 5/3/1 template with 5x10 volume work. Great for hypertrophy and strength."
  t.system_default = true
  t.logic = {
    weeks: 4,
    days_per_week: 4,
    schedule: [
      { day: 1, lift: "Squat", exercise_id: squat&.id },
      { day: 2, lift: "Bench", exercise_id: bench&.id },
      { day: 3, lift: "Deadlift", exercise_id: deadlift&.id },
      { day: 4, lift: "OHP", exercise_id: ohp&.id }
    ]
  }
end

puts "✅ Created Template: #{template.name}"
