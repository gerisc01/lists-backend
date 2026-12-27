class ListError

  class Generic < StandardError
    # An id from the URL can hold invalid UTF-8, which Sinatra's log and to_json raise on.
    def message
      return super.scrub
    end
  end

  class BadRequest < Generic
  end

  class Validation < BadRequest
  end

  class NotFound < Generic
  end

  class InternalServer < Generic
  end

end