# frozen_string_literal: true

class ExplorerController < ApplicationController
  before_action :force_html_format

  # GET /:root/*path
  # Displays directory contents or file preview
  def show
    @root = params[:root].to_sym
    @path = params[:path].presence || ""
    @node = Pai::Node.for(@root, @path)

    if @node.nil?
      # Handle missing path - redirect to root or show 404
      redirect_to send("#{@root}_root_path"), alert: "Path not found"
      return
    end

    @breadcrumbs = build_breadcrumbs

    # For directories, load children; for files, prepare for document viewing
    if @node.directory?
      @children = @node.children
    elsif JsonlStreamer.jsonl?(@node.path)
      load_jsonl_entries
    end
  end

  private

  def force_html_format
    request.format = :html
  end

  def load_jsonl_entries
    offset = params[:offset].to_i
    limit = params[:limit].present? ? params[:limit].to_i : JsonlStreamer::DEFAULT_LIMIT

    streamer = JsonlStreamer.new(@node.path)
    @jsonl_entries = streamer.read(offset: offset, limit: limit)
    @jsonl_pagination = streamer.pagination(offset: offset, limit: limit)
  end

  def build_breadcrumbs
    crumbs = [{ name: @root.to_s.titleize, path: send("#{@root}_root_path") }]

    return crumbs if @path.blank?

    parts = @path.split("/")
    current_path = ""

    parts.each do |part|
      current_path = current_path.empty? ? part : "#{current_path}/#{part}"
      crumbs << {
        name: part,
        path: send("#{@root}_path_path", path: current_path)
      }
    end

    crumbs
  end
end
