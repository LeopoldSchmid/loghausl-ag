import { Controller } from "@hotwired/stimulus"
import Sortable from 'sortablejs'

export default class extends Controller {
    static targets = ["weeks", "preview", "exerciseSearch", "exerciseResults"]
    static values = {
        templateId: Number,
        schema: Object
    }

    connect() {
        this.schema = this.schemaValue || this.defaultSchema()
        this.setupSortable()
        this.renderPreview()
    }

    setupSortable() {
        // Make weeks sortable
        if (this.hasWeeksTarget) {
            new Sortable(this.weeksTarget, {
                animation: 150,
                handle: '.drag-handle',
                onEnd: () => this.updateSchema()
            })
        }

        // Make days sortable within each week
        document.querySelectorAll('[data-sortable="days"]').forEach(el => {
            new Sortable(el, {
                animation: 150,
                group: 'days',
                handle: '.drag-handle',
                onEnd: () => this.updateSchema()
            })
        })

        // Make exercises sortable within each day
        document.querySelectorAll('[data-sortable="exercises"]').forEach(el => {
            new Sortable(el, {
                animation: 150,
                group: 'exercises',
                handle: '.drag-handle',
                onEnd: () => this.updateSchema()
            })
        })
    }

    addWeek() {
        const weekNumber = this.schema.weeks.length + 1

        this.schema.weeks.push({
            week: weekNumber,
            name: `Woche ${weekNumber}`,
            days: []
        })

        this.render()
        this.saveSchema()
    }

    addDay(event) {
        const weekIndex = parseInt(event.target.dataset.weekIndex)
        const dayNumber = this.schema.weeks[weekIndex].days.length + 1

        this.schema.weeks[weekIndex].days.push({
            day: dayNumber,
            name: `Tag ${dayNumber}`,
            exercises: []
        })

        this.render()
        this.saveSchema()
    }

    removeWeek(event) {
        const weekIndex = parseInt(event.target.dataset.weekIndex)

        if (confirm('Woche wirklich löschen?')) {
            this.schema.weeks.splice(weekIndex, 1)
            this.render()
            this.saveSchema()
        }
    }

    removeDay(event) {
        const weekIndex = parseInt(event.target.dataset.weekIndex)
        const dayIndex = parseInt(event.target.dataset.dayIndex)

        if (confirm('Tag wirklich löschen?')) {
            this.schema.weeks[weekIndex].days.splice(dayIndex, 1)
            this.render()
            this.saveSchema()
        }
    }

    removeExercise(event) {
        const weekIndex = parseInt(event.target.dataset.weekIndex)
        const dayIndex = parseInt(event.target.dataset.dayIndex)
        const exerciseIndex = parseInt(event.target.dataset.exerciseIndex)

        this.schema.weeks[weekIndex].days[dayIndex].exercises.splice(exerciseIndex, 1)
        this.render()
        this.saveSchema()
    }

    async searchExercises(event) {
        const query = event.target.value.trim()

        if (query.length < 2) {
            this.exerciseResultsTarget.innerHTML = ''
            return
        }

        try {
            const response = await fetch(`/exercises/search?q=${encodeURIComponent(query)}`)
            const exercises = await response.json()

            this.displayExerciseResults(exercises)
        } catch (error) {
            console.error('Exercise search failed:', error)
        }
    }

    displayExerciseResults(exercises) {
        const html = exercises.map(ex => `
      <div class="p-3 hover:bg-white/10 cursor-pointer rounded-lg transition-colors"
           data-action="click->template-builder#selectExercise"
           data-exercise-id="${ex.id}"
           data-exercise-name="${ex.name}">
        <div class="font-bold">${ex.name}</div>
        <div class="text-xs text-gray-500">${ex.category}</div>
      </div>
    `).join('')

        this.exerciseResultsTarget.innerHTML = html
    }

    selectExercise(event) {
        const exerciseId = parseInt(event.currentTarget.dataset.exerciseId)
        const exerciseName = event.currentTarget.dataset.exerciseName

        // Store selected exercise for adding to a day
        this.selectedExercise = { id: exerciseId, name: exerciseName }

        // Clear search
        this.exerciseSearchTarget.value = ''
        this.exerciseResultsTarget.innerHTML = ''

        // Show feedback
        this.showNotification(`${exerciseName} ausgewählt. Klicke auf einen Tag zum Hinzufügen.`)
    }

    addExerciseToDay(event) {
        if (!this.selectedExercise) {
            this.showNotification('Bitte zuerst eine Übung auswählen')
            return
        }

        const weekIndex = parseInt(event.target.dataset.weekIndex)
        const dayIndex = parseInt(event.target.dataset.dayIndex)

        this.schema.weeks[weekIndex].days[dayIndex].exercises.push({
            exercise_id: this.selectedExercise.id,
            exercise_name: this.selectedExercise.name,
            type: 'main',
            sets: [
                { percentage: 65, reps: 5 },
                { percentage: 75, reps: 5 },
                { percentage: 85, reps: 5 }
            ]
        })

        this.selectedExercise = null
        this.render()
        this.saveSchema()
    }

    updateExerciseType(event) {
        const { weekIndex, dayIndex, exerciseIndex } = event.target.dataset
        const type = event.target.value

        this.schema.weeks[weekIndex].days[dayIndex].exercises[exerciseIndex].type = type
        this.saveSchema()
    }

    addSet(event) {
        const { weekIndex, dayIndex, exerciseIndex } = event.target.dataset

        this.schema.weeks[weekIndex].days[dayIndex].exercises[exerciseIndex].sets.push({
            percentage: 70,
            reps: 5
        })

        this.render()
        this.saveSchema()
    }

    updateSet(event) {
        const { weekIndex, dayIndex, exerciseIndex, setIndex, field } = event.target.dataset
        const value = parseFloat(event.target.value)

        this.schema.weeks[weekIndex].days[dayIndex].exercises[exerciseIndex].sets[setIndex][field] = value
        this.saveSchema()
        this.renderPreview()
    }

    async saveSchema() {
        if (!this.templateIdValue) return

        try {
            const response = await fetch(`/template_builder/${this.templateIdValue}/update_schema`, {
                method: 'PATCH',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
                },
                body: JSON.stringify({ schema: this.schema })
            })

            if (response.ok) {
                this.showNotification('Gespeichert', 'success')
                this.renderPreview()
            }
        } catch (error) {
            console.error('Save failed:', error)
            this.showNotification('Fehler beim Speichern', 'error')
        }
    }

    render() {
        // Re-render the builder UI
        // This would typically use a template or Turbo Frame
        this.setupSortable()
    }

    renderPreview() {
        if (!this.hasPreviewTarget) return

        const html = this.generatePreviewHTML()
        this.previewTarget.innerHTML = html
    }

    generatePreviewHTML() {
        return this.schema.weeks.map((week, wi) => `
      <div class="card mb-4">
        <h3 class="font-bold text-lg mb-3">${week.name}</h3>
        ${week.days.map((day, di) => `
          <div class="mb-3 p-3 bg-white/5 rounded-lg">
            <h4 class="font-bold mb-2">${day.name}</h4>
            ${day.exercises.map((ex, ei) => `
              <div class="mb-2 text-sm">
                <div class="font-bold text-blue-400">${ex.exercise_name}</div>
                <div class="text-gray-400">
                  ${ex.sets.map(set => `${set.percentage}% × ${set.reps}`).join(', ')}
                </div>
              </div>
            `).join('')}
          </div>
        `).join('')}
      </div>
    `).join('')
    }

    showNotification(message, type = 'info') {
        // Simple toast notification
        const toast = document.createElement('div')
        toast.className = `fixed top-4 right-4 z-50 p-4 rounded-lg shadow-lg ${type === 'success' ? 'bg-green-500' :
                type === 'error' ? 'bg-red-500' :
                    'bg-blue-500'
            } text-white animate-slide-in`
        toast.textContent = message

        document.body.appendChild(toast)

        setTimeout(() => {
            toast.remove()
        }, 3000)
    }

    defaultSchema() {
        return {
            name: 'Neues Template',
            version: 1,
            inputs: {},
            weeks: []
        }
    }
}
