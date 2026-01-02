# frozen_string_literal: true

# Renders markdown to HTML with syntax highlighting for code blocks.
# Uses Redcarpet for markdown parsing and Rouge for syntax highlighting.
class MarkdownRenderer
  # Custom HTML renderer with Rouge syntax highlighting
  class HTMLRenderer < Redcarpet::Render::HTML
    def block_code(code, language)
      lexer = Rouge::Lexer.find_fancy(language, code) || Rouge::Lexers::PlainText.new
      formatter = Rouge::Formatters::HTMLInline.new(Rouge::Themes::Monokai.new)

      %(<pre class="highlight language-#{language || 'text'} bg-gray-900 rounded-lg p-4 overflow-x-auto text-sm"><code>#{formatter.format(lexer.lex(code))}</code></pre>)
    end
  end

  EXTENSIONS = {
    autolink: true,
    fenced_code_blocks: true,
    tables: true,
    strikethrough: true,
    no_intra_emphasis: true,
    highlight: true,
    superscript: true,
    footnotes: true
  }.freeze

  RENDER_OPTIONS = {
    hard_wrap: true,
    link_attributes: { target: "_blank", rel: "noopener noreferrer" }
  }.freeze

  def self.render(content)
    return "" if content.blank?

    renderer = HTMLRenderer.new(RENDER_OPTIONS)
    markdown = Redcarpet::Markdown.new(renderer, EXTENSIONS)

    markdown.render(content).html_safe
  end

  # Renders a code file with syntax highlighting (non-markdown)
  # @param content [String] the code content
  # @param language [String] the language for highlighting
  # @return [String] HTML with highlighted code
  def self.highlight_code(content, language = nil)
    return "" if content.blank?

    lexer = language ? Rouge::Lexer.find(language) : Rouge::Lexers::PlainText.new
    lexer ||= Rouge::Lexers::PlainText.new

    formatter = Rouge::Formatters::HTMLInline.new(Rouge::Themes::Monokai.new)
    highlighted = formatter.format(lexer.lex(content))

    %(<pre class="highlight language-#{language || 'text'} bg-gray-900 rounded-lg p-4 overflow-x-auto text-sm font-mono"><code>#{highlighted}</code></pre>).html_safe
  end

  # Maps file extensions to Rouge lexer names
  EXTENSION_TO_LEXER = {
    "rb" => "ruby",
    "js" => "javascript",
    "ts" => "typescript",
    "py" => "python",
    "json" => "json",
    "yaml" => "yaml",
    "yml" => "yaml",
    "html" => "html",
    "erb" => "erb",
    "css" => "css",
    "scss" => "scss",
    "sql" => "sql",
    "sh" => "shell",
    "bash" => "shell",
    "zsh" => "shell"
  }.freeze

  def self.lexer_for_extension(ext)
    EXTENSION_TO_LEXER[ext.to_s.downcase]
  end
end
