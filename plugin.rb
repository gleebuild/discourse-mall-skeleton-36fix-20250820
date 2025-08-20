# frozen_string_literal: true
# name: discourse-mall-skeleton-36fix-20250820
# about: Minimal Mall endpoints (hello-style) tested for Discourse 3.6.x
# version: 0.0.4
# required_version: 3.0.0
# authors: ChatGPT

after_initialize do
  require_dependency 'application_controller'

  module ::Mallfix; end

  class ::Mallfix::BaseController < ::ApplicationController
    # Use minimal layout to ensure Ember never boots
    layout 'no_ember'
    # Avoid Discourse SPA preloader & login redirects
    skip_before_action :ensure_logged_in, raise: false
    skip_before_action :redirect_to_login_if_required, raise: false
    skip_before_action :preload_json, raise: false
  end

  class ::Mallfix::StoreController < ::Mallfix::BaseController
    def index
      # Prefer ERB view; provide explicit inline fallback for safety
      respond_to do |fmt|
        fmt.html { render :index }
        fmt.any  { render html: "<h1>商城 · 正常联通</h1><p>(inline fallback)</p>".html_safe }
      end
    end

    def admin
      raise Discourse::InvalidAccess.new unless current_user&.admin?
      respond_to do |fmt|
        fmt.html { render :admin }
        fmt.any  { render html: "<h1>管理 · 正常联通</h1><p>(inline fallback)</p>".html_safe }
      end
    end
  end

  # Highest priority routes, add alternate /xmall to bypass any external rewrite
  Discourse::Application.routes.prepend do
    get '/mall'        => 'mallfix/store#index'
    get '/mall/admin'  => 'mallfix/store#admin'
    get '/xmall'       => 'mallfix/store#index'
    get '/xmall/admin' => 'mallfix/store#admin'
  end
end
