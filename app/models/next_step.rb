# Works out what one person should do next in an event, so every page can say it.
#   step = NextStep.for(event, participant, organiser: true)
#   step.title      # => "Your turn: mark the days you're free"
#   step.your_turn? # => true
# The page and button for each key live in NextStepsHelper.
class NextStep
  attr_reader :event, :key, :title, :text

  def self.for(event, participant, organiser:)
    new(event, participant, organiser)
  end

  def self.for_user(event, user)
    participant = event.participants.joins(:member).find_by(members: { user_id: user.id })
    new(event, participant, event.group.organiser?(user))
  end

  def initialize(event, participant, organiser)
    @event = event
    @participant = participant
    @organiser = organiser
    @your_turn = false
    @remind = false
    work_out
  end

  def your_turn? = @your_turn

  # True when the organiser is waiting for others and could send them the link
  def remind? = @remind

  private

  def work_out
    if event.confirmed? then set(:plan, "It's a plan", "Everything is decided. See you there!")
    elsif event.voting? then voting
    elsif !shared_days?(@participant)
      set(:share_days, "Your turn: mark the days you're free",
          "Tap your days, add a budget if you have one, then save.", your_turn: true)
    elsif event.collecting? then collecting
    else choosing
    end
  end

  def collecting
    waiting = people.reject { |person| shared_days?(person) }

    if !@organiser
      set(:suggest, "You're done for now",
          waiting.any? ? "Waiting for #{names(waiting)}. You can already suggest an idea." : "Everyone has shared their days. You can already suggest an idea.")
    elsif people.one?
      set(:choose_ideas, "Now bring your friends in",
          "Send them the invite link. They join the group and land right here.", remind: true)
    elsif waiting.any?
      set(:choose_ideas, "#{people.size - waiting.size} of #{people.size} have shared their days",
          "Waiting for #{names(waiting)}. Remind them, or start on ideas now.", remind: true)
    else
      set(:choose_ideas, "Everyone has shared their days", "Time to find something to do.", your_turn: true)
    end
  end

  def choosing
    if !@organiser
      set(:suggest, "Got an idea? Add it to the list", "#{organiser_name} starts the vote when the list is ready.")
    elsif event.activities.none?
      set(:choose_ideas, "Add a few ideas", "Ask the assistant or write your own. Then the group votes.", your_turn: true)
    else
      set(:start_vote, "Tick the ideas you like, then start the vote", "Everyone gets one vote.", your_turn: true)
    end
  end

  def voting
    voter_ids = event.poll ? event.poll.poll_votes.pluck(:participant_id) : []
    waiting = people.reject { |person| voter_ids.include?(person.id) }
    time_up = event.poll && !event.poll.open?

    if !voter_ids.include?(@participant&.id)
      set(:vote, "Your turn: vote for your favourite", "#{voter_ids.size} of #{people.size} have voted so far.", your_turn: true)
    elsif !@organiser
      set(:wait_for_plan, "Thanks, your vote is in",
          waiting.any? ? "Waiting for #{names(waiting)}." : "Everyone has voted. #{organiser_name} closes the vote.")
    elsif waiting.empty? || time_up
      set(:close_vote, waiting.empty? ? "Everyone has voted" : "Voting time is up",
          "Close the vote to turn the winner into the plan.", your_turn: true)
    else
      set(:wait_for_plan, "#{voter_ids.size} of #{people.size} have voted", "Waiting for #{names(waiting)}.", remind: true)
    end
  end

  def set(key, title, text, your_turn: false, remind: false)
    @key = key
    @title = title
    @text = text
    @your_turn = your_turn
    @remind = remind
  end

  def people
    @people ||= event.participants.joins(:member).merge(Member.regular).includes(:availabilities, member: :user).order(:id).to_a
  end

  # Days that have already passed don't help the group pick a date
  def shared_days?(person)
    person.present? && person.availabilities.any? { |day| day.available_on >= Date.current }
  end

  def organiser_name
    event.group.members.organiser.includes(:user).first&.user&.display_name || "The organiser"
  end

  # "Maya", "Maya and Leo", "Maya, Leo and 3 others"
  def names(waiting)
    list = waiting.map { |person| person.user.display_name }
    list = list.first(2) + ["#{list.size - 2} others"] if list.size > 3
    list.to_sentence(last_word_connector: " and ")
  end
end
