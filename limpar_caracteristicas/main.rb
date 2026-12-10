# frozen_string_literal: true

require "sketchup.rb"

module LimparCaracteristicas
  module Main
    extend self

    def start
      return if @loaded

      @loaded = true

      cmd = UI::Command.new("Limpar Características") { limpar_selecao }
      cmd.menu_text = "Limpar Características"
      cmd.tooltip = "Limpa etiqueta, instância, tipo, material e tingimento"
      cmd.status_bar_text = "Remove características da seleção e de tudo dentro dela"
      cmd.small_icon = File.join(__dir__, "icon_24.png")
      cmd.large_icon = File.join(__dir__, "icon_32.png")

      UI.menu("Plugins").add_item(cmd)
      UI.menu("Tools").add_item(cmd)

      toolbar = UI::Toolbar.new("Limpar Características")
      toolbar.add_item(cmd)
      toolbar.restore
    end

    def limpar_selecao
      model = Sketchup.active_model
      selection = model.selection

      if selection.empty?
        UI.messagebox("Selecione um grupo ou componente para limpar.")
        return
      end

      model.start_operation("Limpar características", true)
      begin
        selection.to_a.each { |entity| limpar_entidade(entity, model) }
        model.commit_operation
      rescue StandardError => e
        model.abort_operation
        UI.messagebox("Erro ao limpar: #{e.message}")
      end
    end

    def limpar_entidade(entity, model)
      return unless entity && entity.valid?

      limpar_propriedades(entity, model)

      case entity
      when Sketchup::Group
        entity.entities.to_a.each { |child| limpar_entidade(child, model) }
      when Sketchup::ComponentInstance
        garantir_unico(entity)
        entity.definition.entities.to_a.each { |child| limpar_entidade(child, model) }
      end
    end

    def limpar_propriedades(entity, model)
      entity.name = "" if entity.respond_to?(:name=)

      if entity.respond_to?(:layer=)
        entity.layer = model.layers[0]
      end

      entity.material = nil if entity.respond_to?(:material=)
      entity.back_material = nil if entity.respond_to?(:back_material=)

      limpar_classificacao(entity)
    end

    def limpar_classificacao(entity)
      return unless entity.respond_to?(:get_classification_schemas)
      return unless entity.respond_to?(:remove_classification)

      entity.get_classification_schemas.each do |schema|
        begin
          entity.remove_classification(schema)
        rescue StandardError
          # Schema sem remoção segura — ignora e segue.
        end
      end
    end

    def garantir_unico(instance)
      return unless instance.is_a?(Sketchup::ComponentInstance)
      return unless instance.definition.count_instances > 1

      instance.make_unique
    end
  end

  Main.start
end
