class Task
  attr_accessor :id, :title, :assignee, :status, :priority, :created_at

  PRIORITIES = %w[low medium high].freeze
  STATUSES   = %w[todo in_progress done].freeze

  def initialize(id:, title:, assignee: "unassigned", priority: "medium")
    @id         = id
    @title      = title
    @assignee   = assignee
    @priority   = priority
    @status     = "todo"
    @created_at = Time.now.strftime("%Y-%m-%d")
  end

  def done?
    @status == "done"
  end

  def to_h
    { id: @id, title: @title, assignee: @assignee,
      status: @status, priority: @priority, created_at: @created_at }
  end

  def self.from_h(h)
    t = new(id: h[:id] || h["id"],
            title: h[:title] || h["title"],
            assignee: h[:assignee] || h["assignee"],
            priority: h[:priority] || h["priority"])
    t.status     = h[:status] || h["status"]
    t.created_at = h[:created_at] || h["created_at"]
    t
  end

  def to_s
    status_icon = case @status
                  when "todo"        then "[ ]"
                  when "in_progress" then "[~]"
                  when "done"        then "[✓]"
                  end
    priority_color = case @priority
                     when "high"   then "\e[31m#{@priority}\e[0m"
                     when "medium" then "\e[33m#{@priority}\e[0m"
                     else               "\e[32m#{@priority}\e[0m"
                     end
    "##{@id} #{status_icon} #{@title} | #{@assignee} | #{priority_color}"
  end
end
