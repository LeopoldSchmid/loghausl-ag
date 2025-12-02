class RegistrationsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    
    if @user.save
      session[:user_id] = @user.id
      flash[:success] = "Account erfolgreich erstellt! Willkommen bei TripHausl 🎉"
      redirect_to root_path
    else
      flash.now[:alert] = "Fehler beim Erstellen des Accounts"
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :name)
  end
end
