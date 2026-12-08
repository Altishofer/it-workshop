variable "region" {
  description = "AWS region for everything except the CloudFront firewall."
  type        = string
  default     = "eu-central-1"
}

variable "github_repo" {
  description = "The course repository as OWNER/REPO. Only its test and prod environments may deploy."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repo))
    error_message = "Use the form OWNER/REPO, without wildcards."
  }
}

variable "budget_email" {
  description = "Who receives the cost alert."
  type        = string
}

variable "budget_limit_usd" {
  description = "Monthly cost limit for the alert, in US dollars."
  type        = number
  default     = 150
}
