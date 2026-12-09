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

    get '/' do
        redirect('/todos')
    end

    get '/todos' do
        @todos = db.execute('SELECT todos.*, categories.name AS category_name 
                            FROM todos INNER JOIN categories ON category_id = categories.id')
        @categories = db.execute('SELECT * FROM categories')

        ap (@todos)
        erb(:'todos/index')
    end

    get '/todos/new' do
        @categories = db.execute('SELECT * FROM categories')
        erb(:'todos/new')
    end

    get '/todos/:id/edit' do |id|
        @todo = db.execute('SELECT * FROM todos WHERE id=?', id).first
        @categories = db.execute('SELECT * FROM categories')
        erb(:'todos/edit')
    end

    get '/todos/:id' do |id|
        @todo = db.execute('SELECT * FROM todos WHERE id=?', id).first
        erb(:'todos/show')
    end

    post '/todos' do
        t_name = params["todo_name"]
        t_desc = params["todo_description"]
        t_category_id = params["todo_category_id"]

        db.execute("INSERT INTO todos (name, description, status, category_id) VALUES (?, ?, 0, ?)", [t_name, t_desc, t_category_id])

        redirect('/todos')
    end

    post '/todos/:id/update' do |id|
        name = params["todo_name"]
        description = params["todo_description"]
        category_id = params["todo_category_id"]
        
        db.execute("UPDATE todos SET name=?, description=?, category_id=? WHERE id =?", [name, description, category_id, id])

        redirect('/todos')
    end

    post '/todos/:id/status' do |id|
        current_status = db.execute("SELECT status FROM todos WHERE id=?", id).first["status"]
        new_status = 0
        if current_status == 0
            new_status = 1
        end

        db.execute("UPDATE todos SET status=? WHERE id =?", [new_status, id])
        redirect("/todos")
    end

    post '/todos/:id/delete' do |id|
        db.execute('DELETE FROM todos WHERE id=?', id)
        redirect("/todos")
    end
    
    # ------- Category --------

    get '/categories' do
        @categories = db.execute('SELECT * FROM categories')
        erb(:"categories/index")
    end

    get '/categories/:id/edit' do |id|
        @category = db.execute('SELECT * FROM categories WHERE id=?', id).first
        erb(:"categories/edit")
    end

    post '/categories' do
        c_name = params["category_name"]

        db.execute("INSERT INTO categories (name) VALUES (?)", [c_name])

        redirect('/categories')
    end

    post '/categories/:id/update' do |id|
        c_name = params["category_name"]
        db.execute('UPDATE categories SET name=? WHERE id=?', [c_name, id])
        redirect("/categories")
    end

    post '/categories/:id/delete' do |id|
        db.execute('DELETE FROM categories WHERE id=?', id)
        redirect("/categories")
    end

    
end
