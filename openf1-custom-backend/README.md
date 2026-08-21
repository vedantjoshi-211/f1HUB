# Custom OpenF1 Backend for Render (Free Tier)

This repository packages the complete OpenF1 system (API, Real-time Ingestor, Historical Ingestor) into a single Docker container using `supervisord`. This allows you to deploy the entire OpenF1 project on a **single Render Free Tier Web Service**.

## How to Deploy on Render

1. Push this `openf1-custom-backend` folder to a new GitHub repository (e.g. `yourusername/f1hub-openf1`).
2. Go to your [Render Dashboard](https://dashboard.render.com/).
3. Click **New +** and select **Web Service**.
4. Connect the GitHub repository you just created.
5. Render will automatically detect the `Dockerfile`.
6. Set the **Instance Type** to **Free**.
7. **Environment Variables**: You MUST set these in the Render dashboard for it to work:

| Key | Value |
|---|---|
| `MONGO_CONNECTION_STRING` | `mongodb+srv://<user>:<password>@cluster0.mongodb.net/openf1` (Your MongoDB Atlas URL, replace user/pass) |
| `OPENF1_MQTT_URL` | `b3ca47874c2a4f26b1e6a6d015c513b5.s1.eu.hivemq.cloud` (Without the port) |
| `OPENF1_MQTT_PORT` | `8883` |
| `OPENF1_MQTT_USERNAME` | *(Your HiveMQ Username)* |
| `OPENF1_MQTT_PASSWORD` | *(Your HiveMQ Password)* |
| `OPENF1_MQTT_NO_TLS` | `false` (HiveMQ requires TLS, so set this to false) |
| `OPENF1_BASE_URL` | `http://localhost:10000/` (Internal URL for the ingestors to talk to the API) |

8. Click **Deploy Web Service**.
9. Once deployed, Render will give you a URL (e.g. `https://f1hub-openf1.onrender.com`).
10. Put that URL into your Uptime Monitor so it pings `https://f1hub-openf1.onrender.com/v1/sessions` every 14 minutes.
11. Update your Flutter app's `api_config.dart` or `dio_client.dart` to use this new URL!

> **Warning**: The Render free tier has only 512MB RAM. Running 3 heavy Python processes in one container might cause out-of-memory restarts during intense live sessions. If that happens, the container will restart automatically.
