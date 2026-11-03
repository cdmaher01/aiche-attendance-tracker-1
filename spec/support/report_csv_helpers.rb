# US-21 spec helpers: read the year-end report CSV without the csv gem (Ruby 3.4 no longer
# ships it by default and the app does not need it).
module ReportCsvHelpers
     # Parses RFC 4180 text (quoted fields, "" escapes, CRLF line ends) into rows of strings.
     # A blank line becomes an empty row, which separates report sections.
     def parse_report_csv(text)
          rows = []
          row = []
          field = +""
          quoted = false
          index = 0
          text = text.delete_prefix(YearEndReport::BOM)

          while index < text.length
               char = text[index]
               if quoted
                    if char == '"' && text[index + 1] == '"'
                         field << '"'
                         index += 1
                    elsif char == '"'
                         quoted = false
                    else
                         field << char
                    end
               elsif char == '"'
                    quoted = true
               elsif char == ","
                    row << field
                    field = +""
               elsif char == "\r" && text[index + 1] == "\n"
                    row << field unless row.empty? && field.empty?
                    rows << row
                    row = []
                    field = +""
                    index += 1
               else
                    field << char
               end
               index += 1
          end
          rows
     end

     # Rows of one report section: everything after its title row up to the next blank line.
     def csv_section(rows, title)
          start = rows.index([ title ])
          raise "CSV section #{title.inspect} not found" unless start

          rows.drop(start + 1).take_while(&:any?)
     end
end

RSpec.configure { |config| config.include ReportCsvHelpers }
