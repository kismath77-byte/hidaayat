const functions = require("firebase-functions");
const cors = require("cors")({origin: true});
const axios = require("axios");
const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

const MERCHANT_ID = "TESTMRMCEYLONUSD";
const API_USERNAME = "merchant.TESTMRMCEYLONUSD";
const API_PASSWORD = "b87d30004c8dada26e7888d7cdde5f71";

const BASE_URL = "https://cbcmpgs.gateway.mastercard.com";
const API_VERSION = "100";

exports.createMpgsSession =
functions.https.onRequest(async (request, response) => {
  cors(request, response, async () => {
    if (request.method === "OPTIONS") {
      response.set("Access-Control-Allow-Origin", "*");
      response.set("Access-Control-Allow-Methods", "POST");
      response.set("Access-Control-Allow-Headers", "Content-Type");
      response.set("Access-Control-Max-Age", "3600");
      response.status(204).send("");
      return;
    }

    try {
      const {amount, currency, orderId, baseurl, userId, items} = request.body;

      if (!amount || !currency || !orderId) {
        return response.status(400).send({
          error: "Missing required parameters: amount, currency, orderId",
        });
      }

      const sessionApiUrl = `${BASE_URL}/api/rest/version/${API_VERSION}` +
      `/merchant/${MERCHANT_ID}/session`;

      const requestBody = {
        apiOperation: "INITIATE_CHECKOUT",
        interaction: {
          merchant: {
            name: MERCHANT_ID,
          },
          operation: "PURCHASE",
          returnUrl: baseurl + "payment-status?status=success",
          cancelUrl: baseurl + "payment-status?status=cancelled",
          // errorUrl: "https://hida2025.hidaayat.com/payment-status?status=error",
        },
        order: {
          id: orderId,
          currency: currency,
          description: "Order from Hidaayat App",
          amount: amount,
        },
      };


      const authString = `${API_USERNAME}:${API_PASSWORD}`;
      const encodedAuth = Buffer.from(authString).toString("base64");


      const mpgsResponse = await axios.post(sessionApiUrl, requestBody, {
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Basic ${encodedAuth}`,
        },
      });

      // 🎯 NEW: Save the initial transaction to Firestore
      const sessionId = mpgsResponse.data.session.id;
      const transactionRef = db.collection("transactions").doc(orderId);

      await transactionRef.set({
        orderId: orderId,
        userId: userId || "GUEST",
        sessionId: sessionId,
        amount: amount,
        currency: currency,
        items: items,
        creationTime: admin.firestore.FieldValue.serverTimestamp(),
        paymentStatus: "PENDING",
        details: mpgsResponse.data,
      });

      return response.status(200).send(mpgsResponse.data);
    } catch (error) {
      console.error("MPGS Session Creation Error:",
          error.response.data || error.message);
      return response.status(500).send({
        error: "Failed to create payment session",
        details: error.response.data || error.message,
      });
    }
  });
});

exports.echoTest = functions.https.onRequest((request, response) => {
  // 1. Apply CORS middleware to enable cross-origin access from localhost
  cors(request, response, () => {
    // 2. Respond to the request immediately with status 200 and simple data
    return response.status(200).send({
      message: "Echo Test SUCCESS!",
      method: request.method,
      clientOrigin: request.headers.origin || "Not specified",
      requestBody: request.body || {}, // Echoes back whatever data was sent
      timestamp: new Date().toISOString(),
    });
  });
});
