// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"

import AlertController from "controllers/alert_controller"
application.register("alert", AlertController)

import DropdownController from "controllers/dropdown_controller"
application.register("dropdown", DropdownController)

import RegistrationController from "controllers/registration_controller"
application.register("registration", RegistrationController)

import MobileMenuController from "controllers/mobile_menu_controller"
application.register("mobile-menu", MobileMenuController)
