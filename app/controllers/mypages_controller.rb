class MypagesController < ApplicationController
  before_action :set_user

  def show
  end

  def edit
  end

  def update
    if @user.update(user_params)
      redirect_to mypage_path(@user),
                  notice: "ユーザー情報を更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_user
    @user = current_user

    unless params[:id] == current_user.id.to_s
      redirect_to mypage_path(current_user)
    end
  end

  def user_params
    params.require(:user).permit(
      :name,
      :email,
      :icon
    )
  end
end
