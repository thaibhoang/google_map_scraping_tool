require "yaml"
require "csv"

namespace :scan do
  desc "Quét toàn bộ các quận ở 3 thành phố lớn"
  task :full, [ :category ] => :environment do |t, args|
    category = args[:category] || "nha khoa"
    locations = YAML.load_file(Rails.root.join("config", "locations.yml"))
    service = GoogleMapsSearchService.new

    file_name = "full_scan_#{category.parameterize}_#{Time.now.to_i}.csv"

    CSV.open(file_name, "wb") do |csv|
      csv << [ "Tên", "Số sao", "Địa chỉ", "Website" ]

      locations["vietnam_cities"].each do |city_key, city_data|
        city_name = city_data["name"]

        city_data["districts"].each do |district|
          full_query = "#{category} tại #{district}, #{city_name}"
          puts "--- Đang quét: #{full_query} ---"

          current_token = nil
          # Chỉ quét tối đa 2 trang mỗi quận để tiết kiệm tiền và tránh trùng lặp
          2.times do |i|
            response = service.find_potential_clients(query: full_query, page_token: current_token)
            break if response[:error] || response[:results].blank?

            response[:results].each do |place|
              csv << [
                place.dig("displayName", "text"),
                place["rating"],
                place["formattedAddress"],
                ""
              ]
            end

            current_token = response[:next_page_token]
            break if current_token.blank?
            sleep(1.5)
          end

          puts "Xong quận #{district}. Nghỉ 5 giây trước khi sang quận tiếp theo..."
          sleep(5) # Nghỉ lâu hơn giữa các quận để Google không chặn IP/API Key
        end
      end
    end
    puts "--- TẤT CẢ ĐÃ HOÀN TẤT! File: #{file_name} ---"
  end
end
