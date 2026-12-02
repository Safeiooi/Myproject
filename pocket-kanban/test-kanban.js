const fs = require("fs");
const assert = require("assert");

const html = fs.readFileSync(__dirname + "/index.html", "utf8");
const js = fs.readFileSync(__dirname + "/app.js", "utf8");
const css = fs.readFileSync(__dirname + "/styles.css", "utf8");

assert(html.includes('data-list="todo"') && html.includes('data-list="doing"') && html.includes('data-list="done"'));
assert(html.includes('id="card-title"') && html.includes('id="card-note"') && html.includes('id="card-column"'));
assert(js.includes("localStorage") && js.includes("pocket-kanban-cards-v1"));
assert(js.includes('["todo","doing","done"]'));
assert(css.includes("@media(max-width:700px)"));

console.log("A09 focused checks passed");
