# frozen_string_literal: true

# Service for resolving PAI directory paths and listing contents.
# Provides a centralized way to access PAI filesystem roots like
# history, skills, knowledge base, etc.
#
# Configuration via PAI_DIR environment variable (defaults to ~/.claude)
class PaiDirectory
  # Patterns for files/directories to exclude from listings
  EXCLUDED_PATTERNS = %w[
    .git
    .svn
    .hg
    node_modules
    .DS_Store
    __pycache__
    .cache
  ].freeze

  class << self
    # Returns the base PAI directory path from PAI_DIR constant
    # Falls back to ~/.claude if constant not defined
    def root
      defined?(PAI_DIR) ? PAI_DIR : File.expand_path("~/.claude")
    end

    # Returns hash of configured roots with their relative paths
    def roots
      {
        history: "history/",
        skills: "skills/"
      }.freeze
    end

    # Returns array of root keys (for iteration)
    def root_keys
      roots.keys
    end

    # Returns absolute path for a given root
    # @param root [Symbol, String] the root key
    # @return [String, nil] absolute path or nil if invalid root
    def root_path(root)
      resolve(root)
    end

    # Lists directory entries by absolute path (for internal use)
    # @param absolute_path [String] absolute filesystem path
    # @return [Array<String>] sorted array of absolute paths
    def list_sorted(absolute_path)
      return [] unless absolute_path && File.directory?(absolute_path)

      entries = Dir.children(absolute_path)
        .reject { |name| exclude?(name) }
        .map { |name| File.join(absolute_path, name) }

      # Sort: directories first, then files, alphabetically within each group
      dirs, files = entries.partition { |e| File.directory?(e) }
      sorted_dirs = dirs.sort_by { |e| File.basename(e).downcase }
      sorted_files = files.sort_by { |e| File.basename(e).downcase }

      sorted_dirs + sorted_files
    end

    # Resolves a relative path within a root to an absolute path
    # Returns nil if the root is invalid or path would escape the root
    #
    # @param root [Symbol, String] the root key (e.g., :history, :skills)
    # @param path [String, nil] relative path within the root
    # @return [String, nil] absolute path or nil if invalid
    def resolve(root, path = nil)
      root_key = root.to_sym
      root_subdir = roots[root_key]
      return nil unless root_subdir

      root_dir = File.join(self.root, root_subdir.chomp("/"))

      # Handle empty or root-only paths
      return root_dir if path.nil? || path.empty? || path == "."

      absolute = File.expand_path(path, root_dir)

      # Security check: ensure the resolved path is within the root
      return nil unless absolute.start_with?(root_dir)

      absolute
    end

    # Lists directory entries sorted: directories first, then files
    # Both groups sorted alphabetically (case-insensitive)
    # Excludes files matching EXCLUDED_PATTERNS
    #
    # @param root [Symbol, String] the root key (e.g., :history, :skills)
    # @param path [String, nil] relative path within the root
    # @return [Array<Hash>] array of entry hashes with :name, :path, :type keys
    def list(root, path = nil)
      absolute_path = resolve(root, path)
      return [] unless absolute_path && File.directory?(absolute_path)

      entries = Dir.children(absolute_path)
        .reject { |name| exclude?(name) }
        .map do |name|
          full_path = File.join(absolute_path, name)
          {
            name: name,
            path: full_path,
            type: File.directory?(full_path) ? :directory : :file
          }
        end

      # Sort: directories first, then files, alphabetically within each group
      dirs, files = entries.partition { |e| e[:type] == :directory }
      sorted_dirs = dirs.sort_by { |e| e[:name].downcase }
      sorted_files = files.sort_by { |e| e[:name].downcase }

      sorted_dirs + sorted_files
    end

    # Returns true if the file/directory name should be excluded from listings
    #
    # @param name [String] the file or directory name (not path)
    # @return [Boolean] true if should be hidden
    def exclude?(name)
      EXCLUDED_PATTERNS.include?(name)
    end

    # Checks if a root exists on the filesystem
    #
    # @param root [Symbol, String] the root key
    # @return [Boolean] true if the root directory exists
    def root_exists?(root)
      path = resolve(root)
      path && File.directory?(path)
    end

    # Returns the relative path from root to the given absolute path
    #
    # @param root [Symbol, String] the root key
    # @param absolute_path [String] absolute filesystem path
    # @return [String, nil] relative path or nil if not under root
    def relative_path(root, absolute_path)
      root_dir = resolve(root)
      return nil unless root_dir
      return nil unless absolute_path.start_with?(root_dir)

      rel = absolute_path.sub(%r{^#{Regexp.escape(root_dir)}/?}, "")
      rel.empty? ? "." : rel
    end
  end
end
