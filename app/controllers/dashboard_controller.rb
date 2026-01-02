# frozen_string_literal: true

class DashboardController < ApplicationController
  # GET /
  # Dashboard overview showing all PAI roots with stats and recent activity
  def show
    @roots = build_roots_data
    @recent_files = fetch_recent_files(limit: 10)
  end

  private

  # Builds data for each root including file counts and existence status
  def build_roots_data
    PaiDirectory.root_keys.map do |root|
      path = PaiDirectory.root_path(root)
      exists = PaiDirectory.root_exists?(root)

      {
        name: root,
        path: path,
        exists: exists,
        file_count: exists ? count_files(path) : 0,
        recent_file: exists ? most_recent_file(path) : nil
      }
    end
  end

  # Fetches the most recently modified files across all roots
  def fetch_recent_files(limit:)
    files = []

    PaiDirectory.root_keys.each do |root|
      next unless PaiDirectory.root_exists?(root)

      path = PaiDirectory.root_path(root)
      root_files = collect_files_recursive(path).map do |file|
        {
          path: file,
          root: root,
          relative_path: PaiDirectory.relative_path(root, file),
          name: File.basename(file),
          mtime: File.mtime(file)
        }
      end
      files.concat(root_files)
    end

    files.sort_by { |f| -f[:mtime].to_i }.first(limit)
  end

  # Counts total files (not directories) in a path recursively
  def count_files(path)
    collect_files_recursive(path).count
  end

  # Returns the most recently modified file in a directory
  def most_recent_file(path)
    files = collect_files_recursive(path)
    return nil if files.empty?

    most_recent = files.max_by { |f| File.mtime(f) }
    {
      path: most_recent,
      name: File.basename(most_recent),
      mtime: File.mtime(most_recent)
    }
  end

  # Recursively collects all files (excluding hidden files and directories)
  def collect_files_recursive(path)
    return [] unless File.directory?(path)

    files = []
    Dir.glob(File.join(path, "**", "*"), File::FNM_DOTMATCH).each do |entry|
      next if File.directory?(entry)
      next if File.basename(entry).start_with?(".")

      files << entry
    end
    files
  end
end
