module Admin
     # US-21: year-end attendance report (page + CSV download). Admin::BaseController blocks
     # non-admins.
     class YearEndReportsController < BaseController
          # GET /admin/year_end_report(?year=2026)       -> report page with graphs
          # GET /admin/year_end_report.csv(?year=2026)   -> CSV download (AC-21.4)
          def show
               @years = EventSummary.available_years
               year = EventSummary.choose_year(params[:year], @years)
               @report = YearEndReport.new(school_year: year)

               respond_to do |format|
                    format.html
                    format.csv do
                         send_data @report.to_csv, filename: @report.filename,
                                                   type: "text/csv; charset=utf-8"
                    end
               end
          end
     end
end
