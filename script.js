// Dados fictícios para demonstrar a interface.
// Na próxima etapa, estes dados serão substituídos por consultas à API e ao PostgreSQL.
const services = [
  {
    id: 1,
    name: "Atendimento em unidade de saúde",
    category: "Saúde",
    description: "Exemplo de cadastro de serviço de atendimento básico à população.",
    unit: "Unidade demonstrativa Centro",
    neighborhood: "Centro",
    address: "Endereço ilustrativo — não utilizar para deslocamento.",
    phone: "Contato não cadastrado",
    source: ""
  },
  {
    id: 2,
    name: "Informações sobre matrícula escolar",
    category: "Educação",
    description: "Exemplo de serviço para orientar famílias sobre matrículas na rede municipal.",
    unit: "Unidade demonstrativa Tijuca",
    neighborhood: "Tijuca",
    address: "Endereço ilustrativo — não utilizar para deslocamento.",
    phone: "Contato não cadastrado",
    source: ""
  },
  {
    id: 3,
    name: "Orientação de assistência social",
    category: "Assistência social",
    description: "Exemplo de orientação sobre atendimento e serviços socioassistenciais.",
    unit: "Unidade demonstrativa Campo Grande",
    neighborhood: "Campo Grande",
    address: "Endereço ilustrativo — não utilizar para deslocamento.",
    phone: "Contato não cadastrado",
    source: ""
  },
  {
    id: 4,
    name: "Informações sobre coleta de resíduos",
    category: "Meio ambiente",
    description: "Exemplo de consulta sobre serviços municipais de limpeza urbana.",
    unit: "Unidade demonstrativa Copacabana",
    neighborhood: "Copacabana",
    address: "Endereço ilustrativo — não utilizar para deslocamento.",
    phone: "Contato não cadastrado",
    source: ""
  }
];

const searchInput = document.querySelector("#searchInput");
const categoryFilter = document.querySelector("#categoryFilter");
const neighborhoodFilter = document.querySelector("#neighborhoodFilter");
const servicesList = document.querySelector("#servicesList");
const resultCount = document.querySelector("#resultCount");
const emptyState = document.querySelector("#emptyState");

function normalizeText(value) {
  return value
    .toLocaleLowerCase("pt-BR")
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "");
}

function renderServices() {
  const term = normalizeText(searchInput.value.trim());
  const category = categoryFilter.value;
  const neighborhood = neighborhoodFilter.value;

  const filtered = services.filter((service) => {
    const searchable = normalizeText(
      `${service.name} ${service.description} ${service.unit} ${service.neighborhood}`
    );
    return searchable.includes(term)
      && (!category || service.category === category)
      && (!neighborhood || service.neighborhood === neighborhood);
  });

  servicesList.innerHTML = "";
  resultCount.textContent = `${filtered.length} ${filtered.length === 1 ? "resultado encontrado" : "resultados encontrados"}`;
  emptyState.hidden = filtered.length !== 0;

  filtered.forEach((service) => {
    const card = document.createElement("article");
    card.className = "service-card";

    const top = document.createElement("div");
    top.className = "card-top";

    const tag = document.createElement("span");
    tag.className = "category-tag";
    tag.textContent = service.category;

    const demo = document.createElement("span");
    demo.className = "demo-tag";
    demo.textContent = "DADO DE EXEMPLO";

    top.append(tag, demo);

    const title = document.createElement("h3");
    title.textContent = service.name;

    const description = document.createElement("p");
    description.className = "service-description";
    description.textContent = service.description;

    const info = document.createElement("div");
    info.className = "unit-info";
    info.innerHTML = `
      <div><strong>Unidade:</strong> ${escapeHTML(service.unit)}</div>
      <div><strong>Bairro:</strong> ${escapeHTML(service.neighborhood)}</div>
      <div><strong>Endereço:</strong> ${escapeHTML(service.address)}</div>
      <div><strong>Telefone:</strong> ${escapeHTML(service.phone)}</div>
    `;

    card.append(top, title, description, info);

    if (service.source) {
      const link = document.createElement("a");
      link.className = "source-link";
      link.href = service.source;
      link.target = "_blank";
      link.rel = "noopener noreferrer";
      link.textContent = "Consultar fonte oficial ↗";
      card.append(link);
    } else {
      const note = document.createElement("span");
      note.className = "source-link";
      note.textContent = "Fonte oficial ainda não cadastrada";
      card.append(note);
    }

    servicesList.append(card);
  });
}

function escapeHTML(value) {
  return String(value).replace(/[&<>"']/g, (character) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#039;"
  })[character]);
}

function resetFilters() {
  searchInput.value = "";
  categoryFilter.value = "";
  neighborhoodFilter.value = "";
  renderServices();
}

searchInput.addEventListener("input", renderServices);
categoryFilter.addEventListener("change", renderServices);
neighborhoodFilter.addEventListener("change", renderServices);
document.querySelector("#clearSearch").addEventListener("click", () => {
  searchInput.value = "";
  renderServices();
  searchInput.focus();
});
document.querySelector("#resetFilters").addEventListener("click", resetFilters);
document.querySelector("#emptyReset").addEventListener("click", resetFilters);

// Alternância de tema. A preferência fica salva neste navegador.
const themeToggle = document.querySelector("#themeToggle");
const savedTheme = localStorage.getItem("msp-theme");
if (savedTheme === "dark") {
  document.documentElement.dataset.theme = "dark";
  themeToggle.setAttribute("aria-label", "Ativar modo claro");
  themeToggle.querySelector(".theme-label").textContent = "Modo claro";
}

themeToggle.addEventListener("click", () => {
  const isDark = document.documentElement.dataset.theme !== "dark";
  if (isDark) {
    document.documentElement.dataset.theme = "dark";
    localStorage.setItem("msp-theme", "dark");
    themeToggle.setAttribute("aria-label", "Ativar modo claro");
    themeToggle.querySelector(".theme-label").textContent = "Modo claro";
  } else {
    delete document.documentElement.dataset.theme;
    localStorage.setItem("msp-theme", "light");
    themeToggle.setAttribute("aria-label", "Ativar modo escuro");
    themeToggle.querySelector(".theme-label").textContent = "Modo escuro";
  }
});

renderServices();
