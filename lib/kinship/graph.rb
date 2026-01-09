module Kinship
  class Graph
    attr_reader :models, :parents, :children

    def initialize(models:, attribute_provider:)
      @models = models
      @attribute_provider = attribute_provider

      @parents  = Hash.new { |h, k| h[k] = {} }
      @children = Hash.new { |h, k| h[k] = {} }

      build!
    end

    def parents(model)
      @parents[model] || {}
    end

    def children(model)
      @children[model] || {}
    end

    def families
      visited = {}
      groups = []

      @models.each do |model|
        next if visited[model]
        groups << bfs(model, visited)
      end

      groups
    end

    def path(from, to)
      return [from] if from == to

      queue = [[from]]
      seen = { from => true }

      until queue.empty?
        current = queue.shift
        node = current.last

        neighbors(node).each do |neighbor|
          next if seen[neighbor]

          path = current + [neighbor]
          return path if neighbor == to

          seen[neighbor] = true
          queue << path
        end
      end

      nil
    end

    def to_dot
      lines = []
      lines << "digraph Kinship {"

      @models.each do |model|
        lines << "  \"#{model.name}\";"
      end

      @parents.each do |child, parents|
        parents.each_value do |parent|
          lines << "  \"#{parent.name}\" -> \"#{child.name}\";"
        end
      end

      lines << "}"
      lines.join("\n")
    end

    private

    def build!
      lookup = @models.to_h { |m| [simple_name(m), m] }

      @models.each do |child|
        attributes_for(child).each do |attr|
          next unless attr.end_with?("_id")

          parent_key = attr.sub(/_id$/, "")
          parent = lookup[parent_key]
          next unless parent

          @parents[child][parent_key.to_sym] = parent
          @children[parent][pluralize(child).to_sym] = child
        end
      end
    end

    def attributes_for(model)
      attrs =
        if @attribute_provider.respond_to?(:call)
          @attribute_provider.call(model)
        else
          @attribute_provider[model]
        end

      raise ArgumentError, "attribute_provider must return Array<String>" unless attrs.is_a?(Array)
      attrs
    end

    def neighbors(model)
      (parents(model).values + children(model).values).uniq
    end

    def bfs(start, visited)
      queue = [start]
      group = []
      visited[start] = true

      until queue.empty?
        node = queue.shift
        group << node

        neighbors(node).each do |n|
          next if visited[n]
          visited[n] = true
          queue << n
        end
      end

      group
    end

    def simple_name(model)
      model.name
       .split("::")
       .last
       .gsub(/([a-z0-9])([A-Z])/, '\1_\2')
       .downcase
    end

    def pluralize(model)
      n = simple_name(model)
      n.end_with?("s") ? n : "#{n}s"
    end
  end
end

