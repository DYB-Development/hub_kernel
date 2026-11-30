module HubKernel
  singleton_class.attr_writer :time_zone_reader

  def self.time_zone = @time_zone_reader.call
end
