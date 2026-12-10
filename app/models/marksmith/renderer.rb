module Marksmith
  class Renderer
    # commonmarker 3 renders plain CommonMark by default, so commonmarker 2's defaults are passed by name.
    COMMONMARKER_OPTIONS = {
      render: { hardbreaks: true, github_pre_lang: true },
      extension: { strikethrough: true, table: true, autolink: true, tasklist: true, shortcodes: true, header_ids: "" }
    }.freeze
    COMMONMARKER_PLUGINS = { syntax_highlighter: { theme: "base16-ocean.dark" } }.freeze
    AUDIO_EXTENSIONS = %w[aac flac m4a mp3 oga ogg opus wav].freeze
    AUDIO_LINK_PATTERN = %r{<a href="([^"]+\.(?:#{AUDIO_EXTENSIONS.join("|")}))">(.*?)</a>}im

    def initialize(body:)
      @body = body
    end

    def render
      html = if Marksmith.configuration.parser == "commonmarker"
        render_commonmarker
      elsif Marksmith.configuration.parser == "kramdown"
        render_kramdown
      else
        render_redcarpet
      end

      embed_audio_links(html)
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

    private

    def embed_audio_links(html)
      html.gsub(AUDIO_LINK_PATTERN) do
        %(<audio controls src="#{$1}">#{$2}</audio>)
      end
    end
  end
end
