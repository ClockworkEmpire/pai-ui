# frozen_string_literal: true

# Streaming reader for JSONL (JSON Lines) files with pagination.
# JSONL files contain one JSON object per line, commonly used for
# logging events, API responses, and streaming outputs.
class JsonlStreamer
  DEFAULT_LIMIT = 50
  MAX_LIMIT = 200

  attr_reader :path, :total_lines

  def initialize(path)
    @path = path
    @total_lines = count_lines
  end

  # Reads a page of entries from the JSONL file
  # @param offset [Integer] number of lines to skip (0-indexed)
  # @param limit [Integer] maximum number of entries to return
  # @return [Array<Hash>] array of parsed JSON objects with metadata
  def read(offset: 0, limit: DEFAULT_LIMIT)
    return [] unless File.exist?(path)

    limit = [limit, MAX_LIMIT].min
    entries = []
    current_line = 0

    File.foreach(path) do |line|
      # Skip until we reach offset
      if current_line < offset
        current_line += 1
        next
      end

      # Stop if we have enough entries
      break if entries.size >= limit

      # Parse the JSON line
      entry = parse_line(line, current_line)
      entries << entry if entry

      current_line += 1
    end

    entries
  end

  # Returns pagination metadata
  # @param offset [Integer] current offset
  # @param limit [Integer] current limit
  # @return [Hash] pagination info
  def pagination(offset: 0, limit: DEFAULT_LIMIT)
    {
      offset: offset,
      limit: limit,
      total: total_lines,
      has_previous: offset > 0,
      has_next: (offset + limit) < total_lines,
      previous_offset: [offset - limit, 0].max,
      next_offset: offset + limit,
      current_page: (offset / limit) + 1,
      total_pages: (total_lines.to_f / limit).ceil
    }
  end

  # Check if a file is a JSONL file
  def self.jsonl?(path)
    File.extname(path).downcase == ".jsonl"
  end

  private

  def count_lines
    return 0 unless File.exist?(path)

    File.foreach(path).count
  rescue => e
    Rails.logger.warn "Failed to count lines in #{path}: #{e.message}"
    0
  end

  def parse_line(line, line_number)
    return nil if line.blank?

    json = JSON.parse(line.strip)
    {
      line_number: line_number,
      data: json,
      type: detect_entry_type(json),
      timestamp: extract_timestamp(json)
    }
  rescue JSON::ParserError => e
    {
      line_number: line_number,
      data: { raw: line.strip, error: e.message },
      type: :parse_error,
      timestamp: nil
    }
  end

  def detect_entry_type(json)
    return :message if json["type"] == "message"
    return :tool_use if json["type"] == "tool_use" || json["tool_use"]
    return :tool_result if json["type"] == "tool_result" || json["tool_result"]
    return :error if json["error"] || json["type"] == "error"
    return :content_block if json["type"]&.start_with?("content_block")

    :unknown
  end

  def extract_timestamp(json)
    # Try common timestamp field names
    %w[timestamp created_at time date].each do |field|
      return Time.parse(json[field]) if json[field]
    end
    nil
  rescue ArgumentError
    nil
  end
end
