module Marksmith
  class Renderer
    # commonmarker 3 renders plain CommonMark by default. These were commonmarker 2's defaults, so the
    # preview keeps GitHub's tables, task lists, autolinks, line breaks and highlighting on either major.
    COMMONMARKER_OPTIONS = {
      render: { hardbreaks: true, github_pre_lang: true },
      extension: { strikethrough: true, table: true, autolink: true, tasklist: true, shortcodes: true, header_ids: "" }
    }.freeze
    COMMONMARKER_PLUGINS = { syntax_highlighter: { theme: "base16-ocean.dark" } }.freeze

    def initialize(body:)
      @body = body
    end

    def render
      if Marksmith.configuration.parser == "commonmarker"
        render_commonmarker
      elsif Marksmith.configuration.parser == "kramdown"
        render_kramdown
      else
        render_redcarpet
      end
    end

    def render_commonmarker
      # commonmarker expects an utf-8 encoded string
      body = @body.to_s.dup.force_encoding("utf-8")
      Commonmarker.to_html(body, options: COMMONMARKER_OPTIONS, plugins: COMMONMARKER_PLUGINS)
    end

    def render_redcarpet
      ::Redcarpet::Markdown.new(
        ::Redcarpet::Render::HTML,
        Marksmith.configuration.redcarpet_options.to_h
      ).render(@body)
    end

    def render_kramdown
      body = @body.to_s.dup.force_encoding("utf-8")
      Kramdown::Document.new(body).to_html
    end
  end
end
