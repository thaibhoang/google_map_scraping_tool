class GoogleMapsSearchService
  include HTTParty
  base_uri "https://places.googleapis.com/v1"

  def initialize
    @api_key = ENV["GOOGLE_MAPS_API_KEY"]
  end

  def find_potential_clients(query:, location_bias: nil, page_token: nil)
    # 1. Cấu hình Header với Field Masking để tiết kiệm chi phí
    # Chúng ta chỉ yêu cầu các trường: Tên, Rating, và Website
    headers = {
      "Content-Type" => "application/json",
      "X-Goog-Api-Key" => @api_key,
      "X-Goog-FieldMask" => "places.displayName,places.rating,places.websiteUri,places.formattedAddress,nextPageToken"
    }

    body = { textQuery: query }
    body[:pageToken] = page_token if page_token

    response = self.class.post("/places:searchText", headers: headers, body: body.to_json)

    if response.success?
      parsed_body = response.parsed_response
      {
        results: process_results(parsed_body["places"]),
        next_page_token: parsed_body["nextPageToken"]
      }
    else
      { error: response.message, code: response.code, results: [] }
    end
  end

  private

  def process_results(places)
    return [] if places.blank?

    # 3. Logic lọc: Rating >= 3.0 VÀ không có Website
    puts "Number of places: #{places.count}"
    filtered = places.select do |place|
      rating = place["rating"] || 0
      # Kiểm tra thêm trường hợp website là chuỗi rỗng
      has_no_website = place["websiteUri"].blank?
      rating >= 3.0 && has_no_website
    end

    puts "Tìm thấy #{places.count} kết quả, giữ lại #{filtered.count} sau khi lọc."
    filtered
  end
end
