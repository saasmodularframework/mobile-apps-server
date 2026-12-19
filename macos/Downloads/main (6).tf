provider "google" {
  project     = "qwiklabs-gcp-03-5dd56db20ae8"
  region      = "us-central1"
}

resource "google_storage_bucket" "test-bucket-for-state" {
  name                        = "qwiklabs-gcp-03-5dd56db20ae8"
  location                    = "US" 
  uniform_bucket_level_access = true
}

terraform {
  backend "local" {
    path = "terraform/state/terraform.tfstate"
  }
}