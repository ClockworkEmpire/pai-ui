# frozen_string_literal: true

class SearchController < ApplicationController
  # GET /search?q=query
  def show
    @query = params[:q].to_s.strip
    @results = search_files(@query) if @query.present?
    @results ||= []
  end

  private

  def search_files(query)
    results = []
    query_downcase = query.downcase

    PaiDirectory.root_keys.each do |root|
      next unless PaiDirectory.root_exists?(root)

      root_path = PaiDirectory.root_path(root)

      # Search files recursively
      Dir.glob(File.join(root_path, "**", "*")).each do |file_path|
        next if File.directory?(file_path)
        next if PaiDirectory.exclude?(File.basename(file_path))

        filename = File.basename(file_path)

        # Match filename
        if filename.downcase.include?(query_downcase)
          relative = file_path.sub("#{root_path}/", "")
          results << {
            root: root,
            path: relative,
            name: filename,
            mtime: File.mtime(file_path),
            match_type: :filename
          }
        end
      end
    end

    # Sort by relevance (exact matches first) then by mtime
    results.sort_by { |r| [r[:name].downcase == query_downcase ? 0 : 1, -r[:mtime].to_i] }
           .first(50)
  end
end
