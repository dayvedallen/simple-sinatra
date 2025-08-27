# app.rb
require "sinatra/base"
require "json"

class MyApp < Sinatra::Base
  set :show_exceptions, false

  # simple in-memory question store (replace with DB for production)
  QUESTIONS = [
    { id: 1, category: "History", clue: "Who was the first president of the United States?", answer: "George Washington" },
    { id: 2, category: "Science", clue: "What planet is known as the Red Planet?", answer: "Mars" },
    { id: 3, category: "Geography", clue: "What is the largest ocean on Earth?", answer: "Pacific Ocean" }
  ].freeze

  helpers do
    def json(body); content_type :json; body.to_json; end
  end

  # GET /api/questions         -> list all questions (no answers)
  get "/api/questions" do
    json QUESTIONS.map { |q| q.slice(:id, :category, :clue) }
  end

  # GET /api/questions/:id     -> single question (no answer)
  get "/api/questions/:id" do
    q = QUESTIONS.find { |qq| qq[:id] == params[:id].to_i }
    halt 404, json({ error: "Not found" }) unless q
    json q.slice(:id, :category, :clue)
  end

  # POST /api/answer           -> check answer; expects JSON { question_id:, answer: "..." }
  post "/api/answer" do
    request.body.rewind
    payload = JSON.parse(request.body.read || "{}") rescue {}
    q = QUESTIONS.find { |qq| qq[:id] == payload["question_id"].to_i }
    halt 400, json({ error: "question_id required" }) unless q
    submitted = (payload["answer"] || "").strip
    correct = q[:answer].casecmp?(submitted)
    json({ question_id: q[:id], correct: correct, correct_answer: (correct ? nil : q[:answer]) })
  end

  # Serve a minimal static client at /
  get "/" do
    content_type :html
    File.read(File.join(settings.root, "public", "index.html"))
  end

  # error handlers
  not_found do
    json({ error: "Not found" })
  end

  error do
    json({ error: env["sinatra.error"].message })
  end

  # allow `ruby app.rb` to run the server
  run! if app_file == $PROGRAM_NAME
end
