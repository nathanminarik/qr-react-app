"""
Email Microservice
Handles sending QR codes via email
"""

from flask import Flask, request, jsonify
from pathlib import Path
from email.mime.multipart import MIMEMultipart
from email.mime.base import MIMEBase
from email.mime.text import MIMEText
import smtplib
import os
import traceback

app = Flask(__name__)

# Email configuration (use environment variables in production)
SMTP_SERVER = os.getenv("SMTP_SERVER", "smtp.gmail.com")
SMTP_PORT = int(os.getenv("SMTP_PORT", 587))
SENDER_EMAIL = os.getenv("SENDER_EMAIL", "your-email@gmail.com")
SENDER_PASSWORD = os.getenv("SENDER_PASSWORD", "your-app-password")


@app.route("/send-qrcode", methods=["POST"])
def send_qrcode():
    """
    Send QR code via email
    
    Expects:
    - recipient_email: email address to send to
    - qr_type: 'website_information' or 'contact_info'
    - name: optional name for personalization
    - qrcode: file attachment
    """
    try:
        recipient_email = request.form.get("recipient_email")
        qr_type = request.form.get("qr_type")
        name = request.form.get("name", "")
        
        if not recipient_email or not qr_type:
            return jsonify({"error": "Missing recipient_email or qr_type"}), 400
        
        # Get the uploaded file
        if "qrcode" not in request.files:
            return jsonify({"error": "No QR code file provided"}), 400
        
        qrcode_file = request.files["qrcode"]
        
        # Prepare email
        subject, body = prepare_email_content(qr_type, name)
        
        # Send email
        success = send_email(recipient_email, subject, body, qrcode_file)
        
        if success:
            return jsonify({"success": True, "message": "Email sent successfully"}), 200
        else:
            return jsonify({"error": "Failed to send email"}), 500
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500


def prepare_email_content(qr_type: str, name: str = None):
    """Prepare email subject and body"""
    
    if qr_type == "website_information":
        subject = "Your QR Code"
        body = """
Hi there,

Your QR code has been generated successfully!

This QR code links to your website and can be scanned by anyone to quickly access your URL.

Use cases:
- Print on business cards
- Add to marketing materials
- Display at events
- Share on social media

Best regards,
QR Code Generator
"""
    
    elif qr_type == "contact_info":
        greeting = f"Hi {name}," if name else "Hi there,"
        subject = f"Your Contact QR Code {f'- {name}' if name else ''}"
        body = f"""
{greeting}

Your contact QR code has been generated successfully!

When someone scans this QR code with their phone, they'll be able to instantly save your contact information to their phone's contacts.

Perfect for:
- Business cards
- Networking events
- Conferences
- Email signatures

Best regards,
QR Code Generator
"""
    
    else:
        subject = "Your QR Code"
        body = "Your QR code is attached."
    
    return subject, body.strip()


def send_email(recipient_email: str, subject: str, body: str, attachment):
    """Send email with attachment"""
    try:
        # Create message
        msg = MIMEMultipart()
        msg["From"] = SENDER_EMAIL
        msg["To"] = recipient_email
        msg["Subject"] = subject
        
        # Add body
        msg.attach(MIMEText(body, "plain"))
        
        # Add attachment
        part = MIMEBase("application", "octet-stream")
        part.set_payload(attachment.read())
        from email import encoders
        encoders.encode_base64(part)
        part.add_header("Content-Disposition", "attachment", filename="qrcode.png")
        msg.attach(part)
        
        # Send email
        with smtplib.SMTP(SMTP_SERVER, SMTP_PORT) as server:
            server.starttls()
            server.login(SENDER_EMAIL, SENDER_PASSWORD)
            server.send_message(msg)

        return True

    except Exception as e:
        # Log full traceback for debugging
        err = traceback.format_exc()
        print(f"Error sending email: {str(e)}\n{err}")
        return False


@app.route("/health", methods=["GET"])
def health():
    """Health check endpoint"""
    return jsonify({"status": "ok"}), 200


if __name__ == "__main__":
    app.run(debug=True, port=5001)
