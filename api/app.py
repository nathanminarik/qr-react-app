"""
QR Code Generator API
REST API for generating QR codes and managing requests
"""

from flask import Flask, request, jsonify, send_file
from flask_cors import CORS
from pathlib import Path
from datetime import datetime
import sys
import io
import json
import requests

# Add parent directory to path to import generator
sys.path.insert(0, str(Path(__file__).parent.parent))
from generator import generate_qr_code, generate_contact_vcard

app = Flask(__name__)
CORS(app)

# Configuration
UPLOAD_DIR = Path(__file__).parent / "uploads"
UPLOAD_DIR.mkdir(exist_ok=True)

# Email microservice URL
EMAIL_SERVICE_URL = "http://localhost:5001"


@app.route("/api/health", methods=["GET"])
def health():
    """Health check endpoint"""
    return jsonify({"status": "ok"}), 200


@app.route("/api/qrcode/website", methods=["POST"])
def generate_website_qrcode():
    """
    Generate a website QR code
    
    Request JSON:
    {
        "url": "https://example.com",
        "email": "user@example.com" (optional - for sending QR code)
    }
    """
    try:
        data = request.get_json()
        
        # Validate required fields
        if not data or "url" not in data:
            return jsonify({"error": "Missing required field: url"}), 400
        
        url = data.get("url").strip()
        email = data.get("email", "").strip()
        
        # Validate URL format
        if not url.startswith(("http://", "https://")):
            return jsonify({"error": "URL must start with http:// or https://"}), 400
        
        # Generate filename
        timestamp = datetime.now().strftime("%H%M%S") + f"{datetime.now().microsecond // 1000:03d}"
        filename = f"qrcode_{timestamp}.png"
        filepath = UPLOAD_DIR / filename
        
        # Generate QR code
        generate_qr_code(url, str(filepath))
        
        # If email provided, send to email service and capture result
        email_sent = False
        if email:
            try:
                email_sent = send_qrcode_email(email, str(filepath), "website_information")
            except Exception as e:
                # Ensure failures don't crash endpoint; log and continue
                print(f"Error while sending email: {e}")

        return jsonify({
            "success": True,
            "message": "QR code generated successfully",
            "filename": filename,
            "email_sent": bool(email_sent)
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/api/qrcode/contact", methods=["POST"])
def generate_contact_qrcode():
    """
    Generate a contact QR code
    
    Request JSON:
    {
        "name": "John Doe" (required),
        "phone": "555-123-4567" (required),
        "email": "john@example.com" (required),
        "website": "https://example.com" (optional),
        "send_email": true (optional - whether to email the QR code)
    }
    """
    try:
        data = request.get_json()
        
        # Validate required fields
        required_fields = ["name", "phone", "email"]
        for field in required_fields:
            if not data or field not in data or not data[field].strip():
                return jsonify({"error": f"Missing required field: {field}"}), 400
        
        name = data.get("name").strip()
        phone = data.get("phone").strip()
        contact_email = data.get("email").strip()
        website = data.get("website", "").strip() or None
        send_email = data.get("send_email", False)
        
        # Generate vCard
        vcard = generate_contact_vcard(
            name=name,
            phone=phone,
            email=contact_email,
            url=website
        )
        
        # Generate filename
        timestamp = datetime.now().strftime("%H%M%S") + f"{datetime.now().microsecond // 1000:03d}"
        filename = f"qrcode_{timestamp}.png"
        filepath = UPLOAD_DIR / filename
        
        # Generate QR code
        generate_qr_code(vcard, str(filepath))
        
        # If send_email flag is set, send to email service and capture result
        email_sent = False
        if send_email and contact_email:
            try:
                email_sent = send_qrcode_email(contact_email, str(filepath), "contact_info", name)
            except Exception as e:
                print(f"Error while sending contact email: {e}")

        return jsonify({
            "success": True,
            "message": "Contact QR code generated successfully",
            "filename": filename,
            "email_sent": bool(email_sent)
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/api/qrcode/download/<filename>", methods=["GET"])
def download_qrcode(filename):
    """Download a generated QR code"""
    try:
        filepath = UPLOAD_DIR / filename
        
        if not filepath.exists():
            return jsonify({"error": "QR code not found"}), 404
        
        return send_file(filepath, mimetype="image/png", as_attachment=True)
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500


def send_qrcode_email(recipient_email: str, qrcode_path: str, qr_type: str, name: str = None):
    """Send QR code to user via email microservice"""
    try:
        with open(qrcode_path, "rb") as f:
            files = {"qrcode": f}
            payload = {
                "recipient_email": recipient_email,
                "qr_type": qr_type,
                "name": name
            }
            
            response = requests.post(
                f"{EMAIL_SERVICE_URL}/send-qrcode",
                data=payload,
                files=files,
                timeout=10
            )
            if response.status_code != 200:
                print(f"Email service returned status {response.status_code}: {response.text}")
                return False

            return True
    
    except Exception as e:
        print(f"Error sending email: {str(e)}")
        return False


if __name__ == "__main__":
    app.run(debug=True, port=5000)
