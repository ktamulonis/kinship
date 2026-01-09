# frozen_string_literal: true

require_relative "kinship/version"
require_relative "kinship/graph"

module Kinship
  def self.build(models:, attribute_provider:)
    Graph.new(models: models, attribute_provider: attribute_provider)
  end
end

