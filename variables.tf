
variable "REGION" {
  default = "us-east -1"

}
variable "tags" {
  description = "tags for all resouces"
  default = {
    Environment = "dev"
    Project     = "resume-portal"

  }
}