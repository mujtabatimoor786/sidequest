class GroupsController < ApplicationController
  def index
    @groups = current_user.groups.includes(:events, members: :user).order(:name)
    events = Event.where(group: @groups).includes(:group, :poll).order(created_at: :desc).limit(6)
    # Events that need this person come first
    @steps = events.map { |event| NextStep.for_user(event, current_user) }.partition(&:your_turn?).flatten
  end

  def show
    @group = current_user.groups.find(params[:id])
    @events = @group.events.order(created_at: :desc)
    @members = @group.members.includes(:user).order(role: :desc, created_at: :asc)
  end

  def new
    @group = Group.new
  end

  def create
    @group = Group.new(group_params)
    if @group.save
      @group.members.create!(user: current_user, role: :organiser)
      redirect_to @group, notice: "Group created! Share the invite link with your friends."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def group_params
    params.require(:group).permit(:name)
  end
end
