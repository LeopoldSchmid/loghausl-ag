class SessionsController < ApplicationController
  def new
    # Login form
  end

  def create
    user = User.find_by(email: params[:email])
    
    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      flash[:success] = "Willkommen zurück, #{user.name || user.email}!"
      redirect_to root_path
    else
      flash.now[:alert] = "E-Mail oder Passwort ungültig"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:user_id] = nil
    flash[:notice] = "Erfolgreich abgemeldet"
    redirect_to root_path
  end
end
