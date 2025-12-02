import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["installPrompt", "updatePrompt"]

    connect() {
        this.deferredPrompt = null
        this.setupServiceWorker()
        this.setupInstallPrompt()
        this.setupOnlineStatus()
    }

    async setupServiceWorker() {
        if (!('serviceWorker' in navigator)) {
            console.log('Service Worker not supported')
            return
        }

        try {
            const registration = await navigator.serviceWorker.register('/service-worker.js')
            console.log('Service Worker registered:', registration.scope)

            // Check for updates
            registration.addEventListener('updatefound', () => {
                const newWorker = registration.installing

                newWorker.addEventListener('statechange', () => {
                    if (newWorker.state === 'installed' && navigator.serviceWorker.controller) {
                        this.showUpdatePrompt()
                    }
                })
            })

            // Listen for controller change (new SW activated)
            navigator.serviceWorker.addEventListener('controllerchange', () => {
                window.location.reload()
            })

        } catch (error) {
            console.error('Service Worker registration failed:', error)
        }
    }

    setupInstallPrompt() {
        window.addEventListener('beforeinstallprompt', (e) => {
            e.preventDefault()
            this.deferredPrompt = e
            this.showInstallPrompt()
        })

        window.addEventListener('appinstalled', () => {
            console.log('PWA installed')
            this.deferredPrompt = null
            this.hideInstallPrompt()
        })
    }

    setupOnlineStatus() {
        window.addEventListener('online', () => {
            this.updateOnlineStatus(true)
            this.syncPendingData()
        })

        window.addEventListener('offline', () => {
            this.updateOnlineStatus(false)
        })

        // Initial status
        this.updateOnlineStatus(navigator.onLine)
    }

    async install() {
        if (!this.deferredPrompt) return

        this.deferredPrompt.prompt()
        const { outcome } = await this.deferredPrompt.userChoice

        console.log(`Install prompt outcome: ${outcome}`)
        this.deferredPrompt = null
        this.hideInstallPrompt()
    }

    async update() {
        const registration = await navigator.serviceWorker.getRegistration()
        if (registration && registration.waiting) {
            registration.waiting.postMessage({ type: 'SKIP_WAITING' })
        }
    }

    showInstallPrompt() {
        if (this.hasInstallPromptTarget) {
            this.installPromptTarget.classList.remove('hidden')
        }
    }

    hideInstallPrompt() {
        if (this.hasInstallPromptTarget) {
            this.installPromptTarget.classList.add('hidden')
        }
    }

    showUpdatePrompt() {
        if (this.hasUpdatePromptTarget) {
            this.updatePromptTarget.classList.remove('hidden')
        }
    }

    updateOnlineStatus(isOnline) {
        const indicator = document.getElementById('online-indicator')
        if (!indicator) return

        if (isOnline) {
            indicator.innerHTML = `
        <div class="flex items-center gap-2 text-green-400 text-sm">
          <div class="w-2 h-2 bg-green-400 rounded-full animate-pulse"></div>
          Online
        </div>
      `
        } else {
            indicator.innerHTML = `
        <div class="flex items-center gap-2 text-amber-400 text-sm">
          <div class="w-2 h-2 bg-amber-400 rounded-full"></div>
          Offline
        </div>
      `
        }
    }

    async syncPendingData() {
        if ('serviceWorker' in navigator && 'sync' in navigator.serviceWorker) {
            try {
                const registration = await navigator.serviceWorker.ready
                await registration.sync.register('sync-workouts')
                console.log('Background sync registered')
            } catch (error) {
                console.error('Background sync failed:', error)
            }
        }
    }

    async queueWorkout(data) {
        // Store workout in IndexedDB for later sync
        const db = await this.openDB()
        const tx = db.transaction('pending_workouts', 'readwrite')
        const store = tx.objectStore('pending_workouts')

        await store.add({
            data: data,
            csrfToken: document.querySelector('[name="csrf-token"]').content,
            timestamp: Date.now()
        })

        // Try to sync immediately if online
        if (navigator.onLine) {
            this.syncPendingData()
        }
    }

    openDB() {
        return new Promise((resolve, reject) => {
            const request = indexedDB.open('triphausl-db', 1)

            request.onerror = () => reject(request.error)
            request.onsuccess = () => resolve(request.result)

            request.onupgradeneeded = (event) => {
                const db = event.target.result

                if (!db.objectStoreNames.contains('pending_workouts')) {
                    db.createObjectStore('pending_workouts', { keyPath: 'id', autoIncrement: true })
                }
            }
        })
    }
}
