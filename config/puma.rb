threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads threads_count, threads_count

# Remova a linha 'port' que estava aqui no topo

plugin :tmp_restart

# No Rails 8, se o worker está em um serviço separado,
# não precisamos do plugin :solid_queue aqui dentro do Puma.
# plugin :solid_queue if ENV["SOLID_QUEUE_IN_PUMA"]

pidfile ENV["PIDFILE"] if ENV["PIDFILE"]

if ENV["RAILS_ENV"] == "production"
  # Em produção, usamos apenas o Socket
  bind "unix://#{File.expand_path('../tmp/sockets/puma.sock', __dir__)}"
else
  # Em desenvolvimento, usamos a porta 3000
  port ENV.fetch("PORT", 3000)
end
