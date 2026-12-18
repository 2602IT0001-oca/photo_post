class PostsController < ApplicationController
  before_action :set_owned_post,
                only: [ :edit, :update, :destroy ]

  def index
    @posts = Post.with_attached_image.order(created_at: :desc)
  end

  def show
    @post = Post.find(params[:id])
  end

  def new
    @post = current_user.posts.build
  end

  def create
    @post = current_user.posts.build(post_params)

    if @post.save
      redirect_to posts_path, notice: "投稿しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @post.update(post_params)
      redirect_to post_path(@post),
                  notice: "投稿を更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @post.destroy!

    redirect_to posts_path,
                notice: "投稿を削除しました",
                status: :see_other
  end

  private

  def set_owned_post
    @post = current_user.posts.find(params[:id])
  end

  def post_params
    params.require(:post).permit(
      :title,
      :content,
      :image
    )
  end
end
