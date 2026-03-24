module ProductSearchable
  def normalize_string(str)
    str.unicode_normalize(:nfd).gsub(/\p{Mn}/, "").downcase.strip
  end

  def search(query)
    tokens = normalize_string(query).split.reject(&:blank?)
    return none if tokens.empty?

    scope = all
    tokens.each { |token| scope = apply_token_filter(scope, token) }
    scope.limit(20)
  end
end
