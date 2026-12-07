class ApplicationController < ActionController::Base
  # Every page needs a logged-in user, except the ones that skip this
  before_action :authenticate_user!, unless: :devise_controller?
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  # Allow the extra "name" field on sign up and account edit
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name])
  end

  def after_sign_in_path_for(resource)
    stored_location_for(resource) || groups_path
  end

  def after_sign_out_path_for(_resource_or_scope)
    root_path
  end
end
