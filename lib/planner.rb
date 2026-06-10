require "json"
require_relative "task"
require_relative "idea"

class Planner
  DATA_FILE = File.expand_path("~/.firm_planner.json")

  def initialize
    @tasks = []
    @ideas = []
    @members = []
    load_data
  end

  # ── Tasks ──────────────────────────────────────────────────────────────────

  def add_task(title:, assignee: "unassigned", priority: "medium")
    task = Task.new(id: next_task_id, title: title,
                    assignee: assignee, priority: priority)
    @tasks << task
    save_data
    task
  end

  def update_task_status(id, status)
    task = find_task(id)
    return nil unless task
    task.status = status
    save_data
    task
  end

  def delete_task(id)
    task = find_task(id)
    return nil unless task
    @tasks.delete(task)
    save_data
    task
  end

  def tasks(filter: nil)
    return @tasks if filter.nil?
    @tasks.select { |t| t.status == filter || t.assignee == filter || t.priority == filter }
  end

  def find_task(id)
    @tasks.find { |t| t.id == id.to_i }
  end

  # ── Ideas ──────────────────────────────────────────────────────────────────

  def add_idea(title:, description: "", author: "anonymous")
    idea = Idea.new(id: next_idea_id, title: title,
                    description: description, author: author)
    @ideas << idea
    save_data
    idea
  end

  def upvote_idea(id)
    idea = find_idea(id)
    return nil unless idea
    idea.upvote
    save_data
    idea
  end

  def delete_idea(id)
    idea = find_idea(id)
    return nil unless idea
    @ideas.delete(idea)
    save_data
    idea
  end

  def ideas
    @ideas.sort_by { |i| -i.votes }
  end

  def find_idea(id)
    @ideas.find { |i| i.id == id.to_i }
  end

  # ── Members ────────────────────────────────────────────────────────────────

  def add_member(name)
    return false if @members.include?(name)
    @members << name
    save_data
    true
  end

  def members
    @members
  end

  # ── Stats ──────────────────────────────────────────────────────────────────

  def stats
    total  = @tasks.size
    done   = @tasks.count(&:done?)
    todo   = @tasks.count { |t| t.status == "todo" }
    active = @tasks.count { |t| t.status == "in_progress" }
    { total: total, done: done, todo: todo, active: active,
      ideas: @ideas.size, members: @members.size }
  end

  # ── Persistence ────────────────────────────────────────────────────────────

  private

  def next_task_id
    @tasks.empty? ? 1 : @tasks.map(&:id).max + 1
  end

  def next_idea_id
    @ideas.empty? ? 1 : @ideas.map(&:id).max + 1
  end

  def save_data
    data = {
      tasks:   @tasks.map(&:to_h),
      ideas:   @ideas.map(&:to_h),
      members: @members
    }
    File.write(DATA_FILE, JSON.pretty_generate(data))
  end

  def load_data
    return unless File.exist?(DATA_FILE)
    data     = JSON.parse(File.read(DATA_FILE), symbolize_names: true)
    @tasks   = (data[:tasks]   || []).map { |h| Task.from_h(h) }
    @ideas   = (data[:ideas]   || []).map { |h| Idea.from_h(h) }
    @members = data[:members] || []
  rescue JSON::ParserError
    @tasks = []; @ideas = []; @members = []
  end
end
