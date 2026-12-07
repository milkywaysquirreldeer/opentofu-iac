terraform {
  backend "s3" {
    bucket       = "97c0da3d-tfstate"
    key          = "backend/terraform.tfstate"
    region       = "us-west-2"
    use_lockfile = true
  }
}
