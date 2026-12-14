const { app } = require("electron");
const { globalPaths } = require("module");
const path = require("path");

app.userAgentFallback = "Mozilla/5.0 (X11; Linux x86_64; rv:145.0) Gecko/20100101 Firefox/145.0";

globalPaths.push(path.join(process.resourcesPath, "..", "modules"));

require("./bundle.js");
