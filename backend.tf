terraform {
  backend "s3" {
    bucket         = "terraformpractice-sk"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    use_lockfile = true
    encrypt  = false
  }
}
