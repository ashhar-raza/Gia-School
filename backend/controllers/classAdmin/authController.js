const jwt = require("jsonwebtoken");
const bcrypt = require("bcrypt");
const db = require("../../database/db");
const AppError = require("../../utils/appError");
const catchAsyncError = require("../../utils/catchAsyncError");
const { sendFast2OTP, VerifyFast2OTP } = require("../../middleware/fast2sms");
const { promisify } = require("util");

// ... your other imports


const signToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN,
  });
};
const { validationResult } = require("express-validator");
const {
  generateInsertStatement,
  generateUpdateStatement,
} = require("../../database/sqlStatementGenarator");


const createAndSendToken = (user, statusCode, req, res) => {
  const accessToken = signToken(user.id);

  res.status(statusCode).json({
    accessToken,
    user: {
      empid: user.admin_id,
      name: user.admin_name,
      phone: user.admin_mobile,
    },
  });
};

exports.loginRequest = catchAsyncError(async (req, res, next) => {
  const { email, password } = req.body;
  const err = validationResult(req);
  if (!err.isEmpty()) {
    return res
      .status(403)
      .json({ err: "Please use valid credentials to create account" });
  }

  const searchUserSql = `SELECT * FROM class_admins WHERE email = ? `;
  let searchResult = await db(searchUserSql, email);

  if (searchResult.length === 0) {
    return next(new AppError("Invalid email address", 403));
  }
  let user = searchResult[0];
  let passComp = await bcrypt.compare(password, user.password);
  if (!passComp) {
    return res.status(403).json({ err: "Invalid email or password" });
  }
  createAndSendToken(user, 200, req, res);
});

exports.sendOTP = catchAsyncError(async (req, res, next) => {
  const { mobile } = req.body;

  if (!mobile) {
    return res.status(400).send({ message: "Mobile number is required" });
  }

  // Check if admin exists in class_admins table
  const searchUserSql = `SELECT * FROM class_admins WHERE admin_mobile = ?`;
  const searchResult = await db(searchUserSql, [mobile]);

  if (searchResult.length === 0) {
    return res
      .status(401)
      .send({ message: "No admin found with this mobile number" });
  }

  // Generate OTP (random 6-digit number)
  const otpCode = Math.floor(100000 + Math.random() * 900000).toString();

  // You might have an external SMS API like Fast2SMS
  await sendFast2OTP(mobile, otpCode);

  // Store OTP in DB (otp table)
  const insertSql = `INSERT INTO otp (mobile, vid) VALUES (?, ?)`;
  await db(insertSql, [mobile, otpCode]);

  res.status(200).send({ message: "OTP sent successfully" });
});

exports.loginVerify = catchAsyncError(async (req, res, next) => {
  const { mobile, otp } = req.body; // use 'mobile' to match sendOTP API

  // 1. Validate request body
  if (!mobile || !otp) {
    return res.status(400).json({ message: "Mobile number and OTP are required" });
  }

  // 2. Get the latest OTP record for this mobile
  const otpQuery = `SELECT * FROM otp WHERE mobile = ? ORDER BY created_at DESC LIMIT 1`;
  const otpRecords = await db(otpQuery, [mobile]);

  if (otpRecords.length === 0) {
    return res.status(400).json({ message: "No OTP found for this mobile number" });
  }

  const { vid } = otpRecords[0];

  // 3. Verify OTP using your external service
  const otpVerified = await VerifyFast2OTP(vid, otp);

  if (!otpVerified) {
    return res.status(400).json({ message: "Invalid OTP" });
  }

  // 4. Fetch admin details from class_admins
  const adminQuery = `SELECT * FROM class_admins WHERE admin_mobile = ?`;
  const adminRecords = await db(adminQuery, [mobile]);

  if (adminRecords.length === 0) {
    return res.status(404).json({ message: "Admin not found" });
  }

  const adminDetails = adminRecords[0];

  // 5. Create token and send success response
  createAndSendToken(adminDetails, 200, req, res);
});


exports.signUp = catchAsyncError(async (req, res, next) => {
  const { admin_name, admin_mobile, email, password } = req.body;

  const err = validationResult(req);
  if (!err.isEmpty()) {
    return res.status(403).json({
      err: "Please use valid credentials to create account"
    });
  }

  const searchUserSql = `SELECT * FROM class_admins WHERE admin_mobile = ? OR email = ?`;
  let searchResult = await db(searchUserSql, [admin_mobile, email]);

  if (searchResult.length > 0) {
    return next(new AppError("Number or email already registered", 400));
  }

  const salt = await bcrypt.genSalt(10);
  req.body.password = await bcrypt.hash(password, salt);

  await generateInsertStatement("class_admins", req);

  res.status(200).json({
    success: true
  });
});


exports.protect = catchAsyncError(async (req, res, next) => {
  // 1) Getting token and check of it's there
  let token;

  if (
    req.headers.authorization &&
    req.headers.authorization.startsWith("Bearer")
  ) {
    token = req.headers.authorization.split(" ")[1];
  }

  if (!token) {
    return next(
      new AppError("You are not logged in! Please log in to get access.", 401)
    );
  }

  // 2) Verification token
  const decoded = await promisify(jwt.verify)(token, process.env.JWT_SECRET);

  // 3) Check if user still exists
  // const searchUserSql = `SELECT * FROM class_admins WHERE admin_id = ?`;
  // const searchResult = await db(searchUserSql, decoded.id);
  const currentUser = true;

  if (!currentUser) {
    return next(
      new AppError(
        "The user belonging to this token does no longer exist.",
        401
      )
    );
  }

  // GRANT ACCESS TO PROTECTED ROUTE
  req.user = currentUser;
  next();
});

exports.logout = catchAsyncError(async (req, res, next) => {});
