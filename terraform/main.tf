resource "google_storage_bucket" "site" {
  name                        = var.bucket_name
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true

  website {
    main_page_suffix = "index.html"
    not_found_page   = "index.html"
  }
}

resource "google_storage_bucket_iam_member" "public_read" {
  bucket = google_storage_bucket.site.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

locals {
  build_dir = "${path.module}/../rdicidr/build"

  content_types = {
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    json = "application/json"
    map  = "application/json"
    txt  = "text/plain"
    ico  = "image/x-icon"
    png  = "image/png"
    jpg  = "image/jpeg"
    svg  = "image/svg+xml"
  }
}

resource "google_storage_bucket_object" "files" {
  for_each = fileset(local.build_dir, "**")

  name         = each.value
  bucket       = google_storage_bucket.site.name
  source       = "${local.build_dir}/${each.value}"
  content_type = lookup(local.content_types, reverse(split(".", each.value))[0], "application/octet-stream")
}
