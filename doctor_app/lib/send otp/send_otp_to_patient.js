const express = require('express');
const twilio = require('twilio');
const app = express();

// Credentials come from environment variables. See .env.example.
const accountSid = process.env.TWILIO_ACCOUNT_SID;
const authToken = process.env.TWILIO_AUTH_TOKEN;
const twilioNumber = process.env.TWILIO_NUMBER;

if (!accountSid || !authToken || !twilioNumber) {
    console.error('Set TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN and TWILIO_NUMBER before starting.');
    process.exit(1);
}

const client = new twilio(accountSid, authToken);

app.use(express.json());

app.post('/send-otp', (req, res) => {
    const phoneNumber = req.body.phone;
    const otp = req.body.otp;
  
    client.messages
      .create({
        body: `Your OTP is: ${otp}`,
        from: twilioNumber,
        to: phoneNumber,
      })
      .then((message) => res.status(200).send({ message: 'OTP sent successfully!' }))
      .catch((error) => res.status(500).send({ error: error.message }));
});
  
app.listen(3000, () => {
    console.log('Server running on port 3000');
});