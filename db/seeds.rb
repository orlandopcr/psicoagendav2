# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

puts "🌱 Seeding PsicoAgenda..."

# Organization
org = Organization.find_or_create_by!(name: "Centro Psicológico Bienestar") do |o|
  o.description = "Centro de atención psicológica integral"
  o.email = "contacto@bienestar.cl"
  o.phone = "+56 2 2345 6789"
  o.city = "Santiago"
  o.country = "Chile"
  o.primary_color = "#6366f1"
  o.secondary_color = "#8b5cf6"
end
puts "  ✅ Organización: #{org.name}"

# Admin
admin = User.find_or_initialize_by(email: "admin@psicoagenda.cl")
admin.assign_attributes(
  first_name: "Admin",
  last_name: "Sistema",
  password: "password123",
  password_confirmation: "password123",
  role: :admin,
  organization: org,
  confirmed_at: Time.current
)
admin.save!
puts "  ✅ Admin: #{admin.email}"

# Ensure admin user is approved
admin = User.find_by(email: "admin@psicoagenda.cl") || User.find_by(role: :admin)
admin&.update!(approved: true, approved_at: Time.current)

# Professional
pro = User.find_or_initialize_by(email: "psicologa@psicoagenda.cl")
pro.assign_attributes(
  first_name: "María",
  last_name: "González",
  phone: "+56 9 8765 4321",
  password: "password123",
  password_confirmation: "password123",
  role: :professional,
  organization: org,
  confirmed_at: Time.current
)
pro.save!
puts "  ✅ Profesional: #{pro.full_name}"

# Services
[
  { name: "Consulta Individual", description: "Sesión de psicoterapia individual", duration_minutes: 60, price: 45000, color: "#6366f1" },
  { name: "Terapia de Pareja", description: "Sesión para parejas", duration_minutes: 90, price: 60000, color: "#8b5cf6" },
  { name: "Evaluación Psicológica", description: "Evaluación diagnóstica completa", duration_minutes: 120, price: 80000, color: "#06b6d4" },
  { name: "Sesión Online", description: "Consulta por videollamada", duration_minutes: 50, price: 35000, color: "#10b981", online: true, meeting_url: "https://meet.google.com/abc-defg-hij" }
].each do |attrs|
  service = pro.services.find_or_create_by!(name: attrs[:name]) do |s|
    s.organization = org
    s.assign_attributes(attrs.except(:name))
    s.currency = "CLP"
    s.active = true
  end
  puts "    📋 Servicio: #{service.name}"
end

# Availabilities (Mon-Fri)
(1..5).each do |day|
  pro.availabilities.find_or_create_by!(day_of_week: day, start_time: "09:00", end_time: "13:00")
  pro.availabilities.find_or_create_by!(day_of_week: day, start_time: "15:00", end_time: "19:00")
end
puts "  ✅ Horarios configurados (Lun-Vie 09:00-13:00, 15:00-19:00)"

# Patient
patient = User.find_or_initialize_by(email: "paciente@demo.cl")
patient.assign_attributes(
  first_name: "Juan",
  last_name: "Pérez",
  phone: "+56 9 1234 5678",
  password: "password123",
  password_confirmation: "password123",
  role: :patient,
  confirmed_at: Time.current
)
patient.save!
puts "  ✅ Paciente: #{patient.full_name}"

# Sample appointments
service = pro.services.first
[
  { offset: 1, status: :confirmed },
  { offset: 3, status: :pending },
  { offset: 7, status: :confirmed }
].each do |apt_data|
  date = Date.current + apt_data[:offset].days
  # Skip weekends
  date += 1.day while date.saturday? || date.sunday?
  start_at = date.in_time_zone("America/Santiago").change(hour: 10, min: 0)

  apt = Appointment.find_or_create_by!(
    professional: pro,
    patient: patient,
    service: service,
    start_at: start_at
  ) do |a|
    a.organization = org
    a.end_at = start_at + service.duration_minutes.minutes
    a.status = apt_data[:status]
    a.patient_notes = "Sesión de seguimiento"
  end
  puts "    📅 Cita: #{apt.start_at.strftime('%d/%m %H:%M')} - #{apt.status}"
end

puts ""
puts "🎉 Seed completado!"
puts ""
puts "  Credenciales de acceso:"
puts "  ─────────────────────────────"
puts "  Admin:        admin@psicoagenda.cl / password123"
puts "  Profesional:  psicologa@psicoagenda.cl / password123"
puts "  Paciente:     paciente@demo.cl / password123"
puts ""
