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
    const kind = container.dataset.laboratorio;
    const fieldConfig = kind === "limiar" ? { fields: [["Limiar", .5, 0, 1, .01]] } : labs[kind];
    const { fields, calculate } = fieldConfig;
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
    const visual = document.createElement("div");
    let draw;
    if (kind === "maxent") {
      const bars = ["Disponibilidade", "Massa ajustada"].map(title => {
        const label = document.createElement("span");
        const bar = document.createElement("div");
        bar.className = "barra-maxent";
        bar.setAttribute("aria-hidden", "true");
        visual.append(label, bar);
        return { title, label, bar };
      });
      draw = values => {
        bars.forEach(({ title, label, bar }, i) => {
          label.textContent = title + " — frio " + fmt(100 - values[i]) + "%, quente " + fmt(values[i]) + "%";
          bar.style.setProperty("--quente", values[i] + "%");
          bar.dataset.quente = values[i];
        });
        return calculate(values);
      };
    } else if (kind === "limiar") {
      const source = document.querySelector("#grade-adequabilidade table");
      const map = source.cloneNode(true);
      map.classList.add("grade-limiar");
      map.createCaption().textContent = "Classificação das células";
      visual.append(map);
      const original = [...source.tBodies[0].querySelectorAll("tr")]
        .flatMap(row => [...row.cells].slice(1).map(cell => cell.textContent.trim()));
      const scores = original.map(value => value === "NoData" ? null : Number(value.replace(",", ".")));
      const cells = [...map.tBodies[0].querySelectorAll("tr")].flatMap(row => [...row.cells].slice(1));
      const valid = scores.filter(value => value !== null).length;
      draw = ([cutoff]) => {
        let selected = 0;
        cells.forEach((cell, i) => {
          const score = scores[i];
          const above = score !== null && score >= cutoff;
          selected += Number(above);
          cell.dataset.classe = score === null ? "nodata" : above ? "acima" : "abaixo";
          cell.textContent = score === null ? "NoData" : above ? "No corte ou acima" : "Abaixo";
        });
        return selected + "/" + valid + " células no corte ou acima. " +
          (valid - selected) + "/" + valid + " abaixo. NoData: " + (scores.length - valid) + " fora do denominador.";
      };
    } else {
      draw = calculate;
    }
    const update = () => {
      const valid = controls.every(input => input.validity.valid);
      visual.hidden = !valid;
      result.textContent = valid
        ? draw(controls.map(input => input.valueAsNumber))
        : "Preencha os campos com valores dentro dos intervalos permitidos.";
    };
    form.addEventListener("submit", event => event.preventDefault());
    form.addEventListener("input", update);
    form.append(group, visual, result);
    container.append(form);
    update();
  });
})();
