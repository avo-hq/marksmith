require "test_helper"

class MarksmithFormBuilderTest < ActiveSupport::TestCase
  # Avo's action forms are this kind: `form_with` without a model has `false` for its object.
  test "a form without a record shows the value it was given" do
    html = render_form "form_with(scope: :fields, url: '/') { |f| f.marksmith :notes, value: 'Given notes' }"

    assert_includes html, "Given notes"
  end

  test "a form with a record shows the record's value" do
    html = render_form "form_with(model: Post.new(body: 'Saved notes'), url: '/') { |f| f.marksmith :body }"

    assert_includes html, "Saved notes"
  end

  private

  def render_form(code)
    ApplicationController.render(inline: "<%= #{code} %>")
  end
end
