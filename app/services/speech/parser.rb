module Speech
  class Parser
    WEIGHT_PATTERNS = /(\d+(?:[.,]\d+)?)\s*(?:kg|kilo|kilogramm)?/i
    REPS_PATTERN = /(\d+)\s*(?:wdh|wiederholungen?|reps?|mal)?/i
    
    # German number words
    NUMBER_WORDS = {
      'eins' => 1, 'ein' => 1, 'eine' => 1,
      'zwei' => 2, 'drei' => 3, 'vier' => 4, 'fünf' => 5,
      'sechs' => 6, 'sieben' => 7, 'acht' => 8, 'neun' => 9, 'zehn' => 10,
      'elf' => 11, 'zwölf' => 12, 'fünfzehn' => 15, 'zwanzig' => 20
    }
    
    def initialize(transcript)
      @transcript = normalize_transcript(transcript)
    end

    def parse
      {
        exercise: extract_exercise,
        sets: extract_sets,
        confidence: calculate_confidence
      }
    end

    private

    def normalize_transcript(text)
      normalized = text.downcase
      
      # Replace number words with digits
      NUMBER_WORDS.each do |word, number|
        normalized.gsub!(/\b#{word}\b/, number.to_s)
      end
      
      # Normalize "à" patterns
      normalized.gsub!(/à/, 'a')
      
      normalized
    end

    def extract_exercise
      # Try to match against known exercises
      exercises = Exercise.system_exercises.pluck(:name, :id)
      
      exercises.each do |name, id|
        # Fuzzy match - check if exercise name is in transcript
        if @transcript.include?(name.downcase) || 
           name.downcase.include?(@transcript.split.first)
          return { name: name, id: id, matched: true }
        end
      end
      
      # Extract first word(s) as potential exercise name
      words = @transcript.split(/\s+/)
      potential_name = words.first(2).join(' ').capitalize
      
      { name: potential_name, id: nil, matched: false }
    end

    def extract_sets
      sets = []
      
      # Try different patterns
      
      # Pattern 1: "100 kilo 5 5 5" - weight followed by multiple reps
      if @transcript =~ /(\d+(?:[.,]\d+)?)\s*(?:kg|kilo|kilogramm)?\s+((?:\d+\s*)+)/i
        weight = $1.to_f
        reps_list = $2.scan(/\d+/).map(&:to_i)
        
        reps_list.each do |rep_count|
          sets << { weight: weight, reps: rep_count }
        end
        
        return sets if sets.any?
      end
      
      # Pattern 2: "3 sätze a 10 mit 80" or "3 mal 10 mit 80"
      if @transcript =~ /(\d+)\s*(?:sätze?|mal|sets?)\s*(?:a|à|x)?\s*(\d+)\s*(?:mit|bei|@)?\s*(\d+(?:[.,]\d+)?)/i
        set_count = $1.to_i
        reps = $2.to_i
        weight = $3.to_f
        
        set_count.times do
          sets << { weight: weight, reps: reps }
        end
        
        return sets if sets.any?
      end
      
      # Pattern 3: "100 für 5, 5, 5" or "100 für 5 5 5"
      if @transcript =~ /(\d+(?:[.,]\d+)?)\s*(?:für|for)\s+((?:\d+[,\s]*)+)/i
        weight = $1.to_f
        reps_list = $2.scan(/\d+/).map(&:to_i)
        
        reps_list.each do |rep_count|
          sets << { weight: weight, reps: rep_count }
        end
        
        return sets if sets.any?
      end
      
      # Fallback: Extract all numbers and try to make sense
      numbers = @transcript.scan(/\d+(?:[.,]\d+)?/).map(&:to_f)
      
      if numbers.size >= 2
        # Assume first number > 20 is weight, rest are reps
        weight = numbers.find { |n| n > 20 } || numbers.first
        reps_list = numbers.select { |n| n <= 20 && n != weight }
        
        reps_list.each do |rep_count|
          sets << { weight: weight, reps: rep_count.to_i }
        end
      end
      
      sets
    end

    def calculate_confidence
      score = 0.0
      
      exercise_data = extract_exercise
      score += 0.4 if exercise_data[:matched]
      score += 0.2 if exercise_data[:name].present?
      
      sets_data = extract_sets
      score += 0.3 if sets_data.any?
      score += 0.1 if sets_data.size > 1
      
      score
    end
  end
end
