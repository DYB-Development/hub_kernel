require "hub_kernel/exposes"

module HubKernel
  singleton_class.attr_writer :time_zone_reader

  def self.time_zone = time_zone_reader.call

  def self.time_zone_reader = @time_zone_reader || raise(UnwiredPortError, "hub_kernel's business time zone is not wired")
  private_class_method :time_zone_reader
end
