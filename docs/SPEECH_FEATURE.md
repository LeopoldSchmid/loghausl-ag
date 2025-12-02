# Speech-to-Text Feature

## Overview

The Speech-to-Text feature allows users to log workout sets using voice commands instead of manual input. This significantly speeds up the logging process during workouts.

## Browser Support

The feature uses the **Web Speech API** which is supported in:
- Chrome/Edge (desktop & mobile)
- Safari (iOS 14.5+)
- Not supported in Firefox (as of 2024)

## Usage

### Basic Pattern

Simply say the exercise name, weight, and reps:

```
"Kniebeugen 100 Kilo 5 5 5"
→ Creates 3 sets of Squats at 100kg for 5 reps each
```

### Supported Patterns

1. **Simple list**: `[Exercise] [Weight] [Rep] [Rep] [Rep]`
   - "Bankdrücken 80 8 8 7"
   - "Deadlift 140 5 5 5"

2. **"für" pattern**: `[Exercise] [Weight] für [Rep] [Rep] [Rep]`
   - "Kniebeugen 100 für 5 5 5"

3. **"Sätze" pattern**: `[Count] Sätze à [Reps] mit [Weight]`
   - "3 Sätze à 10 mit 80"
   - "5 mal 8 mit 100"

4. **German numbers**: Works with number words
   - "drei Sätze à zehn mit 80"

## Implementation Details

### Components

1. **Stimulus Controller** (`speech_controller.js`)
   - Handles Web Speech API
   - Records audio and transcribes
   - Displays preview before saving

2. **Parser Service** (`Speech::Parser`)
   - Converts transcript to structured data
   - Fuzzy matches exercises
   - Extracts weight and reps using regex patterns

3. **API Endpoints**
   - `POST /speech/parse` - Parse transcript
   - `POST /workout_logs/:id/speech_sets` - Save parsed sets

### Parser Logic

The parser tries multiple regex patterns in order:

1. Weight followed by reps: `100 kilo 5 5 5`
2. Sätze pattern: `3 sätze a 10 mit 80`
3. "für" pattern: `100 für 5 5 5`
4. Fallback: Extract all numbers and guess

### Confidence Scoring

- 0.4 points: Exercise matched in database
- 0.2 points: Exercise name extracted
- 0.3 points: Sets extracted
- 0.1 points: Multiple sets found

High confidence (≥0.8) = Green badge
Medium confidence (≥0.5) = Yellow badge
Low confidence (<0.5) = Red badge

## Future Enhancements

### Whisper.cpp Integration (Offline)

For offline support and better accuracy, we can integrate Whisper.cpp via WebAssembly:

1. Load Whisper model in browser
2. Transcribe locally (no internet needed)
3. Queue for sync when offline

### LLM-Assisted Parsing

For complex/ambiguous inputs, send to LLM API:

```javascript
if (confidence < 0.5) {
  // Send to OpenAI/Claude for better parsing
  const llmResult = await parsewithLLM(transcript);
}
```

## Testing

Run parser specs:
```bash
bundle exec rspec spec/services/speech/parser_spec.rb
```

## Troubleshooting

**"Speech recognition not supported"**
- Use Chrome/Edge or Safari
- Check browser permissions for microphone

**Low confidence / Wrong parsing**
- Speak clearly and slowly
- Use one of the supported patterns
- Manually edit in preview before saving

**Exercise not found**
- System will create a new user exercise
- Or manually select from dropdown after
