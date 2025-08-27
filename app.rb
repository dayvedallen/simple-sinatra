require "sinatra/base"

class MyApp < Sinatra::Base
  get "/" do
    "Hello, Sinatra!"
  end
end

# allow running with `ruby app.rb`
if $PROGRAM_NAME == __FILE__
  MyApp.run! port: 4567
end
