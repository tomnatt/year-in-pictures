require 'mina/bundler'
require 'mina/rails'
require 'mina/git'

set :user, ENV.fetch('HOSTING_USER')
set :deploy_to, ENV.fetch('YEARINPICTURES_HOSTING_DIR')
set :domain, ENV.fetch('DEPLOY_TARGET')
set :repository, 'git@github.com:tomnatt/year-in-pictures.git'
set :branch, 'main'

task :setup do
  command 'echo "-----> Create shared paths"'
  shared_directories = fetch(:shared_dirs, []).map do |file|
    # this is a path if no extension
    # otherwise, we need to lose the filename
    path = "#{fetch(:current_path)}/#{file}"
    if File.extname(path).empty?
      path
    else
      File.dirname(path)
    end
  end.uniq

  shared_directories.map do |dir|
    command echo_cmd "mkdir -p #{dir}"
    command echo_cmd "chmod g+rx,u+rwx #{dir}"
  end
end

desc 'Deploys the current version to the server.'
task :deploy do
  deploy do
    invoke :'git:clone'
    invoke :'deploy:link_shared_paths'
    # invoke :'bundle:install'
    command 'bundle config set --local deployment true'
    command 'bundle install'
    # cleanup
    invoke :'deploy:cleanup'
  end

  # build
  invoke :jekyll
end

desc 'Rebuild site'
task :jekyll do
  command "cd #{fetch(:deploy_to)}/current"
  command 'bundle exec rake'
end
