module ApplicationHelper
  AVATAR_COLORS = %w[lime teal orange blue gold].freeze

  # Lucide icons (https://lucide.dev) as inline SVG
  ICONS = {
    "users" => '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
    "sparkles" => '<path d="M12 3l1.9 5.8L20 11l-6.1 2.2L12 19l-1.9-5.8L4 11l6.1-2.2z"/>',
    "calendar" => '<rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/>',
    "message" => '<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>',
    "check" => '<polyline points="20 6 9 17 4 12"/>',
    "vote" => '<path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/>',
    "flag" => '<path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/>',
    "link" => '<path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>',
    "clock" => '<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
    "pin" => '<path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/>',
    "wallet" => '<rect x="2" y="6" width="20" height="14" rx="2"/><path d="M16 13h2"/><path d="M2 10h20"/>',
    "send" => '<line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/>',
    "plus" => '<line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>',
    "logout" => '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/>',
    "arrow" => '<line x1="5" y1="12" x2="19" y2="12"/><polyline points="12 5 19 12 12 19"/>',
    "pinned" => '<line x1="12" y1="17" x2="12" y2="22"/><path d="M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z"/>',
    "eye" => '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>',
    "eye-off" => '<path d="M9.9 4.24A9.1 9.1 0 0 1 12 4c7 0 10 8 10 8a13.2 13.2 0 0 1-1.67 2.68"/><path d="M6.61 6.61A13.5 13.5 0 0 0 2 12s3 8 10 8a9.7 9.7 0 0 0 5.39-1.61"/><path d="M14.12 14.12a3 3 0 1 1-4.24-4.24"/><line x1="2" y1="2" x2="22" y2="22"/>',
    "alert" => '<circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/>',
    "share" => '<circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><path d="m8.59 13.51 6.83 3.98M15.41 6.51l-6.82 3.98"/>',
    "mail" => '<rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-10 6L2 7"/>',
    "user-plus" => '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M19 8v6M22 11h-6"/>',
    "close" => '<path d="M18 6 6 18M6 6l12 12"/>',
    "food" => '<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/><path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>',
    "music" => '<path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/>',
    "mountain" => '<path d="m8 3 4 8 5-5 5 15H2L8 3z"/>',
    "film" => '<rect x="3" y="3" width="18" height="18" rx="2"/><path d="M7 3v18M17 3v18M3 7.5h4M3 12h18M3 16.5h4M17 7.5h4M17 16.5h4"/>',
    "dice" => '<rect x="3" y="3" width="18" height="18" rx="2"/><path d="M16 8h.01M8 8h.01M8 16h.01M16 16h.01M12 12h.01"/>',
    "target" => '<circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/>'
  }.freeze

  # First match wins, so the more specific words come first
  ACTIVITY_ICONS = {
    /music|jazz|concert|karaoke|gig|danc/i => "music",
    /cinema|film|movie|theat/i => "film",
    /game|quiz|escape|puzzle|casino/i => "dice",
    /hike|walk|beach|park|picnic|outdoor|trail|kayak|surf|garden|camp/i => "mountain",
    /bowl|climb|boulder|football|tennis|volley|golf|sport|swim|yoga|skat|bike|cycl/i => "target",
    /dinner|brunch|lunch|food|cook|restaurant|tapas|tasca|bbq|pizza|wine|café|cafe|bar\b|tasting/i => "food"
  }.freeze

  def icon(name, size: 18)
    svg = %(<svg width="#{size}" height="#{size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ) +
          %(stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">#{ICONS.fetch(name)}</svg>)
    svg.html_safe
  end

  def avatar(user, size: 40, ring: false)
    color = AVATAR_COLORS[user.id.to_i % AVATAR_COLORS.size]
    classes = ["avatar", "avatar-#{color}"]
    classes << "avatar-ring" if ring
    content_tag(:span, user.initial,
                class: classes.join(" "),
                title: user.display_name,
                style: "width:#{size}px;height:#{size}px;font-size:#{(size * 0.38).round}px")
  end

  def avatar_stack(users, size: 28)
    content_tag(:div, safe_join(users.map { |user| avatar(user, size: size, ring: true) }), class: "avatar-stack")
  end

  def status_chip(event)
    content_tag(:span, event.status_label, class: event.confirmed? ? "chip chip-lime" : "chip")
  end

  def nav_link(label, path, icon_name, active: false)
    link_to path, class: ["sq-nav-link", ("active" if active)].compact.join(" ") do
      icon(icon_name) + content_tag(:span, label)
    end
  end

  # Where /events/:id should go, depending on how far the planning is
  def event_step_path(event)
    case event.status
    when "collecting" then event_availability_path(event)
    when "ideas"      then event_ideas_path(event)
    when "voting"     then event_poll_path(event)
    else event_plan_path(event)
    end
  end

  # The group someone was invited to, while they log in or sign up (see InvitationsController)
  def invited_group
    token = session["user_return_to"].to_s[%r{\A/join/([^/?]+)\z}, 1]
    Group.find_by(invite_token: token) if token
  end

  def activity_icon(activity)
    ACTIVITY_ICONS.find { |words, _| activity.name.match?(words) }&.last || "sparkles"
  end

  # The band on top of a card: a quest trail in one of the brand colours, always the same for the same record
  TRAILS = [
    "M-10 74 C60 10 120 96 190 44 S320 20 410 62",
    "M-10 30 C70 84 130 4 200 52 S330 92 410 26",
    "M-10 60 C50 60 90 14 150 30 S260 92 410 34"
  ].freeze

  def trail_cover(record, icon_name)
    color = AVATAR_COLORS[record.id.to_i % AVATAR_COLORS.size]
    trail = TRAILS[record.id.to_i % TRAILS.size]
    content_tag(:div, class: "cover avatar-#{color}", "aria-hidden": true) do
      %(<svg viewBox="0 0 400 88" preserveAspectRatio="none"><path d="#{trail}"/></svg>).html_safe +
        content_tag(:span, icon(icon_name, size: 20), class: "cover-icon")
    end
  end

  # "Today", "Tomorrow", "In 6 days"
  def countdown(time)
    days = (time.to_date - Date.current).to_i
    case days
    when 0 then "Today"
    when 1 then "Tomorrow"
    when 2.. then "In #{days} days"
    else "Already happened"
    end
  end

  def invite_text(group, event = nil)
    planning = event && !event.confirmed? ? "We're planning #{event.name}." : "Let's plan something together."
    "Join #{group.name} on SideQuest. #{planning}"
  end

  # Dark on white in both themes, so every camera can read it
  def qr_code(url)
    RQRCode::QRCode.new(url, level: :m)
                   .as_svg(viewbox: true, use_path: true, color: "0B1220", module_size: 8)
                   .html_safe
  end

  # The assistant sometimes answers with **bold** and # headings
  def assistant_text(text)
    html_escape(text).gsub(/^\s*\#{1,4}\s+/, "").gsub(/\*\*(.+?)\*\*/, '<strong>\1</strong>').html_safe
  end

  def short_day(date)
    date.strftime("%a %-d %b")
  end

  def google_calendar_url(event)
    start = event.starts_at
    finish = start + (event.activity&.duration_minutes || 120).minutes
    params = {
      action: "TEMPLATE",
      text: "#{event.activity&.name} · #{event.name}",
      dates: "#{start.strftime('%Y%m%dT%H%M%S')}/#{finish.strftime('%Y%m%dT%H%M%S')}",
      location: event.location.to_s,
      details: "Planned with SideQuest"
    }
    "https://calendar.google.com/calendar/render?#{params.to_query}"
  end
end
