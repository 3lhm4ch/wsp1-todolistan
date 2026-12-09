require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/todos' do     
        @todos = db.execute("SELECT todos.*, categories.name AS category_name 
        FROM todos 
        INNER JOIN categories 
        ON categories_id = categories.id")
        @categories = db.execute("SELECT * FROM categories")
        erb(:'todos/index')
    end

    get '/todos/new' do
        @categories = db.execute("SELECT * FROM categories")
        erb(:'todos/new')
    end
 
    get '/todos/:id/edit' do |id|
        @todo = db.execute("SELECT * FROM todos WHERE id=?", id).first
        erb(:'todos/edit')
    end

    get "/fruits/categories/:id" do |id|
      @todos = db.execute("SELECT * FROM todos WHERE categories_id=?", id)
      @categories = db.execute("SELECT * FROM categories")
      @cat_id = id
      erb(:"todos/index")
    end

    # :den här måste vara sist för att :id kan vara vad som helst
    get '/todos/:id' do |id|
        @todo = db.execute("SELECT * FROM todos WHERE id=?", id).first
        erb(:'todos/show')
    end

    post '/todos' do
        db.execute("INSERT INTO todos(name, description, completed, categories_id) VALUES ('#{params["name"]}', '#{params["desc"]}', 0, '#{params["categories_id"]}')")
        redirect("/todos")
    end

    post "/categories" do
      redirect("/fruits/categories/#{params["categories"]}")
    end 

    post '/todos/:id/delete' do |id|
        db.execute("DELETE FROM todos WHERE id=?", id)
        redirect("/todos")
    end

    post '/todos/:id/toggle' do |id|
        completed = params["completed"]
        db.execute("UPDATE todos SET completed = ? WHERE id = ?", [completed, id.to_i])
        redirect("/todos")
    end

    post '/todos/edit' do
        ap params
        db.execute("UPDATE todos SET name='#{params["name"]}', description='#{params["desc"]}', completed='#{params["completed"]}' WHERE id=#{params["id"]}")
        redirect("/todos/#{params["id"]}")
    end
end