module Admin
     # Parent for every admin controller, so the admin check can't be forgotten.
     class BaseController < ApplicationController
          before_action :require_admin
     end
end
