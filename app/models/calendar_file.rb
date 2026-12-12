# The plan as an .ics file, for Apple Calendar, Outlook and others.
# The time has no time zone on purpose: 19:00 stays 19:00 for everyone in the group.
class CalendarFile
  def initialize(event)
    @event = event
  end

  def to_s
    start = @event.starts_at
    finish = start + (@event.activity.duration_minutes || 120).minutes
    place = @event.location.presence || @event.activity.location

    [
      "BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//SideQuest//Plan//EN", "BEGIN:VEVENT",
      "UID:event-#{@event.id}@sidequest",
      "DTSTAMP:#{@event.updated_at.utc.strftime('%Y%m%dT%H%M%SZ')}",
      "DTSTART:#{start.strftime('%Y%m%dT%H%M%S')}",
      "DTEND:#{finish.strftime('%Y%m%dT%H%M%S')}",
      "SUMMARY:#{escape("#{@event.activity.name} (#{@event.name})")}",
      ("LOCATION:#{escape(place)}" if place.present?),
      "DESCRIPTION:#{escape("Planned with #{@event.group.name} on SideQuest")}",
      "END:VEVENT", "END:VCALENDAR", ""
    ].compact.join("\r\n")
  end

  private

  def escape(text)
    text.gsub(/[\\;,]/) { |char| "\\#{char}" }.gsub(/\r?\n/, "\\n")
  end
end
