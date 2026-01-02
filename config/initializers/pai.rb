# frozen_string_literal: true

# PAI Directory Configuration
#
# Defines the PAI_DIR constant from environment variable or defaults to ~/.claude
# This is used by PaiDirectory service to locate PAI filesystem roots.

pai_dir = ENV.fetch("PAI_DIR") { File.expand_path("~/.claude") }

# Validate the directory exists
unless File.directory?(pai_dir)
  if Rails.env.production?
    raise "PAI_DIR '#{pai_dir}' does not exist. " \
          "Set the PAI_DIR environment variable to a valid directory path."
  else
    Rails.logger.warn "PAI_DIR '#{pai_dir}' does not exist. Some PAI features may not work."
  end
end

# Define the constant for use by PaiDirectory and other services
PAI_DIR = pai_dir.freeze
