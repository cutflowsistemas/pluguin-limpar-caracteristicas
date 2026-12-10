# frozen_string_literal: true

require "sketchup.rb"
require "extensions.rb"

module LimparCaracteristicas
  EXTENSION = SketchupExtension.new(
    "Limpar Características",
    "limpar_caracteristicas/main"
  )
  EXTENSION.creator     = "PROJETOS IA"
  EXTENSION.description = "Remove etiqueta, instância, tipo, material e tingimento da seleção e de tudo dentro dela."
  EXTENSION.version     = "1.0.0"
  EXTENSION.copyright   = "2026"

  Sketchup.register_extension(EXTENSION, true)
end
