class Todos
  def self.db()
    return @db if @db

    @db = SQLite3::Database.new(DB_PATH)
    @db.results_as_hash = true

    return @db
  end

  def self.all
    db.execute("SELECT * FROM todos")
  end

  def self.find(id)
    db.execute("SELECT * FROM todos WHERE id=?", id).first
  end

  def self.add(name, description, completed)
    db.execute("INSERT INTO todos(name, description, completed) VALUES ('#{name}', '#{description}', '#{completed}')");
  end

  def self.delete(id)
    db.execute("DELETE FROM todos WHERE id=?", id)
  end

  def self.updateCheckbox(id, completed)
    db.execute("UPDATE todos SET completed = ? WHERE id = ?", [completed, id.to_i])
  end

  def self.update(id, name, desc, completed)
    db.execute("UPDATE todos SET name='#{name}', description='#{desc}', completed='#{completed}' WHERE id=#{id}")
  end


end