import { Controller } from "@hotwired/stimulus"

export default class AiSelector extends Controller {
  static targets = ["modelSelect"]
  static values = { configs: Object }

  connect() {
    this.updateModels()
  }

  modelSelectTargetConnected() {
    this.updateModels()
  }

  // Chamado quando o rádio button muda
  updateModels(event) {
    const radio = this.element.querySelector('input[name="ai_test[provider]"]:checked')
    if (!radio) return

    const provider = event ? event.target.value : radio.value
    const config = this.configsValue[provider]

    if (!config) return

    this.modelSelectTarget.innerHTML = ""
    config.models_active.forEach((modelName) => {
      const option = document.createElement("option")
      option.value = modelName
      option.text = modelName
      if (modelName === config.model_default) option.selected = true
      this.modelSelectTarget.appendChild(option)
    })

    if (event) {
      this.dispatch("change", { detail: { provider: provider } })
    }
  }

  // Chamado quando as Tabs avisam que mudaram
  syncFromTabs(event) {
    const provider = event.detail.provider
    const radio = this.element.querySelector(`input[name="provider"][value="${provider}"]`)
    if (radio && !radio.checked) {
      radio.checked = true
      this.updateModels() // Atualiza o select de modelos sem disparar novo evento
    }
  }

  // Muda o texto para "Aguardando resposta" no submit
  setLoadingState() {
    const radio = this.element.querySelector('input[name="ai_test[provider]"]:checked')
    if (radio) {
      this.dispatch("loading", { detail: { provider: radio.value } })
    }
  }
}
