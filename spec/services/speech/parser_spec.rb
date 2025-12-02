require 'rails_helper'

RSpec.describe Speech::Parser do
  describe '#parse' do
    context 'with simple pattern: exercise + weight + reps' do
      it 'parses "Kniebeugen 100 kilo 5 5 5"' do
        parser = described_class.new("Kniebeugen 100 kilo 5 5 5")
        result = parser.parse

        expect(result[:sets]).to eq([
          { weight: 100.0, reps: 5 },
          { weight: 100.0, reps: 5 },
          { weight: 100.0, reps: 5 }
        ])
      end

      it 'parses "Bankdrücken 80 für 8 8 7"' do
        parser = described_class.new("Bankdrücken 80 für 8 8 7")
        result = parser.parse

        expect(result[:sets]).to eq([
          { weight: 80.0, reps: 8 },
          { weight: 80.0, reps: 8 },
          { weight: 80.0, reps: 7 }
        ])
      end
    end

    context 'with "sätze" pattern' do
      it 'parses "3 sätze a 10 mit 80"' do
        parser = described_class.new("3 sätze a 10 mit 80")
        result = parser.parse

        expect(result[:sets].size).to eq(3)
        expect(result[:sets]).to all(eq({ weight: 80.0, reps: 10 }))
      end

      it 'parses "5 mal 8 mit 100"' do
        parser = described_class.new("5 mal 8 mit 100")
        result = parser.parse

        expect(result[:sets].size).to eq(5)
        expect(result[:sets]).to all(eq({ weight: 100.0, reps: 8 }))
      end
    end

    context 'with German number words' do
      it 'converts "drei sätze à zehn mit 80"' do
        parser = described_class.new("drei sätze à zehn mit 80")
        result = parser.parse

        expect(result[:sets].size).to eq(3)
        expect(result[:sets]).to all(eq({ weight: 80.0, reps: 10 }))
      end
    end

    context 'exercise matching' do
      let!(:squat) { create(:exercise, name: "Kniebeugen", system_default: true) }

      it 'matches known exercise' do
        parser = described_class.new("Kniebeugen 100 5 5 5")
        result = parser.parse

        expect(result[:exercise][:matched]).to be true
        expect(result[:exercise][:id]).to eq(squat.id)
      end

      it 'returns unmatched for unknown exercise' do
        parser = described_class.new("SuperSquat 100 5 5 5")
        result = parser.parse

        expect(result[:exercise][:matched]).to be false
        expect(result[:exercise][:name]).to eq("Supersquat")
      end
    end

    context 'confidence scoring' do
      let!(:squat) { create(:exercise, name: "Kniebeugen", system_default: true) }

      it 'has high confidence for matched exercise with sets' do
        parser = described_class.new("Kniebeugen 100 5 5 5")
        result = parser.parse

        expect(result[:confidence]).to be >= 0.8
      end

      it 'has lower confidence for unmatched exercise' do
        parser = described_class.new("UnknownExercise 100 5")
        result = parser.parse

        expect(result[:confidence]).to be < 0.8
      end
    end
  end
end
