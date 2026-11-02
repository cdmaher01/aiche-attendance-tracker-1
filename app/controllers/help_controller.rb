require "redcarpet"

class HelpController < ApplicationController
  GUIDES = {
    "user" => { title: "Member User Guide", file: "user_guide.md" },
    "admin" => { title: "Administrator Guide", file: "admin_guide.md" }
  }.freeze

  before_action :require_admin, only: :show, if: -> { params[:guide] == "admin" }

  # GET /help - admins land on the admin guide, everyone else on the user guide
  def index
    redirect_to help_guide_path(member_signed_in? && current_member.admin? ? "admin" : "user")
  end

  # GET /help/:guide
  def show
    @guide = params[:guide]
    return head(:not_found) unless GUIDES.key?(@guide)

    @title = GUIDES[@guide][:title]
    @html = render_markdown(Rails.root.join("docs", GUIDES[@guide][:file]).read)
  end

  private

  def render_markdown(text)
    renderer = Redcarpet::Render::HTML.new(with_toc_data: true, escape_html: true)
    Redcarpet::Markdown.new(renderer, tables: true, autolink: true, fenced_code_blocks: true,
                                      no_intra_emphasis: true, strikethrough: true).render(text).html_safe
  end
end
