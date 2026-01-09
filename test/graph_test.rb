require "minitest/autorun"
require "kinship"

class KinshipGraphTest < Minitest::Test
  class User; end
  class Post; end
  class PostLike; end
  class Orphan; end

  def attribute_provider
    {
      User => %w[id name],
      Post => %w[id user_id title],
      PostLike => %w[id post_id],
      Orphan => %w[id note]
    }
  end

  def setup
    @graph = Kinship.build(
      models: [User, Post, PostLike, Orphan],
      attribute_provider: attribute_provider
    )
  end

  def test_parents
    assert_equal({ user: User }, @graph.parents(Post))
    assert_equal({ post: Post }, @graph.parents(PostLike))
    assert_equal({}, @graph.parents(User))
  end

  def test_children
    assert_equal({ posts: Post }, @graph.children(User))
    assert_equal({ post_likes: PostLike }, @graph.children(Post))
    assert_equal({}, @graph.children(PostLike))
  end

  def test_families
    fams = @graph.families.map { |f| f.map(&:name).sort }.sort

    assert_equal(
      [
        ["KinshipGraphTest::Orphan"],
        ["KinshipGraphTest::Post", "KinshipGraphTest::PostLike", "KinshipGraphTest::User"]
      ].sort,
      fams
    )
  end

  def test_path
    assert_equal [User, Post, PostLike], @graph.path(User, PostLike)
    assert_nil @graph.path(Orphan, User)
  end

  def test_dot
    dot = @graph.to_dot
    assert_includes dot, "digraph"
    assert_includes dot, "User"
    assert_includes dot, "Post"
  end
end

