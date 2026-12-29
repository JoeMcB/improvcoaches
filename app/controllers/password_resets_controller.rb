# frozen_string_literal: true

class PasswordResetsController < ApplicationController
  def new; end

  def index
    # Redirect to new action - this ensures old links still work
    redirect_to new_password_reset_path
  end

  def create
    user = User.find_by(email: params[:email])
    user&.send_password_reset

    redirect_to root_url, notice: 'An email has been sent with a link to reset your password.'
  end

  def edit
    @user = User.find_by!(password_reset_token: params[:id])
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error("Password reset failed for token: #{params[:id]}")
    # Show a user-friendly error
    redirect_to new_password_reset_path, alert: 'Password reset link is invalid or has expired. Please request a new one.'
  end

  def update
    @user = User.find_by!(password_reset_token: params[:id])

    user_params = params[:user]
    return head :bad_request unless user_params.is_a?(ActionController::Parameters)

    if @user.password_reset_time < Time.now - 2.hours
      redirect_to new_password_reset_path, alert: 'Password reset link has expired.'
    elsif @user.update(user_params.permit(:password, :password_confirmation))
      redirect_to login_path, notice: 'Your password has been updated.'
    else
      render :edit
    end
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error("Password reset update failed for token: #{params[:id]}")
    redirect_to new_password_reset_path, alert: 'Password reset link is invalid or has expired. Please request a new one.'
  end
end
