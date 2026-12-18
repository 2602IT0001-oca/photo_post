require "test_helper"

class PhotoPostTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def picture
    file_fixture_upload(Rails.root.join("app/assets/images/NoImage.png").to_s, "image/png")
  end

  test "registration, profile image, rename and sign in with the new name" do
    get root_path
    assert_select "input#user_name"
    get new_user_registration_path
    assert_select "input#user_icon"
    post user_registration_path, params: {
      user: { name: "登録", email: "new@example.com", password: "secret", password_confirmation: "secret" }
    }
    user = User.find_by!(name: "登録")
    assert_redirected_to mypage_path(user)
    follow_redirect!
    assert_select "img[alt='画像なし'][width='600'][height='600']"
    get edit_mypage_path(user)
    assert_response :success
    patch mypage_path(user), params: { user: { name: "変更", icon: picture } }
    follow_redirect!
    assert_select "img[alt='アイコン画像'][width='600'][height='600']"
    assert user.reload.icon.attached?
    old_blob = user.icon.blob_id
    patch mypage_path(user), params: { user: { icon: picture } }
    assert_not_equal old_blob, user.reload.icon.blob_id
    delete destroy_user_session_path
    assert_redirected_to new_user_session_path
    post user_session_path, params: { user: { name: "変更", password: "secret" } }
    assert_redirected_to mypage_path(user)
  end

  test "post content and image persist and the title opens the full image" do
    sign_in users(:one)
    post posts_path, params: { post: { title: "猫", content: "本文", image: picture, user_id: users(:two).id } }
    item = users(:one).posts.find_by!(title: "猫")
    assert_equal "本文", item.content
    assert item.image.attached?
    assert_redirected_to posts_path
    follow_redirect!
    assert_select "a[href='#{post_path(item)}']", text: "猫"
    assert_select "img[alt='猫'][width='300'][height='300']"
    assert_select "img[alt='画像なし'][width='300']"
    get post_path(item)
    assert_select "img[alt='猫'][width='600'][height='600']"
    patch post_path(item), params: { post: { content: "変更" } }
    assert_equal "変更", item.reload.content
    assert item.image.attached?
    patch post_path(item), params: { post: { title: "" } }
    assert_response :unprocessable_content
    assert_equal "猫", item.reload.title
    delete post_path(item)
    assert_not Post.exists?(item.id)
  end

  test "guest and non-owner cannot change records" do
    get posts_path
    assert_redirected_to new_user_session_path
    sign_in users(:two)
    item = posts(:one)
    patch mypage_path(users(:one)), params: { user: { name: "変更" } }
    assert_redirected_to mypage_path(users(:two))
    patch post_path(item), params: { post: { title: "変更" } }
    assert_response :not_found
    delete post_path(item)
    assert_response :not_found
    assert_equal "MyString", item.reload.title
  end

  test "length boundaries and optional content" do
    user = users(:one)
    user.name = "名" * 20
    assert user.valid?
    user.name += "名"
    assert_not user.valid?
    item = posts(:one)
    item.title = "題" * 20
    item.content = "文" * 200
    assert item.valid?
    item.content = nil
    assert item.valid?
    item.title += "題"
    item.content = "文" * 201
    assert_not item.valid?
    assert item.errors.of_kind?(:content, :too_long)
    assert item.errors.of_kind?(:title, :too_long)
  end
end
