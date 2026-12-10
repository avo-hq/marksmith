require "test_helper"

module Marksmith
  class MarkdownPreviewsControllerTest < ActionDispatch::IntegrationTest
    include Engine.routes.url_helpers

    test "renders an audio link as an audio player" do
      post markdown_previews_path, params: {
        body: "[sample.mp3](https://example.com/files/sample.mp3)",
        element_id: "marksmith-preview",
        extra_params: {}
      }, as: :turbo_stream

      assert_response :success
      assert_match %r{<audio controls="" src="https://example.com/files/sample.mp3">sample.mp3</audio>}, response.body
    end
  end
end
