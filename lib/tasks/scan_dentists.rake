require "csv"

namespace :scan do
  desc "Tìm kiếm nha khoa tiềm năng"
  task :dentists, [ :query ] => :environment do |t, args|
    query = args[:query] || "nha khoa tại Hà Nội"
    file_name = "potential_leads_#{Time.now.strftime('%Y%m%d_%H%M%S')}.csv"

    service = GoogleMapsSearchService.new

    current_token = nil
    max_pages = 3
    pages_scanned = 0
    total_found = 0

    CSV.open(file_name, "wb") do |csv|
      csv << [ "Tên", "Số sao", "Địa chỉ", "Website", "Ghi chú" ]

      loop do
        pages_scanned += 1
        puts "--- Đang quét trang #{pages_scanned} ---"

        response = service.find_potential_clients(query: query, page_token: current_token)

        if response[:error]
          puts "Lỗi: #{response[:error]}"
          break
        end

        current_results = response[:results] || []

        current_results.each do |place|
          csv << [
            place.dig("displayName", "text"),
            place["rating"],
            place["formattedAddress"],
            "Chưa có",
            "Tiềm năng"
          ]
          total_found += 1
        end

        puts "Đã lưu thêm #{current_results.count} khách hàng trang này. Tổng cộng: #{total_found}"

        current_token = response[:next_page_token]

        break if current_token.blank? || pages_scanned >= max_pages

        puts "Đang chờ Google khởi tạo trang tiếp theo..."
        sleep(2)
      end
    end

    puts "--- HOÀN THÀNH ---"
    puts "Dữ liệu đã được lưu vào file: #{file_name}"
  end
end
