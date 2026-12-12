const express = require("express");
const app = express();

app.use((req, res, next) => {
  console.log(req.method + " " + req.path);
  next();
});

app.use(express.static("."));
app.use(express.json());

app.get("/", (req, res) => {
  res.send("Server is running.");
});

app.listen(5000, () => {
  console.log("Server listening on port 5000");
});
