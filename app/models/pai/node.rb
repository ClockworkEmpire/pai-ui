# frozen_string_literal: true

module Pai
  # Represents a filesystem node (file or directory) within the PAI structure.
  # This is a plain Ruby class (not ActiveRecord) that provides a clean interface
  # for navigating and displaying PAI filesystem contents.
  class Node
    attr_reader :path, :root

    # Icon mappings for common file extensions
    EXTENSION_ICONS = {
      "md" => "file-text",
      "markdown" => "file-text",
      "txt" => "file-text",
      "rb" => "file-code",
      "js" => "file-code",
      "ts" => "file-code",
      "py" => "file-code",
      "json" => "file-json",
      "yaml" => "file-code",
      "yml" => "file-code",
      "html" => "file-code",
      "css" => "file-code",
      "scss" => "file-code",
      "png" => "image",
      "jpg" => "image",
      "jpeg" => "image",
      "gif" => "image",
      "svg" => "image",
      "pdf" => "file-text",
      "log" => "file-text"
    }.freeze

    DEFAULT_FILE_ICON = "file"
    DIRECTORY_ICON = "folder"

    # Factory method to create a Node for a given root and relative path
    # @param root [Symbol, String] the PAI root (e.g., :skills, :history)
    # @param relative_path [String] path relative to the root (use "." or "" for root itself)
    # @return [Node, nil] the node if path exists, nil otherwise
    def self.for(root, relative_path = ".")
      absolute_path = PaiDirectory.resolve(root, relative_path)
      return nil unless absolute_path && File.exist?(absolute_path)

      new(absolute_path, root.to_sym)
    end

    # Creates a Node directly from an absolute path
    # Primarily for internal use when building child nodes
    # @param path [String] absolute filesystem path
    # @param root [Symbol] the PAI root this node belongs to
    def initialize(path, root)
      @path = path
      @root = root.to_sym
      @children = nil
      @content = nil
    end

    # Returns the relative path from the root
    # @return [String] the relative path
    def relative_path
      @relative_path ||= PaiDirectory.relative_path(root, path) || "."
    end

    # Returns the filename or directory name
    # @return [String] the basename of the path
    def name
      @name ||= File.basename(path)
    end

    # Returns the node type
    # @return [Symbol] :directory or :file
    def type
      @type ||= File.directory?(path) ? :directory : :file
    end

    # Returns the file extension (without leading dot)
    # @return [String, nil] the extension for files, nil for directories
    def extension
      return nil if directory?

      @extension ||= begin
        ext = File.extname(name)
        ext.empty? ? nil : ext[1..]
      end
    end

    # Checks if this node is a directory
    # @return [Boolean]
    def directory?
      type == :directory
    end

    # Checks if this node is a file
    # @return [Boolean]
    def file?
      type == :file
    end

    # Returns the last modified time
    # @return [Time, nil] mtime or nil if file doesn't exist
    def mtime
      @mtime ||= File.mtime(path)
    rescue Errno::ENOENT
      nil
    end

    # Returns the file size in bytes
    # @return [Integer, nil] size for files, nil for directories
    def size
      return nil if directory?

      @size ||= File.size(path)
    rescue Errno::ENOENT
      nil
    end

    # Returns child nodes for directories (lazy loaded)
    # Children are sorted: directories first, then files, alphabetically
    # @return [Array<Node>] array of child nodes, empty for files
    def children
      return [] if file?

      @children ||= PaiDirectory.list_sorted(path).filter_map do |child_path|
        self.class.new(child_path, root)
      end
    end

    # Returns file content (lazy loaded)
    # @return [String, nil] file content for files, nil for directories
    def content
      return nil if directory?

      @content ||= File.read(path)
    rescue Errno::ENOENT, Errno::EACCES
      nil
    end

    # Returns an appropriate icon name based on type and extension
    # @return [String] icon name suitable for use with icon libraries
    def icon
      return DIRECTORY_ICON if directory?

      extension ? EXTENSION_ICONS.fetch(extension.downcase, DEFAULT_FILE_ICON) : DEFAULT_FILE_ICON
    end

    # Returns the relative path for URL generation
    # Used by Rails URL helpers when generating routes
    # @return [String] the relative path
    def to_param
      relative_path
    end

    # Provides a human-readable representation
    # @return [String]
    def to_s
      "#<Pai::Node #{type}:#{root}/#{relative_path}>"
    end

    # Equality based on path and root
    def ==(other)
      other.is_a?(self.class) && path == other.path && root == other.root
    end
    alias eql? ==

    def hash
      [path, root].hash
    end
  end
end
