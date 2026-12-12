# Demo data for SideQuest — run with: bin/rails db:seed
# Every demo user has the password "password123".
#
# This wipes all users and groups, so in production it only runs when
# SEED_DEMO=1 is set (e.g. for a demo deploy).
if Rails.env.production? && ENV["SEED_DEMO"] != "1"
  puts "Skipping demo seeds in production (set SEED_DEMO=1 to load them)."
  return
end

puts "Cleaning the database..."
Group.destroy_all
User.destroy_all

puts "Creating users..."
PASSWORD = "password123"
people = {
  alex: ["Alex Rivera", "alex@sidequest.app"],
  maya: ["Maya",        "maya@sidequest.app"],
  joao: ["João",        "joao@sidequest.app"],
  rita: ["Rita",        "rita@sidequest.app"],
  sam:  ["Sam",         "sam@sidequest.app"],
  leo:  ["Leo",         "leo@sidequest.app"]
}
users = people.transform_values do |(name, email)|
  User.create!(name: name, email: email, password: PASSWORD)
end

# Finds the participant row of a user in an event
participant = ->(event, key) { event.participants.joins(:member).find_by!(members: { user_id: users[key].id }) }

puts "Creating groups..."
usuals = Group.create!(name: "The Usuals")
usuals.members.create!(user: users[:alex], role: :organiser)
%i[maya joao rita sam leo].each { |key| usuals.members.create!(user: users[key]) }

crew = Group.create!(name: "Climbing Crew")
crew.members.create!(user: users[:maya], role: :organiser)
%i[alex leo sam].each { |key| crew.members.create!(user: users[key]) }

friday = Date.current.next_occurring(:friday)

# ---------------------------------------------------------------------------
# Event 1: confirmed plan (Bowling) with votes, AI chat and group chat
# ---------------------------------------------------------------------------
puts "Creating 'Friday night out' (confirmed)..."
night = usuals.events.create!(
  name: "Friday night out",
  description: "Something fun for the whole group — not too pricey, ideally central.",
  location: "Central Lisbon"
)

profiles = {
  alex: [30, "Games, good food",  [-4, -2, 0, 1]],
  maya: [25, "Something active",  [-3, 0, 1, 2]],
  joao: [20, "Vegetarian",        [0, 1]],
  rita: [30, "Indoors please",    [-4, -1, 0]],
  sam:  [25, "Not too late",      [-2, 0, 2]],
  leo:  [35, "Live music",        [-3, 0, 1]]
}
profiles.each do |key, (budget, preferences, offsets)|
  person = participant.call(night, key)
  person.update!(budget: budget, preferences: preferences, status: :going)
  offsets.map { |offset| friday + offset }.select { |day| day >= Date.current }.each do |day|
    person.availabilities.create!(available_on: day)
  end
end

ideas = [
  ["Bowling",         "Easy group activity that fits every budget.",             22, 120, "Central Lisbon"],
  ["Escape room",     "A shared challenge for six — great for teamwork.",        28, 60,  "Baixa"],
  ["Board game café", "Relaxed and indoors, with plenty of veggie snacks.",      12, 180, "Príncipe Real"],
  ["Cinema night",    "Simple plan with lots of central options.",               9,  150, "Central Lisbon"]
].map do |name, description, price, minutes, location|
  night.activities.create!(name: name, description: description, price_per_person: price,
                           duration_minutes: minutes, location: location)
end

poll = Poll.create!(event: night, closes_at: 1.hour.ago)
options = ideas.map { |activity| poll.poll_options.create!(activity: activity) }
{ alex: 0, maya: 0, rita: 0, joao: 1, sam: 1 }.each do |key, index|
  poll.poll_votes.create!(participant: participant.call(night, key), poll_option: options[index])
end
night.update!(activity: ideas.first, status: :confirmed, starts_at: friday.in_time_zone.change(hour: 19))

night.ai_chat.ai_messages.create!([
  { role: "assistant", content: "I checked 6 calendars, budgets from €20–35 and everyone's preferences. #{friday.strftime('%A %-d %b')} from 19:00 works for all of you." },
  { role: "user",      content: "Something social but not too intense. Central Lisbon. João is vegetarian." },
  { role: "assistant", content: "Got it. Here are 4 ideas everyone can get behind — ranked by how well they fit the group." }
])

chat_lines = [
  [:maya, "Bowling, finally! I'm in."],
  [:joao, "Can someone book lanes for 7?"],
  [:alex, "Booked 2 lanes at 19:00. €22 each, pay me back whenever."],
  [:rita, "Legend. I'll bring snacks for after."],
  [:sam,  "Running 10 min late but I'll be there."],
  [:leo,  "Loser buys the first round."]
]
chat_lines.each_with_index do |(key, text), index|
  night.group_chat.group_messages.create!(
    participant: participant.call(night, key), content: text,
    created_at: (chat_lines.size - index).minutes.ago
  )
end

# ---------------------------------------------------------------------------
# Event 2: voting is open (Alex has not voted yet)
# ---------------------------------------------------------------------------
puts "Creating 'New Year dinner' (voting)..."
dinner = usuals.events.create!(
  name: "New Year dinner",
  description: "A relaxed dinner before midnight. Somewhere we can all sit together.",
  location: "Lisbon"
)
dinner.participants.each { |person| person.update!(status: :going, budget: 40) }
dinner_ideas = [
  ["Tasca dinner",     "Traditional food, long table for six, veggie options.", 35, 150, "Alfama"],
  ["Rooftop dinner",   "Nice view for the countdown, a bit pricier.",            45, 180, "Chiado"],
  ["Cook at Maya's",   "Everyone brings one dish — cheapest and cosiest.",       15, 240, "Maya's place"]
].map do |name, description, price, minutes, location|
  dinner.activities.create!(name: name, description: description, price_per_person: price,
                            duration_minutes: minutes, location: location)
end
dinner_poll = Poll.create!(event: dinner, closes_at: 20.hours.from_now)
dinner_options = dinner_ideas.map { |activity| dinner_poll.poll_options.create!(activity: activity) }
dinner_poll.poll_votes.create!(participant: participant.call(dinner, :maya), poll_option: dinner_options[2])
dinner_poll.poll_votes.create!(participant: participant.call(dinner, :rita), poll_option: dinner_options[0])
dinner.voting!

# ---------------------------------------------------------------------------
# Event 3: still collecting availability
# ---------------------------------------------------------------------------
puts "Creating 'Bouldering + brunch' (collecting availability)..."
climb = crew.events.create!(
  name: "Bouldering + brunch",
  description: "Morning bouldering session, then a long brunch.",
  location: "Lisbon"
)
{ maya: [25, "Early start", [1, 5]], leo: [20, "No eggs", [1, 2, 5]] }.each do |key, (budget, preferences, offsets)|
  person = participant.call(climb, key)
  person.update!(budget: budget, preferences: preferences, status: :going)
  offsets.each { |offset| person.availabilities.create!(available_on: friday + offset) }
end

puts "Creating open plans..."
load Rails.root.join("db/seeds/open_plans.rb")

puts "Done! #{User.count} users, #{Group.count} groups, #{Event.count} events."
puts "Log in with alex@sidequest.app / #{PASSWORD}"
