
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["btn", "panel", "status"]

  select(event) {
    const element = event.currentTarget
    this.activate(element)

    // Avisa o AiSelector que a aba mudou
    const provider = element.dataset.provider
    this.dispatch("change", { detail: { provider: provider } })
  }

  syncFromSelector(event) {
    const provider = event.detail.provider
    const targetBtn = this.btnTargets.find(btn => btn.dataset.provider === provider)
    if (targetBtn) this.activate(targetBtn)
  }

  updateLoadingStatus(event) {
    const provider = event.detail.provider
  const statusElement = this.statusTargets.find(s => s.dataset.provider === provider)
  if (statusElement) {
    statusElement.innerHTML = `
      <div class="loading-spinner">
        <i data-lucide="loader-2" class="animate-spin"></i>
        <p>Aguardando resposta da ${this.capitalize(provider)}...</p>
      </div>`
      if (window.lucide) lucide.createIcons()
    }
  }

  activate(element) {
    const provider = element.dataset.provider

    // Toggle botões
    this.btnTargets.forEach(btn => btn.classList.toggle("active", btn === element))

    // Toggle painéis usando o ID original (ex: openai-res)
    this.panelTargets.forEach(panel => {
      panel.classList.toggle("active", panel.id === `${provider}-res`)
    })
  }

  capitalize(s) {
    return s.charAt(0).toUpperCase() + s.slice(1)
  }
}
