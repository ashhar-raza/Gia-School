const Razorpay = require("razorpay");
const dotenv = require("dotenv");
dotenv.config();
const razorpayid = process.env.RAZOR_ID;
const razorsecret = process.env.RAZOR_SECRET;

const razorpay = new Razorpay({
  key_id: razorpayid,
  key_secret: razorsecret,
});

const createOrder = async (req, res) => {
  const { amount, currency } = req.body;

  try {
    const options = {
      amount: amount * 100,
      currency: currency,
      receipt: "order_rcptid_11",
    };

    const order = await razorpay.orders.create(options);
    res.json(order);
  } catch (error) {
    console.log(error);
    res
      .status(500)
      .json({ error: "Something went wrong while creating the order." });
  }
};

module.exports = { createOrder };
