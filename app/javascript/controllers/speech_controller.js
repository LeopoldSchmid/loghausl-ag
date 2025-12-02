import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["button", "transcript", "status", "preview"]
    static values = {
        workoutLogId: Number,
        locale: { type: String, default: "de-DE" }
    }

    connect() {
        this.recognition = null
        this.isRecording = false

        // Check for HTTPS (required for microphone access on mobile)
        if (location.protocol !== 'https:' && location.hostname !== 'localhost') {
            this.showError("⚠️ HTTPS required for speech recognition on mobile devices. Works on localhost for testing.")
            this.buttonTarget.disabled = true
            this.buttonTarget.classList.add('opacity-50', 'cursor-not-allowed')
            return
        }

        this.setupRecognition()
    }

    setupRecognition() {
        if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
            this.showError("❌ Speech recognition not supported in this browser. Try Chrome or Safari.")
            this.buttonTarget.disabled = true
            this.buttonTarget.classList.add('opacity-50', 'cursor-not-allowed')
            return
        }

        const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition
        this.recognition = new SpeechRecognition()

        this.recognition.continuous = false
        this.recognition.interimResults = true
        this.recognition.lang = this.localeValue
        this.recognition.maxAlternatives = 1

        this.recognition.onstart = () => {
            this.isRecording = true
            this.updateUI('recording')
        }

        this.recognition.onresult = (event) => {
            const transcript = Array.from(event.results)
                .map(result => result[0].transcript)
                .join('')

            this.transcriptTarget.value = transcript
            this.parseTranscript(transcript)
        }

        this.recognition.onerror = (event) => {
            console.error('Speech recognition error:', event.error)
            this.showError(`Error: ${event.error}`)
            this.updateUI('idle')
        }

        this.recognition.onend = () => {
            this.isRecording = false
            this.updateUI('idle')
        }
    }

    toggle() {
        if (this.isRecording) {
            this.stop()
        } else {
            this.start()
        }
    }

    start() {
        if (!this.recognition) return

        try {
            this.recognition.start()
            this.transcriptTarget.value = ''
            this.clearPreview()
        } catch (error) {
            console.error('Failed to start recognition:', error)
        }
    }

    stop() {
        if (!this.recognition) return
        this.recognition.stop()
    }

    async parseTranscript(transcript) {
        if (!transcript.trim()) return

        try {
            const response = await fetch('/speech/parse', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
                },
                body: JSON.stringify({
                    transcript: transcript,
                    workout_log_id: this.workoutLogIdValue
                })
            })

            const data = await response.json()
            this.displayPreview(data)
        } catch (error) {
            console.error('Parse error:', error)
            this.showError('Failed to parse transcript')
        }
    }

    displayPreview(data) {
        if (!this.hasPreviewTarget) return

        const { exercise, sets, confidence } = data

        let html = `
      <div class="bg-white/5 rounded-lg p-4 border border-white/10">
        <div class="flex justify-between items-center mb-3">
          <h3 class="font-bold text-lg">${exercise.name}</h3>
          <span class="text-xs px-2 py-1 rounded ${this.confidenceClass(confidence)}">
            ${Math.round(confidence * 100)}% Confidence
          </span>
        </div>
        
        ${!exercise.matched ? '<p class="text-amber-400 text-sm mb-2">⚠️ Exercise not found - will create new</p>' : ''}
        
        <div class="space-y-2">
          ${sets.map((set, i) => `
            <div class="flex items-center gap-3 bg-black/20 rounded p-2">
              <span class="text-gray-500 text-sm">Set ${i + 1}:</span>
              <span class="font-mono font-bold text-blue-300">${set.weight}kg</span>
              <span class="text-gray-500">×</span>
              <span class="font-mono font-bold text-pink-300">${set.reps}</span>
            </div>
          `).join('')}
        </div>
        
        <div class="mt-4 flex gap-2">
          <button type="button" 
                  data-action="click->speech#saveResults" 
                  data-speech-results-value='${JSON.stringify(data)}'
                  class="btn btn-primary flex-1">
            Save Sets
          </button>
          <button type="button" 
                  data-action="click->speech#retry" 
                  class="btn bg-white/10 border-white/20">
            Retry
          </button>
        </div>
      </div>
    `

        this.previewTarget.innerHTML = html
    }

    async saveResults(event) {
        const data = JSON.parse(event.currentTarget.dataset.speechResultsValue)

        try {
            const response = await fetch(`/workout_logs/${this.workoutLogIdValue}/speech_sets`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
                },
                body: JSON.stringify(data)
            })

            if (response.ok) {
                window.location.reload()
            } else {
                this.showError('Failed to save sets')
            }
        } catch (error) {
            console.error('Save error:', error)
            this.showError('Failed to save sets')
        }
    }

    retry() {
        this.clearPreview()
        this.transcriptTarget.value = ''
        this.start()
    }

    updateUI(state) {
        const button = this.buttonTarget
        const status = this.statusTarget

        switch (state) {
            case 'recording':
                button.classList.add('bg-red-500', 'animate-pulse')
                button.classList.remove('bg-blue-500')
                button.textContent = '⏹ Stop Recording'
                status.textContent = 'Listening...'
                status.classList.remove('hidden')
                break
            case 'idle':
                button.classList.remove('bg-red-500', 'animate-pulse')
                button.classList.add('bg-blue-500')
                button.textContent = '🎤 Start Recording'
                status.classList.add('hidden')
                break
        }
    }

    clearPreview() {
        if (this.hasPreviewTarget) {
            this.previewTarget.innerHTML = ''
        }
    }

    showError(message) {
        if (this.hasStatusTarget) {
            this.statusTarget.textContent = message
            this.statusTarget.classList.remove('hidden')
            this.statusTarget.classList.add('text-red-400')
        }
    }

    confidenceClass(confidence) {
        if (confidence >= 0.8) return 'bg-green-500/20 text-green-400'
        if (confidence >= 0.5) return 'bg-amber-500/20 text-amber-400'
        return 'bg-red-500/20 text-red-400'
    }
}
