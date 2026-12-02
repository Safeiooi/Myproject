(function () {
  const BASE_SERVINGS = 2;
  const initialIngredients = [
    { id: "rice", name: "ข้าวสวย", amount: 1.5, unit: "ถ้วย" },
    { id: "mushroom", name: "เห็ด", amount: 120, unit: "กรัม" },
    { id: "broth", name: "น้ำซุป", amount: 600, unit: "มล." }
  ];
  let ingredients = initialIngredients.map(function (item) { return Object.assign({}, item); });
  let servings = BASE_SERVINGS;
  let nextId = 0;
  const servingsInput = document.getElementById("servings");
  const validation = document.getElementById("serving-error");
  const ingredientList = document.getElementById("ingredients");

  function formatAmount(value) {
    const rounded = Math.round((value + Number.EPSILON) * 100) / 100;
    return new Intl.NumberFormat("en-US", { maximumFractionDigits: 2, useGrouping: false }).format(rounded);
  }

  function renderIngredients() {
    ingredientList.innerHTML = "";
    ingredients.forEach(function (ingredient) {
      const row = document.createElement("div");
      row.className = "ingredient-row";
      const name = document.createElement("span");
      name.className = "ingredient-name";
      name.textContent = ingredient.name;
      const original = document.createElement("span");
      original.className = "quantity";
      original.textContent = formatAmount(ingredient.amount) + " " + ingredient.unit;
      original.setAttribute("aria-label", "สูตรเดิม " + original.textContent);
      const scaled = document.createElement("span");
      scaled.className = "quantity new";
      scaled.textContent = formatAmount(ingredient.amount * servings / BASE_SERVINGS) + " " + ingredient.unit;
      scaled.setAttribute("aria-label", "สูตรใหม่ " + scaled.textContent);
      row.appendChild(name);
      row.appendChild(original);
      row.appendChild(scaled);
      if (ingredient.id.indexOf("custom-") === 0) {
        const remove = document.createElement("button");
        remove.type = "button";
        remove.className = "remove-ingredient";
        remove.textContent = "×";
        remove.setAttribute("aria-label", "ลบ " + ingredient.name);
        remove.addEventListener("click", function () {
          ingredients = ingredients.filter(function (item) { return item.id !== ingredient.id; });
          renderIngredients();
        });
        row.appendChild(remove);
      } else {
        const spacer = document.createElement("span");
        spacer.setAttribute("aria-hidden", "true");
        row.appendChild(spacer);
      }
      ingredientList.appendChild(row);
    });
  }

  function updateServings() {
    const raw = servingsInput.value.trim();
    const value = Number(raw);
    const valid = raw !== "" && Number.isInteger(value) && value > 0;
    servingsInput.setAttribute("aria-invalid", valid ? "false" : "true");
    validation.hidden = valid;
    if (!valid) return;
    servings = value;
    document.getElementById("new-servings-label").textContent = servings + " คน";
    document.getElementById("scale-summary").textContent = "แสดงปริมาณสำหรับ " + servings + " คน · คำนวณจากสูตรตั้งต้น 2 คน";
    renderIngredients();
  }

  servingsInput.addEventListener("input", updateServings);
  document.getElementById("add-form").addEventListener("submit", function (event) {
    event.preventDefault();
    const nameInput = document.getElementById("new-name");
    const amountInput = document.getElementById("new-amount");
    const unitInput = document.getElementById("new-unit");
    const name = nameInput.value.trim();
    const amount = Number(amountInput.value);
    const unit = unitInput.value.trim();
    if (!name || !Number.isFinite(amount) || amount <= 0 || !unit) return;
    ingredients.push({ id: "custom-" + (++nextId), name: name, amount: amount, unit: unit });
    renderIngredients();
    nameInput.value = "";
    amountInput.value = "";
    unitInput.value = "";
    nameInput.focus();
  });

  window.RecipeScaler = {
    formatAmount: formatAmount,
    getScaledAmount: function (amount, people) { return amount * people / BASE_SERVINGS; }
  };
  renderIngredients();
}());
