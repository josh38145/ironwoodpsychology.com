# GitHub Actions S3 Deployment Setup

This repository includes a GitHub Actions workflow that automatically lints and deploys the contents of the `src` folder to an S3 bucket.

## Workflow Overview

### On Pull Requests:
- **Lint HTML files** - Checks HTML syntax and structure using HTMLHint
- **Spell check** - Validates spelling in HTML and Markdown files using CSpell

### On Push to Main:
- **Lint HTML files** - Same linting as PRs
- **Spell check** - Same spell checking as PRs
- **Deploy to S3** - Syncs files to S3 bucket
- **Invalidate CloudFront** - Clears CDN cache (optional)

## Linting Configuration

### HTMLHint (`.htmlhintrc`)
Checks for:
- Proper HTML structure and syntax
- Required attributes (alt tags, titles)
- Lowercase tag and attribute names
- Unique IDs and proper nesting

### CSpell (`cspell.json`)
- Validates spelling in HTML and Markdown files
- Includes custom dictionary for psychology/medical terms
- Configurable word lists for domain-specific terminology

## Required GitHub Secrets

You need to add the following secrets to your GitHub repository:

### Navigate to: Repository Settings → Secrets and variables → Actions → New repository secret

1. **AWS_ACCESS_KEY_ID** - Your AWS access key ID
2. **AWS_SECRET_ACCESS_KEY** - Your AWS secret access key
3. **S3_BUCKET_NAME** - The name of your S3 bucket (e.g., `ironwoodpsychology.com`)
4. **CLOUDFRONT_DISTRIBUTION_ID** (Optional) - If you're using CloudFront for CDN

## AWS Setup Instructions

### 1. Create an S3 Bucket
```bash
# Create bucket (replace with your domain name)
aws s3 mb s3://ironwoodpsychology.com

# Enable static website hosting
aws s3 website s3://ironwoodpsychology.com --index-document index.html --error-document error.html
```

### 2. Create IAM User for GitHub Actions
Create an IAM user with the following policy:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "s3:PutObject",
                "s3:PutObjectAcl",
                "s3:GetObject",
                "s3:DeleteObject",
                "s3:ListBucket"
            ],
            "Resource": [
                "arn:aws:s3:::YOUR-BUCKET-NAME",
                "arn:aws:s3:::YOUR-BUCKET-NAME/*"
            ]
        },
        {
            "Effect": "Allow",
            "Action": [
                "cloudfront:CreateInvalidation"
            ],
            "Resource": "*"
        }
    ]
}
```

### 3. Configure S3 Bucket for Static Website Hosting

Set the bucket policy for public read access:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::YOUR-BUCKET-NAME/*"
        }
    ]
}
```

### 4. Optional: CloudFront Setup
For better performance and HTTPS, set up CloudFront:

1. Create a CloudFront distribution
2. Set the origin to your S3 bucket website endpoint
3. Configure custom domain if needed
4. Add the distribution ID to GitHub secrets

## Workflow Details

The GitHub Actions workflow:
- Triggers on push to `main` branch
- Syncs all files from `src/` folder to S3
- Uses `--delete` flag to remove files not in source
- Optionally invalidates CloudFront cache
- Runs on Ubuntu latest with AWS CLI

## Manual Deployment

You can also deploy manually using AWS CLI:

```bash
# Sync files to S3
aws s3 sync src/ s3://your-bucket-name --delete

# Invalidate CloudFront (if using)
aws cloudfront create-invalidation --distribution-id YOUR-DISTRIBUTION-ID --paths "/*"
```

## File Structure
```
.
├── .github/
│   └── workflows/
│       └── deploy.yml
├── src/
│   ├── index.html
│   └── images/
│       └── logo.png
└── README.md
```
