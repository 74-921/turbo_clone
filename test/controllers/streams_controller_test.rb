require "test_helper"

class TurboClone::StreamsHelperTest < ActionDispatch::IntegrationTest
  test "create with respond to" do
    post(articles_path, params: { article: { content: "something" } })
    assert_redirected_to articles_path

    post(articles_path, params: { article: { content: "something else" } }, as: :turbo_stream)

    assert_turbo_stream(action: "prepend", target: "articles")
  end

  test "update with respond to" do
    article = Article.create!(content: "something")

    patch(article_path(article), params: { article: { content: "something else" } })
    assert_equal "something else", article.reload.content

    patch(article_path(article), params: { article: { content: "something else" } }, as: :turbo_stream)
    assert_turbo_stream(action: "replace", target: article)
  end

  test "destroy with respond to" do
    article = Article.create!(content: "something")

    delete(article_path(article))
    assert_redirected_to articles_path
    assert_not Article.exists?(article.id)

    article = Article.create!(content: "another article")

    delete(article_path(article), as: :turbo_stream)
    assert_turbo_stream(action: "remove", target: article)
    assert_not Article.exists?(article.id)
  end
end
