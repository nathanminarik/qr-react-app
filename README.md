A QR Code Generator - Web Stack

A flexible Python utility for generating QR codes for websites and contact information. Create professional QR codes with support for both interactive and command-line interfaces.

## Architecture

```
┌─────────────────┐
│  React Frontend │ (port 3000)
│  /web           │
└────────┬────────┘
         │
         │ HTTP requests
         │
┌────────▼────────┐
│  Flask API      │ (port 5000)
│  /api           │
└────────┬────────┘
         │
         │ HTTP requests
         │
┌────────▼──────────────────┐
│  Email Microservice        │ (port 5001)
│  /microservices/email-service│
└────────────────────────────┘
```

## Setup & Installation

### Prerequisites

- Node.js 16+ (for React frontend)
- Python 3.7+ (for backend services)
- npm or yarn

### 1. Frontend Setup

```bash
cd web
npm install
npm start
```

The React app will open at `http://localhost:3000`

### Quick local start (minimal)

If you want to run the whole stack locally with the least amount of setup (recommended for development/testing):

1. Copy example env files and edit SMTP credentials (only required if you want email delivery):

```bash
cp .env.example .env
cp microservices/email-service/.env.example microservices/email-service/.env
# Edit microservices/email-service/.env and set SENDER_EMAIL and SENDER_PASSWORD
```

2. Install dependencies and start everything with the helper script:

```bash
make install     # install frontend + backend deps
make env-setup   # create .env files if missing
./start-all.sh   # starts email, api, and frontend
```

3. Open the frontend at `http://localhost:3000` and test QR code generation.

Notes:

- If you do not configure SMTP credentials, QR codes will still be generated locally but email sending will fail (check `/tmp/email-service.log`).
- Alternatively use `docker-compose up --build` after setting `.env` values for an isolated environment.

### 2. API Backend Setup

```bash
cd api
pip install -r requirements.txt
python app.py
```

API will run at `http://localhost:5000`

### 3. Email Microservice Setup

```bash
cd microservices/email-service
pip install -r requirements.txt

# Set environment variables
export SENDER_EMAIL="your-email@gmail.com"
export SENDER_PASSWORD="your-app-password"
export SMTP_SERVER="smtp.gmail.com"
export SMTP_PORT=587

python app.py
```

Email service will run at `http://localhost:5001`

## Configuration

### Email Service

For Gmail:

1. Enable 2-factor authentication on your Gmail account
2. Generate an App Password: https://myaccount.google.com/apppasswords
3. Set environment variables:
   ```bash
   export SENDER_EMAIL="your-email@gmail.com"
   export SENDER_PASSWORD="your-app-password"
   ```

For other email providers, update `SMTP_SERVER` and `SMTP_PORT` accordingly.

## Features

### Frontend (React)

- **Intuitive UI** - Two tabbed forms for website and contact QR codes
- **Website QR Code** - Simple URL input with optional email
- **Contact QR Code** - Complete contact information with vCard support
- **Real-time Validation** - Client-side validation before submission
- **Loading States** - Visual feedback during processing
- **Error Handling** - Clear error messages
- **Email Integration** - Option to email generated QR codes

### Backend API

**Endpoints:**

- `POST /api/qrcode/website` - Generate website QR code

  ```json
  {
    "url": "https://example.com",
    "email": "user@example.com" (optional)
  }
  ```

- `POST /api/qrcode/contact` - Generate contact QR code

  ```json
  {
    "name": "John Doe",
    "phone": "555-123-4567",
    "email": "john@example.com",
    "website": "https://example.com" (optional),
    "send_email": true (optional)
  }
  ```

- `GET /api/qrcode/download/<filename>` - Download QR code image

- `GET /api/health` - Health check

### Email Microservice

**Endpoints:**

- `POST /send-qrcode` - Send QR code via email
  - Expects multipart form data with QR code file
  - Sends personalized emails based on QR type

- `GET /health` - Health check

## File Structure

```
web/
├── package.json          # React dependencies
├── public/
│   └── index.html        # HTML entry point
└── src/
    ├── index.js          # React entry point
    ├── index.css         # Global styles
    ├── App.js            # Main app component
    ├── App.css           # App styles
    └── components/
        ├── WebsiteForm.js     # Website QR form
        ├── ContactForm.js     # Contact QR form
        └── Forms.css          # Form styles

api/
├── requirements.txt      # Python dependencies
├── app.py               # Flask API server
└── uploads/             # Generated QR codes

microservices/email-service/
├── requirements.txt     # Python dependencies
└── app.py              # Email service server
```

## Development

### Frontend Development

```bash
cd web
npm start          # Start dev server with hot reload
npm build          # Build for production
npm test           # Run tests
```

### Backend Development

```bash
cd api
python app.py      # Run with debug mode

# Or with environment variables
export FLASK_ENV=development
export FLASK_DEBUG=1
python app.py
```

### Testing

Frontend:

```bash
cd web
npm test
```

Backend:

```bash
cd api
pytest test_app.py
```

## API Examples

### Generate Website QR Code

```bash
curl -X POST http://localhost:5000/api/qrcode/website \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://www.example.com",
    "email": "user@example.com"
  }'
```

### Generate Contact QR Code

```bash
curl -X POST http://localhost:5000/api/qrcode/contact \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alice Johnson",
    "phone": "555-123-4567",
    "email": "alice@example.com",
    "website": "https://www.example.com",
    "send_email": true
  }'
```

## Deployment

### Frontend (React)

```bash
cd web
npm build
# Deploy the `build/` folder to:
# - Vercel, Netlify, GitHub Pages
# - S3 + CloudFront
# - Docker container
```

### Backend (Flask)

```bash
# Production server (gunicorn)
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 app:app

# Or using Docker
docker build -t qrcode-api .
docker run -p 5000:5000 qrcode-api
```

### Email Microservice

```bash
# Production server (gunicorn)
pip install gunicorn
gunicorn -w 2 -b 0.0.0.0:5001 app:app
```

## Troubleshooting

### CORS Issues

If frontend can't reach API:

- Ensure API is running on port 5000
- Check that `CORS(app)` is enabled in `api/app.py`
- Verify firewall settings

### Email Not Sending

- Check environment variables are set correctly
- Verify SMTP credentials
- Check email service is running on port 5001
- Review application logs for errors

### QR Code Not Generating

- Ensure main `generator.py` is in parent directory
- Check `uploads/` directory has write permissions
- Verify API is running and health check passes

## Future Enhancements

- [ ] Batch QR code generation
- [ ] QR code customization (colors, logos)
- [ ] Download history/analytics
- [ ] User authentication
- [ ] Admin dashboard
- [ ] API rate limiting
- [ ] Database integration
- [ ] Mobile app version

## License

Same as parent project

## Support

For issues or questions, check the main [README.md](../README.md) or open an issue on GitHub.

````

## Features

- 🌐 **Website QR Codes**: Generate QR codes that link to any URL
- 📱 **Contact QR Codes**: Create vCard QR codes with contact information (name, phone, email, website)
- 🎯 **Flexible Input**: Interactive mode or command-line arguments
- ⏰ **Auto-timestamped Files**: QR codes automatically save with timestamps or custom names
- ✅ **Well-Tested**: Comprehensive unit test suite included

## TL;DR

The fastest way to generate a QR code:

```bash
# Generate a website QR code
python generator.py --type website --url "https://www.example.com"

# Generate a contact QR code
python generator.py --type contact --name "Alice Johnson" --phone "555-123-4567" --email "alice@example.com"
```

QR codes are automatically saved to organized directories like:

```
qr_codes/2026-02-10_131331097_website_information/qrcode_131331097.png
```

## Installation

### Requirements

- Python 3.7+
- `qrcode` library
- `Pillow` (PIL) for image generation

### Setup

1. Clone the repository:

```bash
git clone https://github.com/nathanminarik/qrcode-generator
cd qrcode-generator
```

2. Install required dependencies:

```bash
pip install qrcode[pil]
```

## Usage

### 1. Interactive Mode (Recommended for Users)

Run the generator without arguments to enter interactive mode:

```bash
python generator.py
```

You'll see a menu:

```
=== QR Code Generator ===
Choose an option:
1. Generate Website QR Code
2. Generate Contact QR Code
3. Exit

Enter your choice (1-3):
```

#### Example: Interactive Website QR Code

```bash
$ python generator.py

=== QR Code Generator ===
Choose an option:
1. Generate Website QR Code
2. Generate Contact QR Code
3. Exit

Enter your choice (1-3): 1
Enter website URL: https://www.example.com
QR code saved to qr_codes/2026-02-10_131331097_website_information/qrcode_131331097.png
```

#### Example: Interactive Contact QR Code

```bash
$ python generator.py

=== QR Code Generator ===
Choose an option:
1. Generate Website QR Code
2. Generate Contact QR Code
3. Exit

Enter your choice (1-3): 2
--- Enter Your Contact Information ---
Full Name: Alice Johnson
Phone Number: 555-123-4567
Email Address: alice.johnson@example.com
Website URL (optional, press Enter to skip): https://www.example.com
QR code saved to qr_codes/2026-02-10_131331306_contact_info/qrcode_131331306.png
```

### 2. Command-Line Mode (For Automation & Scripting)

Use command-line arguments for programmatic access and automation.

#### Website QR Code via Command Line

Generate a website QR code pointing to any URL:

```bash
python generator.py --type website --url "https://www.example.com"
```

Output:

```
QR code saved to qr_codes/2026-02-10_131331097_website_information/qrcode_131331097.png
```

With custom output filename:

```bash
python generator.py --type website --url "https://www.example.com" --output my_website.png
```

#### Contact QR Code via Command Line

Generate a contact QR code with complete contact information:

```bash
python generator.py --type contact \
  --name "Alice Johnson" \
  --phone "555-123-4567" \
  --email "alice.johnson@example.com" \
  --website "https://www.example.com"
```

Output:

```
QR code saved to qr_codes/2026-02-10_131331306_contact_info/qrcode_131331306.png
```

With custom output filename:

```bash
python generator.py --type contact \
  --name "Alice Johnson" \
  --phone "555-123-4567" \
  --email "alice.johnson@example.com" \
  --website "https://www.example.com" \
  --output alice_contact.png
```

#### Contact QR Code without Website (Optional Field)

```bash
python generator.py --type contact \
  --name "John Doe" \
  --phone "555-123-4567" \
  --email "john@example.com"
```

### 3. Programmatic Usage (Python API)

Import and use the functions directly in your Python code:

```python
from generator import generate_qr_code, generate_contact_vcard

# Generate a website QR code
generate_qr_code("https://www.example.com", "website_qr.png")

# Generate a contact QR code
vcard = generate_contact_vcard(
    name="Alice Johnson",
    phone="555-123-4567",
    email="alice.johnson@example.com",
    url="https://www.example.com"
)
generate_qr_code(vcard, "contact_qr.png")
```

## Command-Line Arguments

```
usage: generator.py [-h] [--type {website,contact}] [--url URL] [--name NAME]
                    [--phone PHONE] [--email EMAIL] [--website WEBSITE]
                    [--output OUTPUT]

Generate QR codes for websites and contact information

optional arguments:
  -h, --help            Show help message and exit
  --type {website,contact}
                        Type of QR code to generate
  --url URL             Website URL (for website QR codes)
  --name NAME           Full name (for contact QR codes)
  --phone PHONE         Phone number (for contact QR codes)
  --email EMAIL         Email address (for contact QR codes)
  --website WEBSITE     Website URL (for contact QR codes, optional)
  --output OUTPUT       Output file path (optional, auto-generated if not provided)
```

## API Reference

### `generate_qr_code(data: str, output_path: str = None) -> None`

Generate a QR code from data and save it to a file.

**Parameters:**

- `data` (str): The data to encode in the QR code (URL or vCard string)
- `output_path` (str, optional): File path where the QR code will be saved. If not provided, auto-generates filename with timestamp

**Example:**

```python
generate_qr_code("https://example.com", "my_qr.png")
```

### `generate_contact_vcard(name: str, phone: str, email: str, url: str = None) -> str`

Generate a vCard format string for contact information.

**Parameters:**

- `name` (str): Full name
- `phone` (str): Phone number (e.g., "555-123-4567" or "+1-555-123-4567")
- `email` (str): Email address
- `url` (str, optional): Website URL

**Returns:** vCard formatted string suitable for QR encoding

**Example:**

```python
vcard = generate_contact_vcard(
    name="Alice Johnson",
    phone="555-123-4567",
    email="alice.johnson@example.com",
    url="https://www.example.com"
)
print(vcard)
```

## Output Organization

QR codes are automatically organized into timestamped directories:

```
qr_codes/
├── 2026-02-10_131331097_website_information/
│   └── qrcode_131331097.png
└── 2026-02-10_131331306_contact_info/
    └── qrcode_131331306.png
```

**Directory naming:** `YYYY-MM-DD_HHMMSSmilliseconds_{type}`
**File naming:** `qrcode_HHMMSSmilliseconds.png`

This ensures QR codes are:

- Chronologically organized by date
- Timestamped to millisecond precision for unique identification
- Grouped by type (website_information or contact_info)

## Testing

Run the comprehensive unit test suite:

```bash
python -m unittest test_generator -v
```

The test suite includes:

- **vCard tests**: Format validation, field handling, special characters
- **QR code tests**: File generation, custom paths, auto-timestamp paths, PNG validation
- **Integration tests**: Real-world workflows

Expected output:

```
Ran 12 tests in 0.162s
OK
```

## Output Files

### Website QR Codes

- Directory: `qr_codes/YYYY-MM-DD_HHMMSSmilliseconds_website_information/`
- File format: `qrcode_HHMMSSmilliseconds.png`
- Custom name: Specify with `--output` flag
- When scanned, directs users to the specified URL

### Contact QR Codes

- Directory: `qr_codes/YYYY-MM-DD_HHMMSSmilliseconds_contact_info/`
- File format: `qrcode_HHMMSSmilliseconds.png`
- Custom name: Specify with `--output` flag
- When scanned on a smartphone, prompts user to add contact with all provided information

## Example Workflows

### Batch Generate Multiple Contact QR Codes

```bash
# Create QR codes for a team
python generator.py --type contact --name "Alice Smith" --phone "555-0001" --email "alice@company.com" --output alice_contact.png
python generator.py --type contact --name "Bob Johnson" --phone "555-0002" --email "bob@company.com" --output bob_contact.png
python generator.py --type contact --name "Carol White" --phone "555-0003" --email "carol@company.com" --output carol_contact.png
```

### Create QR Codes for Multiple Projects

```bash
# Generate QR codes for multiple websites
python generator.py --type website --url "https://project1.com" --output project1_qr.png
python generator.py --type website --url "https://project2.com" --output project2_qr.png
python generator.py --type website --url "https://project3.com" --output project3_qr.png
```

### Generate a Personal Contact Card QR Code

```bash
python generator.py --type contact \
  --name "Alice Johnson" \
  --phone "555-123-4567" \
  --email "alice.johnson@example.com" \
  --website "https://www.example.com" \
  --output alice_contact.png
```

Then print or display `alice_contact.png` on business cards or marketing materials!

## File Structure

```
qrcode-generator/
├── generator.py           # Main QR code generator module
├── test_generator.py      # Unit tests
├── README.md              # This file
├── .gitignore             # Git ignore configuration
└── qr_codes/              # Generated QR code files (organized by date/type)
    ├── YYYY-MM-DD_HHMMSSmilliseconds_website_information/
    └── YYYY-MM-DD_HHMMSSmilliseconds_contact_info/
```

## Use Cases

- **Business Cards**: Print contact QR codes on business cards
- **Networking Events**: Share your contact information instantly
- **Marketing**: Link QR codes on flyers/posters to websites
- **Automation**: Generate QR codes programmatically for large batches
- **Event Management**: Create attendee QR codes
- **Product Packaging**: Link to product information pages

## License

This project is open source and available for personal and commercial use.

## Support

For issues or questions:

1. Check that all dependencies are installed: `pip install qrcode[pil]`
2. Run the test suite to ensure everything works: `python -m unittest test_generator -v`
3. Verify your input data (URLs should include protocol, phone format should be valid)
````
