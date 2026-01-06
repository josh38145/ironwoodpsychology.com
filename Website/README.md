# Ironwood Psychology Website

Repository holding source code for ironwoodpsychology.com - a professional psychology practice website built with modern web technologies.

## 🏗️ Architecture Overview

This is a **static website** built with clean, semantic HTML and styled with **Tailwind CSS**. The architecture prioritizes simplicity, performance, and maintainability.

### Technology Stack
- **Frontend**: Semantic HTML5 + Tailwind CSS
- **Fonts**: Inter (Google Fonts)
- **Deployment**: AWS S3 + CloudFront (optional)
- **CI/CD**: GitHub Actions
- **Quality Assurance**: HTMLHint + CSpell

### Design Philosophy
- **Mobile-first responsive design**
- **Accessibility-focused** (semantic HTML, alt tags, proper headings)
- **Performance-optimized** (minimal dependencies, CDN delivery)
- **SEO-friendly** (proper meta tags, structured content)

## 📁 Project Structure

```
ironwoodpsychology.com/
├── .github/
│   └── workflows/
│       └── deploy.yml           # CI/CD pipeline
├── src/                         # Source files (deployed to S3)
│   ├── index.html              # Main website file
│   └── images/
│       └── logo.png            # Brand assets
├── .htmlhintrc                 # HTML linting configuration
├── cspell.json                 # Spell checking dictionary
├── .gitignore                  # Git ignore rules
├── DEPLOYMENT.md               # Deployment instructions
└── README.md                   # This file
```

## 🎯 Content Architecture

The website follows a conversion-focused structure:

### 1. **Hero Section**
- Brand logo and visual identity
- Clear value proposition

### 2. **Problem Identification**
- Addresses visitor pain points (Stressed, Overwhelmed, Triggered)
- Color-coded emotional states for visual impact

### 3. **Solution Provider**
- Dr. Josh Harrison introduction
- Credentials and approach

### 4. **Methodology**
- Therapeutic approaches (ACT, CBT, DBT, Hypnosis)
- Process explanation

### 5. **Services & Pricing**
- Clear service offerings
- Transparent pricing structure
- Payment options

### 6. **Contact/Conversion**
- Multiple contact methods
- Call-to-action optimization

## 🚀 Development Workflow

### Local Development
```bash
# Install dependencies
npm install

# Initialize Tailwind (only needed once)
npm run init:tailwind

# Build CSS for development (with watch mode)
npm run build:css

# In another terminal, run validation and start live server
npm run dev

# Or run all validation checks
npm run validate
```

### Production Build
```bash
# Build minified CSS for production
npm run build:css-prod

# Then deploy as usual
```

### Manual Testing
```bash
# Simply open the HTML file in a browser
open src/index.html
```

### Quality Assurance
- **HTML Validation**: HTMLHint checks syntax and structure
- **Spell Checking**: CSpell validates content
- **Accessibility**: Semantic HTML and proper ARIA attributes

### Deployment Pipeline
1. **Pull Request**: Triggers linting and spell checking
2. **Merge to Main**: Deploys to S3 after passing all checks
3. **CloudFront**: Optional CDN cache invalidation

## 🔧 Key Features

### Performance
- **Lightweight**: No JavaScript frameworks or heavy dependencies
- **Fast Loading**: Minimal CSS via Tailwind CDN
- **Optimized Images**: Proper sizing and compression

### SEO & Accessibility
- **Semantic HTML**: Proper heading hierarchy and structure
- **Meta Tags**: Complete Open Graph and Twitter Card support
- **Alt Text**: All images have descriptive alt attributes
- **Mobile-First**: Responsive design for all devices

### Maintainability
- **Component-based Sections**: Each page section is clearly defined
- **Consistent Styling**: Tailwind utility classes for design system
- **Quality Gates**: Automated linting prevents errors

## 🛠️ Configuration Files

- **`.htmlhintrc`**: HTML linting rules for syntax validation
- **`cspell.json`**: Custom dictionary for psychology/medical terminology
- **`.gitignore`**: Excludes OS files and development artifacts
- **`deploy.yml`**: GitHub Actions workflow for CI/CD

## 📊 Analytics & Monitoring

The site is designed to be easily integrated with:
- Google Analytics
- Google Search Console
- Performance monitoring tools
- A/B testing platforms

## 🔮 Future Enhancements

Potential architectural improvements:
- **Build Process**: Add Vite or similar for asset optimization
- **CMS Integration**: Headless CMS for content management
- **Progressive Enhancement**: Add JavaScript for enhanced interactions
- **Performance Monitoring**: Real User Monitoring (RUM) integration
