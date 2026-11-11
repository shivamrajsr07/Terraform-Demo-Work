output "bucket_name" {
  value = google_storage_bucket.demo.name
}

output "bucket_url" {
  value = google_storage_bucket.demo.url
}