const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const AppError = require("./utils/appError.js");
const db = require("./database/db");


const app = express();
const classAdminRouter = require("./routers/classAdminRouter.js");
const classUserRouter = require("./routers/classUserRouter.js");

// Middleware
app.use(cors());
app.use(helmet());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.use("/api/v1/classAdmin", classAdminRouter);
app.use("/api/v1/classUser", classUserRouter);

// Health check
app.get("/health", (req, res) => {
  res.status(200).send("API server up");
});



module.exports = app;
