# --------------- #
# Provider Config #
# --------------- #

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.5.0"
    }
  }
  backend "s3" {}

  required_version = ">= 1.12.2"
}

provider "aws" {
  region = var.aws_region
}

# --------- #
# Variables #
# --------- #

variable "aws_region" {
  description = "The AWS region to deploy resources"
  default     = "us-east-2"
}

# ------ #
# Locals #
# ------ #

locals {
  site         = "ironwoodpsychology"
  domain       = "${local.site}.com"
  s3_origin_id = "${local.domain}.s3.${var.aws_region}.amazonaws.com-mdhd7q763cs"
}

# --------- #
# Resources #
# --------- #

resource "aws_s3_bucket" "site" {
  bucket = local.domain
}

resource "aws_s3_bucket" "redirect" {
  bucket = "www.${local.domain}"
}

resource "aws_s3_bucket" "storage" {
  bucket = "${local.site}-storage"
}

resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "${local.domain}.s3.${var.aws_region}.amazonaws.com"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
  description                       = ""
}

data "aws_cloudfront_cache_policy" "cache_optimized" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_distribution" "site" {
  origin {
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
    origin_id                = local.s3_origin_id
  }

  custom_error_response {
    error_code            = 404
    response_page_path    = "/404.html"
    response_code         = "404"
    error_caching_min_ttl = 10
  }

  enabled             = true
  is_ipv6_enabled     = false
  comment             = "Used for HTTPS routing to S3"
  default_root_object = "index.html"

  aliases = [
    local.domain,
  ]

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = local.s3_origin_id
    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 0
    max_ttl                = 0
    compress               = true
    cache_policy_id        = data.aws_cloudfront_cache_policy.cache_optimized.id
  }

  price_class = "PriceClass_All"

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn            = aws_acm_certificate.site.arn
    cloudfront_default_certificate = false
    ssl_support_method             = "sni-only"
    minimum_protocol_version       = "TLSv1.2_2021"
  }

  tags = {
    Name = "ironwoodpsychology.com"
  }
  tags_all = {
    Name = "ironwoodpsychology.com"
  }
}

resource "aws_acm_certificate" "site" {
  domain_name       = local.domain
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
  }
}
