variable "stage" {
  description = "Name of the stage: test or prod."
  type        = string
}

variable "app_copies" {
  description = "How many copies of the API run at the same time (session 8 exercise)."
  type        = number
  default     = 2
}

variable "vpc_cidr" {
  description = "Address range of the stage's private network."
  type        = string
}

variable "can_push_image" {
  description = "Whether this stage's deploy role may push images to the shared registry. Only test builds images; prod ships the image test has already tried."
  type        = bool
  default     = false
}

variable "drill_missing_permission" {
  description = "Failure drill (session 9): take the image push permission away, so the next deploy turns red."
  type        = bool
  default     = false
}

variable "ecr_repository" {
  description = "Name of the shared image registry created by the bootstrap."
  type        = string
  default     = "todo-api"
}

variable "initial_image_tag" {
  description = "Image tag for the very first task definition. The pipeline replaces it on every deploy."
  type        = string
  default     = "first-deploy-pending"
}
