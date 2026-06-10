class Idea
  attr_accessor :id, :title, :description, :author, :votes, :created_at

  def initialize(id:, title:, description: "", author: "anonymous")
    @id          = id
    @title       = title
    @description = description
    @author      = author
    @votes       = 0
    @created_at  = Time.now.strftime("%Y-%m-%d")
  end

  def upvote
    @votes += 1
  end

  def to_h
    { id: @id, title: @title, description: @description,
      author: @author, votes: @votes, created_at: @created_at }
  end

  def self.from_h(h)
    i = new(id: h[:id] || h["id"],
            title: h[:title] || h["title"],
            description: h[:description] || h["description"],
            author: h[:author] || h["author"])
    i.votes      = h[:votes] || h["votes"] || 0
    i.created_at = h[:created_at] || h["created_at"]
    i
  end

  def to_s
    "\e[36m##{@id}\e[0m #{@title} ⬆ #{@votes} | by #{@author}\n     #{@description}"
  end
end
