module ApplicationHelper
  # Generate the path URL for a Pai::Node based on its root
  def node_path_for(node)
    root = node.root.to_s
    path = node.relative_path

    if path == "." || path.blank?
      send("#{root}_root_path")
    else
      send("#{root}_path_path", path: path)
    end
  end

  # Determine icon type based on file extension
  def icon_for_file(filename)
    return "file" unless filename

    extension = File.extname(filename).delete(".").downcase

    case extension
    # Text files
    when "md", "markdown", "txt", "text"
      "file-text"
    # Code files
    when "rb", "rake", "gemspec"
      "file-code"
    when "js", "jsx", "mjs", "cjs"
      "file-code"
    when "ts", "tsx"
      "file-code"
    when "py", "pyw"
      "file-code"
    when "html", "htm", "erb", "haml", "slim"
      "file-code"
    when "css", "scss", "sass", "less"
      "file-code"
    when "json"
      "file-code"
    when "yml", "yaml"
      "file-code"
    when "xml", "xsl", "xslt"
      "file-code"
    when "sql"
      "file-code"
    when "sh", "bash", "zsh", "fish"
      "file-code"
    # Images
    when "png", "jpg", "jpeg", "gif", "svg", "webp", "ico", "bmp"
      "file-image"
    # Audio
    when "mp3", "wav", "ogg", "m4a", "flac", "aac"
      "file-audio"
    # Video
    when "mp4", "webm", "mov", "avi", "mkv", "m4v"
      "file-video"
    # Archives
    when "zip", "tar", "gz", "rar", "7z", "bz2"
      "file-archive"
    # PDF
    when "pdf"
      "file-pdf"
    # Config files
    when "env", "gitignore", "dockerignore", "editorconfig"
      "file-config"
    else
      "file"
    end
  end
end
