require "test_helper"

module Marksmith
  class MarksmithHelperTest < ActiveSupport::TestCase
    include Rails::Dom::Testing::Assertions

    # The markup is rendered without a layout so the tests don't depend on the
    # dummy app's Vite build. `::ApplicationController` is the dummy app's
    # controller, not the engine's, so the route proxies resolve as in a host app.
    def render_editor(**options)
      html = ::ApplicationController.render(
        inline: "<%= form_with model: Post.new, url: '/posts' do |form| %>" \
                "<%= form.marksmith :body, **options %>" \
                "<% end %>",
        locals: { options: }
      )
      @document = Nokogiri::HTML5.fragment(html)
    end

    def document_root_element
      @document
    end

    # Without JavaScript the editor must degrade to a plain, usable textarea.
    # Everything that only works with the Stimulus controller is rendered with
    # the `hidden` attribute and revealed by the controller on connect.

    test "without JavaScript the textarea and markdown help link are visible" do
      render_editor

      assert_select ".marksmith textarea.marksmith-textarea[name='post[body]']:not([hidden])"
      assert_select ".marksmith a.marksmith-help-link:not([hidden])"
    end

    test "without JavaScript the toolbar with tabs and formatting buttons is hidden" do
      render_editor

      assert_select ".marksmith-toolbar[hidden][data-marksmith-target='enhanced']" do
        assert_select ".marksmith-write-tab"
        assert_select ".marksmith-preview-tab"
        assert_select "markdown-toolbar"
      end
    end

    test "without JavaScript the upload button is hidden" do
      render_editor(enable_file_uploads: true)

      assert_select ".marksmith-upload-button[hidden][data-marksmith-target='enhanced']"
    end

    test "without JavaScript the gallery link is hidden" do
      render_editor(gallery: { enabled: true, open_path: "/gallery" })

      assert_select "a.marksmith-gallery-link[hidden][data-marksmith-target='enhanced']"
    end

    test "without JavaScript the preview pane is hidden" do
      render_editor

      assert_select ".marksmith-preview-pane[class~='ms:hidden']"
    end
  end
end
