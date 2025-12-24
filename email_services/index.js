// functions/email_services/index.js

const functions = require("firebase-functions"); // Used for HttpsError
const nodemailer = require("nodemailer");

// V2 Imports for secrets and the function handler
const {defineSecret} = require("firebase-functions/params");
const {onCall} = require("firebase-functions/v2/https");

// Define the secret parameter (Top-level is OK)
const EMAIL_PASS = defineSecret("EMAIL_PASS");

// The HTTPS Callable function exposed to your Flutter application
exports.sendServerEmail = onCall(
    // V2 Syntax: Pass runtime options (including secrets) first
    {
      secrets: [EMAIL_PASS],
      maxInstances: 10,
      timeoutSeconds: 60, // Good practice for external service calls
    },
    // V2 Handler: The request argument contains the data payload
    async (request) => {
      const transporter = nodemailer.createTransport({
        host: "mail.hidaayat.com",
        port: 465,
        secure: true,
        auth: {
          user: "noreply@hidaayat.com",
          pass: EMAIL_PASS.value(), // Access the secret value here
        },
        tls: {
          rejectUnauthorized: false,
        },
      });

      const data = request.data;

      // Basic validation
      if (!data || !data.to || !data.subject || !data.message) {
        console.log(data);
        throw new functions.https.HttpsError(
            "invalid-argument",
            "Missing email arguments (to, subject, or message).",
        );
      }

      const mailOptions = {
        from: "support@hidaayat.com",
        to: data.to,
        subject: data.subject,
        html: data.message,
      };

      try {
        const info = await transporter.sendMail(mailOptions);
        console.log(
            "Server Email sent successfully to:",
            data.to,
            "Message ID:",
            info.messageId,
        );

        return {
          success: true,
          messageId: info.messageId,
        };
      } catch (error) {
        console.error("Error sending email:", error);
        throw new functions.https.HttpsError(
            "internal",
            "Failed to send email via server. Check function logs for details.",
            error,
        );
      }
    },
);
