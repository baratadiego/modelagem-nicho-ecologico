(() => {
  const decimal = new Intl.NumberFormat("pt-BR", { maximumFractionDigits: 4 });
  const fmt = value => decimal.format(value);
  const labs = {
    maxent: {
      fields: [["Ambientes quentes disponíveis (%)", 20, 1, 99, 1],
        ["Presenças em ambientes quentes (%)", 60, 1, 99, 1]],
      calculate([available, observed]) {
        const q = available / 100;
        const p = observed / 100;
        const factor = (p / (1 - p)) / (q / (1 - q));
        const normalization = 1 - q + q * factor;
        return `Peso relativo quente/frio: ${fmt(factor)}. Coeficiente: ${fmt(Math.log(factor))}. Constante Z: ${fmt(normalization)}. Massa quente ajustada: ${fmt(100 * q * factor / normalization)}%.`;
      }
    },
    roc: {
      fields: [["Escore da primeira presença", .3, 0, 1, .01],
        ["Limiar", .4, 0, 1, .01]],
      calculate([first, cutoff]) {
        const presences = [first, .8];
        const background = [.2, .8];
        const points = presences.flatMap(p => background.map(b => p > b ? 1 : Number(p === b) / 2));
        const auc = points.reduce((total, point) => total + point, 0) / points.length;
        const omitted = presences.filter(value => value < cutoff).length;
        const retained = background.filter(value => value >= cutoff).length;
        return `AUC: ${fmt(auc)}. Omissão: ${omitted}/2. Fundo no corte ou acima: ${retained}/2.`;
      }
    },
    chuva: {
      fields: [["Passado legado (mm)", 80, 0, 3000, 1],
        ["Referência legada (mm)", 100, 0, 3000, 1],
        ["Referência moderna (mm)", 110, 0, 3000, 1]],
      calculate([past, legacy, modern]) {
        if (legacy === 0) return "Harmonização indisponível: a referência legada é zero.";
        return `Razão mensal: ${fmt(past / legacy)}. Precipitação harmonizada: ${fmt(past / legacy * modern)} mm.`;
      }
    }
  };

  document.querySelectorAll("[data-laboratorio]").forEach(container => {
    const { fields, calculate } = labs[container.dataset.laboratorio];
    const form = document.createElement("form");
    form.className = "laboratorio-conceitual";
    const group = document.createElement("fieldset");
    const legend = document.createElement("legend");
    legend.textContent = "Experimente com valores didáticos";
    group.append(legend);
    const controls = fields.map(([name, value, min, max, step]) => {
      const label = document.createElement("label");
      label.textContent = name;
      const input = document.createElement("input");
      input.type = "number";
      Object.assign(input, { value, min, max, step, required: true });
      label.append(input);
      group.append(label);
      return input;
    });
    const result = document.createElement("output");
    result.setAttribute("aria-live", "polite");
    result.setAttribute("aria-atomic", "true");
    const update = () => {
      result.textContent = controls.every(input => input.validity.valid)
        ? calculate(controls.map(input => input.valueAsNumber))
        : "Preencha os campos com valores dentro dos intervalos permitidos.";
    };
    form.addEventListener("submit", event => event.preventDefault());
    form.addEventListener("input", update);
    form.append(group, result);
    container.append(form);
    update();
  });
})();
