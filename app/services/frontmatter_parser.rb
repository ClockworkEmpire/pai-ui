# frozen_string_literal: true

# Extracts YAML frontmatter from markdown files.
# Handles files with or without frontmatter gracefully.
#
# Frontmatter is YAML between --- delimiters at the start of a file:
#   ---
#   title: My Document
#   date: 2024-01-15
#   ---
#   # Content starts here
class FrontmatterParser
  DELIMITER = "---"

  # Parses content and extracts frontmatter if present
  # @param content [String] the raw file content
  # @return [Hash] with :frontmatter (Hash) and :content (String) keys
  def self.parse(content)
    return { frontmatter: {}, content: content.to_s } if content.blank?

    lines = content.lines

    # Must start with frontmatter delimiter
    return { frontmatter: {}, content: content } unless lines.first&.strip == DELIMITER

    # Find the closing delimiter
    closing_index = lines[1..].index { |line| line.strip == DELIMITER }
    return { frontmatter: {}, content: content } unless closing_index

    # Extract frontmatter YAML (between the delimiters)
    frontmatter_lines = lines[1..closing_index]
    frontmatter_yaml = frontmatter_lines.join

    # Parse YAML safely
    begin
      frontmatter = YAML.safe_load(frontmatter_yaml, permitted_classes: [Date, Time, DateTime], symbolize_names: true) || {}
    rescue Psych::SyntaxError => e
      Rails.logger.warn "Failed to parse frontmatter: #{e.message}"
      frontmatter = {}
    end

    # Content is everything after the closing delimiter
    content_start = closing_index + 2  # +1 for 0-index, +1 to skip closing delimiter
    remaining_content = lines[content_start..].join

    { frontmatter: frontmatter, content: remaining_content }
  end

  # Checks if content has frontmatter
  # @param content [String] the raw file content
  # @return [Boolean]
  def self.has_frontmatter?(content)
    return false if content.blank?
    content.strip.start_with?(DELIMITER)
  end
end
