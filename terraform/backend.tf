terraform {
  backend "s3" {
    bucket = "YOUR_TERRAFORM_STATE_BUCKET"
    key    = "nimbuscarts/terraform.tfstate"
    region = "ap-southeast-2"
  }
}
