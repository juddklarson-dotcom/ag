(function () {
  const DEFAULT_EXPORT_URL = "../knowledge_store/garden_robot_knowledge_export.json";
  const DEFAULT_PRESET_ID = "profile_market_garden";
  const SLIDER_CONFIG = [
    {
      key: "evidencePriority",
      label: "Evidence Bar",
      minLabel: "Exploratory",
      maxLabel: "Proven-now",
      description: "How strongly to prefer concepts with more verification and deployment maturity.",
      defaultValue: 70
    },
    {
      key: "costPressure",
      label: "Budget Pressure",
      minLabel: "Performance first",
      maxLabel: "Budget disciplined",
      description: "How much capex and complexity pressure should shape the recommendation.",
      defaultValue: 45
    },
    {
      key: "dexterityPriority",
      label: "Dexterity Bias",
      minLabel: "Coverage/throughput",
      maxLabel: "Delicate handling",
      description: "Whether the mission values selective harvest finesse over field throughput.",
      defaultValue: 62
    },
    {
      key: "ruggednessNeed",
      label: "Ruggedness Need",
      minLabel: "Controlled site",
      maxLabel: "Harsh outdoor use",
      description: "How much weather, mud, slope, and recovery behavior should dominate architecture.",
      defaultValue: 48
    }
  ];

  const VARIANT_TRAITS = {
    variant_market_core: {
      budget: 0.15,
      dexterity: 0.65,
      ruggedness: 0.2,
      evidence: 0.95,
      profile: "baseline"
    },
    variant_rugged_service: {
      budget: -0.35,
      dexterity: 0.1,
      ruggedness: 1,
      evidence: 0.55,
      profile: "service"
    },
    variant_greenhouse_aisle: {
      budget: -0.15,
      dexterity: 0.9,
      ruggedness: -0.45,
      evidence: 0.5,
      profile: "protected"
    },
    variant_home_assistant: {
      budget: 0.95,
      dexterity: 0.45,
      ruggedness: -0.7,
      evidence: 0.3,
      profile: "consumer"
    },
    variant_perennial_canopy: {
      budget: -0.55,
      dexterity: 0.25,
      ruggedness: 0.8,
      evidence: 0.2,
      profile: "canopy"
    },
    variant_broadacre_field: {
      budget: -0.45,
      dexterity: -0.9,
      ruggedness: 0.95,
      evidence: -0.1,
      profile: "field"
    }
  };

  const FIT_WEIGHTS = {
    primary: 5,
    good: 3.5,
    conditional: 1.4,
    poor: -1,
    not_recommended: -4
  };

  const EMPHASIS_WEIGHTS = {
    core: 3,
    secondary: 1.25
  };

  const elements = {
    loadStatus: document.getElementById("loadStatus"),
    presetGrid: document.getElementById("presetGrid"),
    assumptionControls: document.getElementById("assumptionControls"),
    sliderControls: document.getElementById("sliderControls"),
    missionBrief: document.getElementById("missionBrief"),
    topProfiles: document.getElementById("topProfiles"),
    variantCards: document.getElementById("variantCards"),
    frontierChart: document.getElementById("frontierChart"),
    tensionList: document.getElementById("tensionList"),
    counterfactualList: document.getElementById("counterfactualList"),
    consequenceList: document.getElementById("consequenceList"),
    verificationList: document.getElementById("verificationList"),
    evidenceLens: document.getElementById("evidenceLens"),
    resetStateButton: document.getElementById("resetStateButton"),
    shareStateButton: document.getElementById("shareStateButton"),
    dataFileInput: document.getElementById("dataFileInput")
  };

  const state = {
    data: null,
    selectedAssumptions: {},
    sliders: Object.fromEntries(SLIDER_CONFIG.map((slider) => [slider.key, slider.defaultValue])),
    activePresetId: DEFAULT_PRESET_ID,
    exportOrigin: "bundled"
  };

  document.addEventListener("DOMContentLoaded", init);

  async function init() {
    bindBaseEvents();
    const hydrated = hydrateStateFromHash();
    let data;
    try {
      const response = await fetch(DEFAULT_EXPORT_URL);
      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }
      data = await response.json();
    } catch (error) {
      elements.loadStatus.textContent = "Could not auto-load export. Use a local web server or load the JSON file manually.";
      elements.loadStatus.classList.add("chip-warning");
      return;
    }

    try {
      setData(data, hydrated ? "shared-state" : "bundled");
      if (!hydrated) {
        applyPreset(DEFAULT_PRESET_ID);
      } else {
        renderAll();
      }
    } catch (error) {
      console.error(error);
      elements.loadStatus.textContent = "The shared scenario state was invalid, so the cockpit recovered with a safe default.";
      elements.loadStatus.classList.add("chip-warning");
      state.selectedAssumptions = {};
      state.activePresetId = DEFAULT_PRESET_ID;
      state.sliders = Object.fromEntries(SLIDER_CONFIG.map((slider) => [slider.key, slider.defaultValue]));
      applyPreset(DEFAULT_PRESET_ID);
    }
  }

  function bindBaseEvents() {
    elements.resetStateButton.addEventListener("click", () => {
      if (!state.data) {
        return;
      }
      state.selectedAssumptions = {};
      state.sliders = Object.fromEntries(SLIDER_CONFIG.map((slider) => [slider.key, slider.defaultValue]));
      state.activePresetId = DEFAULT_PRESET_ID;
      applyPreset(DEFAULT_PRESET_ID);
    });

    elements.shareStateButton.addEventListener("click", async () => {
      const shareUrl = buildShareUrl();
      try {
        await navigator.clipboard.writeText(shareUrl);
        elements.loadStatus.textContent = "Share link copied to clipboard.";
      } catch (error) {
        elements.loadStatus.textContent = "Copy failed. The shareable state is in the address bar hash.";
      }
    });

    elements.dataFileInput.addEventListener("change", async (event) => {
      const [file] = event.target.files || [];
      if (!file) {
        return;
      }
      try {
        const text = await file.text();
        const data = JSON.parse(text);
        setData(data, "uploaded");
        if (!hydrateStateFromHash()) {
          applyPreset(DEFAULT_PRESET_ID);
        } else {
          renderAll();
        }
      } catch (error) {
        elements.loadStatus.textContent = "That file could not be parsed as the knowledge export JSON.";
      }
    });
  }

  function setData(data, origin) {
    state.data = buildIndexes(data);
    state.exportOrigin = origin;
    sanitizeState();
    elements.loadStatus.textContent = `Knowledge export loaded from ${origin === "uploaded" ? "uploaded file" : "workspace export"}.`;
    renderAll();
  }

  function buildIndexes(data) {
    const mapById = (items) => new Map(items.map((item) => [item.id, item]));
    const groupBy = (items, key) => {
      const output = new Map();
      items.forEach((item) => {
        const bucketKey = item[key];
        if (!output.has(bucketKey)) {
          output.set(bucketKey, []);
        }
        output.get(bucketKey).push(item);
      });
      return output;
    };

    const indexes = {
      raw: data,
      assumptionDimensions: [...data.assumption_dimensions].sort((a, b) => a.name.localeCompare(b.name)),
      assumptionValuesByDimension: groupBy(data.assumption_values, "dimension_id"),
      assumptionValueById: mapById(data.assumption_values),
      usageProfileById: mapById(data.usage_profiles),
      robotVariantById: mapById(data.robot_variants),
      profileAssumptionsByProfile: groupBy(data.usage_profile_assumptions, "usage_profile_id"),
      profileImpactsByProfile: groupBy(data.usage_profile_impacts, "usage_profile_id"),
      profileFitByVariant: groupBy(data.variant_profile_fit, "variant_id"),
      profileFitByProfile: groupBy(data.variant_profile_fit, "usage_profile_id"),
      variantChangesByVariant: groupBy(data.variant_design_changes, "variant_id"),
      maturityByEntityKey: new Map(),
      citationsByEntityKey: new Map(),
      componentCitationsByComponentId: groupBy(data.component_citations, "component_id"),
      sourceById: mapById(data.sources),
      verificationByRequirement: groupBy(
        data.verification_requirements.filter((item) => item.entity_type === "requirement"),
        "entity_id"
      ),
      entityNameLookup: new Map()
    };

    data.subsystems.forEach((item) => indexes.entityNameLookup.set(`subsystem:${item.id}`, item.name));
    data.parameters.forEach((item) => indexes.entityNameLookup.set(`parameter:${item.id}`, item.name));
    data.options.forEach((item) => indexes.entityNameLookup.set(`option:${item.id}`, item.name));
    data.components.forEach((item) => indexes.entityNameLookup.set(`component:${item.id}`, item.name));
    data.requirements.forEach((item) => indexes.entityNameLookup.set(`requirement:${item.id}`, item.title));
    data.operating_modes.forEach((item) => indexes.entityNameLookup.set(`operating_mode:${item.id}`, item.name));
    data.review_findings.forEach((item) => indexes.entityNameLookup.set(`review_finding:${item.id}`, item.summary));

    data.entity_tags.forEach((item) => indexes.entityNameLookup.set(`tag:${item.tag_id}`, item.tag_id));

    data.maturity_assessments.forEach((item) => {
      const key = `${item.entity_type}:${item.entity_id}`;
      if (!indexes.maturityByEntityKey.has(key)) {
        indexes.maturityByEntityKey.set(key, []);
      }
      indexes.maturityByEntityKey.get(key).push(item);
    });

    data.citations.forEach((item) => {
      const key = `${item.entity_type}:${item.entity_id}`;
      if (!indexes.citationsByEntityKey.has(key)) {
        indexes.citationsByEntityKey.set(key, []);
      }
      indexes.citationsByEntityKey.get(key).push(item);
    });

    buildMaturitySummaries(data).forEach((item) => {
      indexes.maturityByEntityKey.set(`summary:${item.entity_type}:${item.entity_id}`, item);
    });

    indexes.sortedProfiles = [...data.usage_profiles].sort((a, b) => a.name.localeCompare(b.name));
    indexes.sortedVariants = [...data.robot_variants].sort((a, b) => a.name.localeCompare(b.name));
    indexes.profileIds = new Set(indexes.sortedProfiles.map((item) => item.id));
    indexes.dimensionIds = new Set(indexes.assumptionDimensions.map((item) => item.id));

    return indexes;
  }

  function sanitizeState() {
    if (!state.data) {
      return;
    }

    const sanitizedAssumptions = {};
    Object.entries(state.selectedAssumptions).forEach(([dimensionId, valueId]) => {
      if (!state.data.dimensionIds.has(dimensionId)) {
        return;
      }
      const value = state.data.assumptionValueById.get(valueId);
      if (!value || value.dimension_id !== dimensionId) {
        return;
      }
      sanitizedAssumptions[dimensionId] = valueId;
    });
    state.selectedAssumptions = sanitizedAssumptions;

    SLIDER_CONFIG.forEach((slider) => {
      state.sliders[slider.key] = parseSliderValue(state.sliders[slider.key], slider.defaultValue);
    });

    if (state.activePresetId && !state.data.profileIds.has(state.activePresetId)) {
      state.activePresetId = null;
    }
  }

  function buildMaturitySummaries(data) {
    const grouped = new Map();
    data.maturity_assessments.forEach((item) => {
      const key = `${item.entity_type}:${item.entity_id}`;
      if (!grouped.has(key)) {
        grouped.set(key, []);
      }
      grouped.get(key).push(item);
    });

    return [...grouped.entries()].map(([key, items]) => {
      const [entityType, entityId] = key.split(":");
      const scores = Object.fromEntries(items.map((item) => [item.maturity_dimension_id, Number(item.score)]));
      const values = Object.values(scores);
      const average = values.length ? (values.reduce((sum, value) => sum + value, 0) / values.length) : 0;
      const minimum = values.length ? Math.min(...values) : 0;
      const limitingDimensions = items
        .filter((item) => Number(item.score) === minimum)
        .map((item) => dimensionLabel(item.maturity_dimension_id))
        .join(", ");
      return {
        entity_type: entityType,
        entity_id: entityId,
        entity_name: entityType === "usage_profile"
          ? data.usage_profiles.find((item) => item.id === entityId)?.name
          : data.robot_variants.find((item) => item.id === entityId)?.name,
        average_score: Number(average.toFixed(1)),
        minimum_score: minimum,
        concept_score: scores.md_concept ?? null,
        architecture_score: scores.md_architecture ?? null,
        verification_score: scores.md_verification ?? null,
        procurement_score: scores.md_procurement ?? null,
        deployment_score: scores.md_deployment ?? null,
        overall_band: maturityBand(average),
        limiting_dimensions: limitingDimensions || "None"
      };
    });
  }

  function dimensionLabel(id) {
    const labels = {
      md_concept: "Concept Maturity",
      md_architecture: "Architecture Maturity",
      md_verification: "Verification Maturity",
      md_procurement: "Procurement Maturity",
      md_deployment: "Deployment Maturity"
    };
    return labels[id] || id;
  }

  function maturityBand(score) {
    if (score >= 3) {
      return "architected";
    }
    if (score >= 1.8) {
      return "framed";
    }
    return "exploratory";
  }

  function renderAll() {
    if (!state.data) {
      return;
    }
    renderPresetGrid();
    renderAssumptionControls();
    renderSliderControls();
    const analysis = analyzeScenario();
    renderMissionBrief(analysis);
    renderTopProfiles(analysis);
    renderVariantCards(analysis);
    renderFrontier(analysis);
    renderTensions(analysis);
    renderCounterfactuals(analysis);
    renderConsequences(analysis);
    renderVerification(analysis);
    renderEvidenceLens(analysis);
    updateHash();
  }

  function renderPresetGrid() {
    const html = state.data.sortedProfiles.map((profile) => {
      const active = state.activePresetId === profile.id ? "active" : "";
      return `
        <button class="preset-card ${active}" type="button" data-profile-id="${profile.id}">
          <h4>${escapeHtml(profile.name)}</h4>
          <p>${escapeHtml(profile.primary_value_case)}</p>
        </button>
      `;
    }).join("");
    elements.presetGrid.innerHTML = html;
    elements.presetGrid.querySelectorAll("[data-profile-id]").forEach((button) => {
      button.addEventListener("click", () => applyPreset(button.dataset.profileId));
    });
  }

  function renderAssumptionControls() {
    const html = state.data.assumptionDimensions.map((dimension) => {
      const values = state.data.assumptionValuesByDimension.get(dimension.id) || [];
      const selectedId = state.selectedAssumptions[dimension.id] || "";
      const selectedValue = selectedId ? state.data.assumptionValueById.get(selectedId) : null;
      return `
        <div class="assumption-card">
          <label for="select-${dimension.id}">
            <strong>${escapeHtml(dimension.name)}</strong>
            <span class="meta-chip">${selectedValue ? "Set" : "Open"}</span>
          </label>
          <p class="dimension-copy">${escapeHtml(dimension.description)}</p>
          <select id="select-${dimension.id}" data-dimension-id="${dimension.id}">
            <option value="">Leave open</option>
            ${values.map((value) => `
              <option value="${value.id}" ${value.id === selectedId ? "selected" : ""}>${escapeHtml(value.name)}</option>
            `).join("")}
          </select>
          <p class="value-summary">${escapeHtml(selectedValue ? selectedValue.implications_summary : "Unspecified dimensions keep the scenario flexible and increase ambiguity.")}</p>
        </div>
      `;
    }).join("");
    elements.assumptionControls.innerHTML = html;
    elements.assumptionControls.querySelectorAll("select[data-dimension-id]").forEach((select) => {
      select.addEventListener("change", (event) => {
        const dimensionId = event.target.dataset.dimensionId;
        const valueId = event.target.value;
        state.selectedAssumptions[dimensionId] = valueId || "";
        state.activePresetId = null;
        renderAll();
      });
    });
  }

  function renderSliderControls() {
    const html = SLIDER_CONFIG.map((slider) => {
      const value = state.sliders[slider.key];
      return `
        <div class="slider-card">
          <div class="slider-label-row">
            <strong>${escapeHtml(slider.label)}</strong>
            <span class="meta-chip">${value}</span>
          </div>
          <p class="dimension-copy">${escapeHtml(slider.description)}</p>
          <input
            type="range"
            min="0"
            max="100"
            step="1"
            value="${value}"
            data-slider-key="${slider.key}"
            aria-label="${escapeHtml(slider.label)}"
          >
          <div class="slider-meta">
            <span>${escapeHtml(slider.minLabel)}</span>
            <span>${escapeHtml(slider.maxLabel)}</span>
          </div>
        </div>
      `;
    }).join("");
    elements.sliderControls.innerHTML = html;
    elements.sliderControls.querySelectorAll("input[data-slider-key]").forEach((input) => {
      input.addEventListener("input", (event) => {
        const key = event.target.dataset.sliderKey;
        state.sliders[key] = Number(event.target.value);
        renderAll();
      });
    });
  }

  function applyPreset(profileId) {
    if (!state.data) {
      return;
    }
    const assumptions = state.data.profileAssumptionsByProfile.get(profileId) || [];
    const selection = {};
    assumptions.forEach((link) => {
      const assumptionValue = state.data.assumptionValueById.get(link.assumption_value_id);
      if (!assumptionValue) {
        return;
      }
      if (link.emphasis === "core" || !selection[assumptionValue.dimension_id]) {
        selection[assumptionValue.dimension_id] = assumptionValue.id;
      }
    });
    state.selectedAssumptions = selection;
    state.activePresetId = profileId;
    renderAll();
  }

  function analyzeScenario(overrideSelection, options = {}) {
    const { computeCounterfactuals = true } = options;
    const selectedAssumptions = overrideSelection || state.selectedAssumptions;
    const selectedEntries = Object.entries(selectedAssumptions)
      .filter(([, valueId]) => valueId)
      .map(([dimensionId, valueId]) => ({
        dimensionId,
        valueId,
        value: state.data.assumptionValueById.get(valueId),
        dimension: state.data.assumptionDimensions.find((item) => item.id === dimensionId)
      }))
      .filter((entry) => entry.value && entry.dimension);

    const profileScores = state.data.sortedProfiles.map((profile) => {
      const profileAssumptions = state.data.profileAssumptionsByProfile.get(profile.id) || [];
      const byDimension = new Map(
        profileAssumptions
          .map((item) => {
            const value = state.data.assumptionValueById.get(item.assumption_value_id);
            return value ? [value.dimension_id, { link: item, value }] : null;
          })
          .filter(Boolean)
      );

      let rawScore = 0;
      let matchedWeight = 0;
      let penaltyWeight = 0;
      const matches = [];
      const mismatches = [];

      selectedEntries.forEach((entry) => {
        const profileEntry = byDimension.get(entry.dimensionId);
        if (!profileEntry) {
          return;
        }
        const weight = EMPHASIS_WEIGHTS[profileEntry.link.emphasis] || 1;
        if (profileEntry.value.id === entry.valueId) {
          rawScore += weight * 3;
          matchedWeight += weight;
          matches.push({
            dimension: entry.dimension.name,
            value: entry.value.name,
            note: profileEntry.link.note
          });
        } else {
          rawScore -= weight * 1.6;
          penaltyWeight += weight;
          mismatches.push({
            dimension: entry.dimension.name,
            selected: entry.value.name,
            expected: profileEntry.value.name,
            note: profileEntry.link.note
          });
        }
      });

      const coverage = selectedEntries.length ? matchedWeight / (matchedWeight + penaltyWeight + 0.001) : 0.5;
      const confidence = selectedEntries.length ? clamp(coverage, 0, 1) : 0.42;
      const summary = state.data.maturityByEntityKey.get(`summary:usage_profile:${profile.id}`);
      return {
        profile,
        rawScore,
        coverage,
        confidence,
        matches,
        mismatches,
        summary
      };
    }).sort((a, b) => b.rawScore - a.rawScore);

    const topProfiles = profileScores.slice(0, 3);
    const topProfile = topProfiles[0];
    const profileAffinity = deriveProfileAffinity(topProfiles);
    const variantScores = state.data.sortedVariants.map((variant) => {
      const fitLinks = state.data.profileFitByVariant.get(variant.id) || [];
      const fitLookup = new Map(fitLinks.map((item) => [item.usage_profile_id, item]));
      const fitScore = topProfiles.reduce((sum, profileResult) => {
        const fit = fitLookup.get(profileResult.profile.id);
        return sum + ((profileAffinity.get(profileResult.profile.id) || 0) * (FIT_WEIGHTS[fit?.fit_rating] || -2));
      }, 0);
      const maturity = state.data.maturityByEntityKey.get(`summary:variant:${variant.id}`);
      const maturityAverage = Number(maturity?.average_score || 0);
      const traits = VARIANT_TRAITS[variant.id] || { budget: 0, dexterity: 0, ruggedness: 0, evidence: 0 };
      const sliderSignal = {
        evidence: normalizeSlider(state.sliders.evidencePriority) * traits.evidence * 2.2,
        budget: normalizeSlider(state.sliders.costPressure) * traits.budget * 1.7,
        dexterity: normalizeSlider(state.sliders.dexterityPriority) * traits.dexterity * 1.9,
        ruggedness: normalizeSlider(state.sliders.ruggednessNeed) * traits.ruggedness * 1.8
      };
      const scenarioBonus = computeScenarioTraitBonus(selectedEntries, variant.id);
      const totalScore = (fitScore * 14) + (maturityAverage * 8) +
        sliderSignal.evidence + sliderSignal.budget + sliderSignal.dexterity + sliderSignal.ruggedness + scenarioBonus;

      return {
        variant,
        totalScore,
        fitScore,
        maturity,
        maturityAverage,
        topFit: fitLookup.get(topProfile?.profile.id),
        fitLookup,
        sliderSignal,
        scenarioBonus
      };
    }).sort((a, b) => b.totalScore - a.totalScore);

    const topVariant = variantScores[0];
    const tensions = deriveTensions(selectedEntries, profileScores, topVariant, topProfile);
    const counterfactuals = computeCounterfactuals ? deriveCounterfactuals(selectedEntries, topVariant) : [];

    return {
      selectedEntries,
      profileScores,
      topProfiles,
      topProfile,
      profileAffinity,
      variantScores,
      topVariant,
      tensions,
      counterfactuals
    };
  }

  function deriveProfileAffinity(topProfiles) {
    const values = topProfiles.map((item) => Math.exp(item.rawScore / 6));
    const total = values.reduce((sum, value) => sum + value, 0) || 1;
    const output = new Map();
    topProfiles.forEach((item, index) => {
      output.set(item.profile.id, values[index] / total);
    });
    return output;
  }

  function computeScenarioTraitBonus(selectedEntries, variantId) {
    let bonus = 0;
    selectedEntries.forEach((entry) => {
      const valueId = entry.valueId;
      if (variantId === "variant_greenhouse_aisle" && ["asv_crop_greenhouse", "asv_loc_instrumented", "asv_task_delicate_harvest"].includes(valueId)) {
        bonus += 3.1;
      }
      if (variantId === "variant_market_core" && ["asv_crop_permanent_beds", "asv_scale_market", "asv_auto_supervised"].includes(valueId)) {
        bonus += 3;
      }
      if (variantId === "variant_rugged_service" && ["asv_terrain_muddy_daily", "asv_deploy_trailer", "asv_scale_small_farm"].includes(valueId)) {
        bonus += 2.8;
      }
      if (variantId === "variant_home_assistant" && ["asv_scale_home", "asv_econ_consumer", "asv_access_household_shared"].includes(valueId)) {
        bonus += 3.2;
      }
      if (variantId === "variant_perennial_canopy" && ["asv_crop_orchard_alleys", "asv_loc_canopy_occluded", "asv_terrain_rough_field"].includes(valueId)) {
        bonus += 3.1;
      }
      if (variantId === "variant_broadacre_field" && ["asv_crop_broadacre_rows", "asv_scale_large_farm", "asv_task_bulk_mechanical"].includes(valueId)) {
        bonus += 3.4;
      }
    });
    return bonus;
  }

  function deriveTensions(selectedEntries, profileScores, topVariant, topProfile) {
    const tensions = [];
    const runnerUp = profileScores[1];
    if (runnerUp && topProfile && (topProfile.rawScore - runnerUp.rawScore < 2.25)) {
      tensions.push({
        tone: "caution",
        title: "Scenario split across two product stories",
        body: `Your assumptions lean almost equally toward ${topProfile.profile.name} and ${runnerUp.profile.name}. That usually means the site or business model is asking one robot to satisfy two different operational logics.`
      });
    }

    if (topProfile?.mismatches?.length) {
      tensions.push({
        tone: "danger",
        title: "Matched profile still contains design contradictions",
        body: topProfile.mismatches.slice(0, 2).map((item) => `${item.dimension}: you chose ${item.selected}, while the profile expects ${item.expected}.`).join(" ")
      });
    }

    if (topVariant?.maturity?.minimum_score <= 1) {
      tensions.push({
        tone: "caution",
        title: "Recommendation is architected faster than it is verified",
        body: `${topVariant.variant.name} bottoms out at maturity score ${topVariant.maturity.minimum_score}. Its limiting dimensions are ${topVariant.maturity.limiting_dimensions.toLowerCase()}.`
      });
    }

    if (!selectedEntries.length) {
      tensions.push({
        tone: "positive",
        title: "Scenario is intentionally open",
        body: "With few assumptions locked in, the cockpit falls back toward the most mature baseline family. Add more constraints to reveal the fork logic."
      });
    }

    return tensions.slice(0, 4);
  }

  function deriveCounterfactuals(selectedEntries, topVariant) {
    const currentSelections = Object.fromEntries(selectedEntries.map((entry) => [entry.dimensionId, entry.valueId]));
    const candidates = [];

    state.data.assumptionDimensions.forEach((dimension) => {
      const currentValue = currentSelections[dimension.id];
      const values = state.data.assumptionValuesByDimension.get(dimension.id) || [];
      values.forEach((value) => {
        if (value.id === currentValue) {
          return;
        }
        const nextSelections = { ...currentSelections, [dimension.id]: value.id };
        const analysis = analyzeScenario(nextSelections, { computeCounterfactuals: false });
        if (!analysis.topVariant || !topVariant) {
          return;
        }
        const variantChanged = analysis.topVariant.variant.id !== topVariant.variant.id;
        const scoreDelta = analysis.topVariant.totalScore - topVariant.totalScore;
        if (!variantChanged && scoreDelta < 4) {
          return;
        }
        candidates.push({
          dimension: dimension.name,
          value: value.name,
          variant: analysis.topVariant.variant.name,
          profile: analysis.topProfile?.profile.name,
          scoreDelta,
          variantChanged,
          explanation: variantChanged
            ? `Switching ${dimension.name} to ${value.name} changes the recommendation to ${analysis.topVariant.variant.name}.`
            : `Switching ${dimension.name} to ${value.name} strengthens ${analysis.topVariant.variant.name} by ${scoreDelta.toFixed(1)} points.`
        });
      });
    });

    return candidates
      .sort((a, b) => Number(b.variantChanged) - Number(a.variantChanged) || b.scoreDelta - a.scoreDelta)
      .slice(0, 4);
  }

  function renderMissionBrief(analysis) {
    const profile = analysis.topProfile?.profile;
    const variant = analysis.topVariant?.variant;
    if (!profile || !variant) {
      elements.missionBrief.innerHTML = `<div class="empty-state">Load the knowledge export to generate a mission brief.</div>`;
      return;
    }

    const maturity = analysis.topVariant.maturity;
    elements.missionBrief.innerHTML = `
      <p class="panel-kicker">Mission Brief</p>
      <h3>${escapeHtml(variant.name)} for ${escapeHtml(profile.name)}</h3>
      <p>${escapeHtml(variant.primary_use_case)}</p>
      <div class="brief-grid">
        <div class="metric-chip">
          <span class="metric-value">${Math.round(analysis.topProfile.confidence * 100)}%</span>
          <span class="metric-caption">Profile match confidence</span>
        </div>
        <div class="metric-chip">
          <span class="metric-value">${maturity ? maturity.overall_band : "n/a"}</span>
          <span class="metric-caption">Maturity band</span>
        </div>
        <div class="metric-chip">
          <span class="metric-value">${Math.round(analysis.topVariant.fitScore * 20)}</span>
          <span class="metric-caption">Fit intensity</span>
        </div>
      </div>
      <div class="chip-row">
        ${analysis.selectedEntries.slice(0, 6).map((entry) => `<span class="chip">${escapeHtml(entry.value.name)}</span>`).join("")}
      </div>
    `;
  }

  function renderTopProfiles(analysis) {
    if (!analysis.topProfiles.length) {
      elements.topProfiles.innerHTML = `<div class="empty-state">No profile match yet.</div>`;
      return;
    }
    elements.topProfiles.innerHTML = analysis.topProfiles.map((result, index) => {
      const percent = Math.max(8, Math.round(result.confidence * 100));
      const summary = result.summary;
      return `
        <article class="profile-card">
          <div class="profile-headline">
            <div>
              <h4>${index === 0 ? "Best Profile Match" : `Alternative ${index}`}: ${escapeHtml(result.profile.name)}</h4>
              <p>${escapeHtml(result.profile.description)}</p>
            </div>
            <div class="score-pill">${percent}%</div>
          </div>
          <div class="match-bar"><div class="match-fill" style="width:${percent}%"></div></div>
          <div class="metric-grid">
            <div class="metric-card">
              <strong>${result.matches.length}</strong>
              <span class="metric-caption">Matched assumptions</span>
            </div>
            <div class="metric-card">
              <strong>${result.mismatches.length}</strong>
              <span class="metric-caption">Contradictions</span>
            </div>
            <div class="metric-card">
              <strong>${summary ? summary.average_score : "n/a"}</strong>
              <span class="metric-caption">Average maturity</span>
            </div>
          </div>
          <div class="chip-row">
            ${result.matches.slice(0, 4).map((match) => `<span class="chip chip-primary">${escapeHtml(match.value)}</span>`).join("")}
            ${result.mismatches.slice(0, 2).map((mismatch) => `<span class="chip chip-warning">${escapeHtml(mismatch.dimension)}</span>`).join("")}
          </div>
        </article>
      `;
    }).join("");
  }

  function renderVariantCards(analysis) {
    if (!analysis.variantScores.length) {
      elements.variantCards.innerHTML = `<div class="empty-state">No variant recommendation yet.</div>`;
      return;
    }
    elements.variantCards.innerHTML = analysis.variantScores.slice(0, 3).map((result, index) => {
      const fitRating = result.topFit?.fit_rating || "unknown";
      const maturity = result.maturity;
      return `
        <article class="variant-card">
          <div class="variant-headline">
            <div>
              <h4>${index === 0 ? "Recommended Family" : `Runner-up ${index}`}: ${escapeHtml(result.variant.name)}</h4>
              <p>${escapeHtml(result.variant.architecture_summary)}</p>
            </div>
            <div class="score-pill">${fitRating.replace("_", " ")}</div>
          </div>
          <div class="chip-row">
            <span class="chip chip-primary">${escapeHtml(result.variant.variant_class.replaceAll("_", " "))}</span>
            <span class="chip">${escapeHtml(result.variant.baseline_relation.replaceAll("_", " "))}</span>
            <span class="chip">${maturity ? escapeHtml(maturity.overall_band) : "unscored"}</span>
          </div>
          <div class="metric-grid">
            <div class="metric-card">
              <strong>${maturity ? maturity.concept_score : "n/a"}</strong>
              <span class="metric-caption">Concept</span>
            </div>
            <div class="metric-card">
              <strong>${maturity ? maturity.architecture_score : "n/a"}</strong>
              <span class="metric-caption">Architecture</span>
            </div>
            <div class="metric-card">
              <strong>${maturity ? maturity.verification_score : "n/a"}</strong>
              <span class="metric-caption">Verification</span>
            </div>
          </div>
          <p>${escapeHtml(result.topFit?.rationale || result.variant.description)}</p>
        </article>
      `;
    }).join("");
  }

  function renderFrontier(analysis) {
    const topVariants = analysis.variantScores.slice(0, 5);
    if (!topVariants.length) {
      elements.frontierChart.innerHTML = `<div class="empty-state">No frontier to render yet.</div>`;
      return;
    }
    const width = 700;
    const height = 300;
    const padding = { top: 28, right: 24, bottom: 34, left: 48 };
    const maturityRange = [0.8, 4.2];
    const fitRange = [-4.5, 5.8];
    const x = (value) => padding.left + ((value - maturityRange[0]) / (maturityRange[1] - maturityRange[0])) * (width - padding.left - padding.right);
    const y = (value) => height - padding.bottom - ((value - fitRange[0]) / (fitRange[1] - fitRange[0])) * (height - padding.top - padding.bottom);
    const bubbles = topVariants.map((result, index) => {
      const cx = x(Number(result.maturityAverage || 0));
      const cy = y(result.fitScore);
      const r = index === 0 ? 22 : 16;
      const color = index === 0 ? "#2e6f52" : "#a58132";
      return `
        <circle cx="${cx}" cy="${cy}" r="${r}" fill="${color}" fill-opacity="${index === 0 ? "0.92" : "0.72"}"></circle>
        <text class="bubble-label" x="${cx}" y="${cy - r - 8}" text-anchor="middle">${escapeHtml(shortenVariantName(result.variant.name))}</text>
      `;
    }).join("");

    elements.frontierChart.innerHTML = `
      <svg class="frontier-svg" viewBox="0 0 ${width} ${height}" role="img" aria-label="Variant frontier chart">
        <rect x="0" y="0" width="${width}" height="${height}" rx="18" fill="rgba(255,255,255,0.52)"></rect>
        <line x1="${padding.left}" y1="${height - padding.bottom}" x2="${width - padding.right}" y2="${height - padding.bottom}" stroke="rgba(31,47,40,0.2)"></line>
        <line x1="${padding.left}" y1="${padding.top}" x2="${padding.left}" y2="${height - padding.bottom}" stroke="rgba(31,47,40,0.2)"></line>
        <text class="axis-label" x="${width / 2}" y="${height - 8}" text-anchor="middle">Evidence maturity</text>
        <text class="axis-label" transform="translate(16 ${height / 2}) rotate(-90)" text-anchor="middle">Scenario fit</text>
        <text class="chart-annotation" x="${padding.left}" y="${padding.top - 8}">Higher and farther right is better</text>
        ${bubbles}
      </svg>
    `;
  }

  function renderTensions(analysis) {
    if (!analysis.tensions.length) {
      elements.tensionList.innerHTML = `<div class="empty-state">No major tensions detected.</div>`;
      return;
    }
    elements.tensionList.innerHTML = analysis.tensions.map((item) => `
      <article class="insight-card insight-tone-${item.tone}">
        <h4>${escapeHtml(item.title)}</h4>
        <p class="insight">${escapeHtml(item.body)}</p>
      </article>
    `).join("");
  }

  function renderCounterfactuals(analysis) {
    if (!analysis.counterfactuals.length) {
      elements.counterfactualList.innerHTML = `<div class="empty-state">Your current selections are already locally stable.</div>`;
      return;
    }
    elements.counterfactualList.innerHTML = analysis.counterfactuals.map((item) => `
      <article class="insight-card insight-tone-positive">
        <h4>${escapeHtml(item.dimension)} → ${escapeHtml(item.value)}</h4>
        <p class="insight">${escapeHtml(item.explanation)}</p>
        <div class="chip-row">
          <span class="chip chip-primary">${escapeHtml(item.variant)}</span>
          <span class="chip">${escapeHtml(item.profile || "No profile")}</span>
        </div>
      </article>
    `).join("");
  }

  function renderConsequences(analysis) {
    const topProfile = analysis.topProfile?.profile;
    const topVariant = analysis.topVariant?.variant;
    if (!topProfile || !topVariant) {
      elements.consequenceList.innerHTML = `<div class="empty-state">No consequence data yet.</div>`;
      return;
    }

    const profileImpacts = (state.data.profileImpactsByProfile.get(topProfile.id) || []).slice(0, 4);
    const variantChanges = (state.data.variantChangesByVariant.get(topVariant.id) || []).slice(0, 4);
    const combined = [
      ...profileImpacts.map((item) => ({ source: "Profile", item })),
      ...variantChanges.map((item) => ({ source: "Variant", item }))
    ];

    if (!combined.length) {
      elements.consequenceList.innerHTML = `<div class="empty-state">This recommendation does not expose explicit design deltas in the export.</div>`;
      return;
    }

    elements.consequenceList.innerHTML = combined.map(({ source, item }) => {
      const entityName = resolveEntityName(item.target_type, item.target_id);
      return `
        <article class="evidence-card">
          <div class="chip-row">
            <span class="chip chip-primary">${source}</span>
            <span class="chip">${escapeHtml(item.priority)}</span>
            <span class="chip">${escapeHtml(item.target_type.replace("_", " "))}</span>
          </div>
          <h4>${escapeHtml(entityName)}</h4>
          <p>${escapeHtml(item.summary)}</p>
          <p class="metric-caption">${escapeHtml(item.rationale)}</p>
        </article>
      `;
    }).join("");
  }

  function renderVerification(analysis) {
    const topVariant = analysis.topVariant?.variant;
    const topProfile = analysis.topProfile?.profile;
    if (!topVariant || !topProfile) {
      elements.verificationList.innerHTML = `<div class="empty-state">No verification view available.</div>`;
      return;
    }

    const requirements = [];
    const combined = [
      ...(state.data.profileImpactsByProfile.get(topProfile.id) || []),
      ...(state.data.variantChangesByVariant.get(topVariant.id) || [])
    ];

    combined.forEach((item) => {
      if (item.target_type === "requirement") {
        const tests = state.data.verificationByRequirement.get(item.target_id) || [];
        tests.forEach((test) => requirements.push(test));
      }
    });

    const unique = dedupeBy(requirements, (item) => item.id).slice(0, 5);
    const fallback = state.data.raw.verification_requirements
      .filter((item) => item.priority === "critical")
      .slice(0, 4);
    const selected = unique.length ? unique : fallback;

    elements.verificationList.innerHTML = selected.map((item) => `
      <article class="evidence-card">
        <div class="chip-row">
          <span class="chip chip-warning">${escapeHtml(item.status)}</span>
          <span class="chip">${escapeHtml(item.test_level)}</span>
          <span class="chip">${escapeHtml(item.verification_method.replace("_", " "))}</span>
        </div>
        <h4>${escapeHtml(item.id)}</h4>
        <p>${escapeHtml(item.acceptance_criteria)}</p>
        <p class="metric-caption">${escapeHtml(item.notes || "No extra notes.")}</p>
      </article>
    `).join("");
  }

  function renderEvidenceLens(analysis) {
    const topProfile = analysis.topProfile?.profile;
    const topVariant = analysis.topVariant?.variant;
    if (!topProfile || !topVariant) {
      elements.evidenceLens.innerHTML = `<div class="empty-state">No evidence lens available.</div>`;
      return;
    }

    const sourceIds = new Set();
    const combined = [
      ...(state.data.profileImpactsByProfile.get(topProfile.id) || []),
      ...(state.data.variantChangesByVariant.get(topVariant.id) || [])
    ];

    combined.slice(0, 8).forEach((item) => {
      if (item.target_type === "component") {
        const citations = state.data.componentCitationsByComponentId.get(item.target_id) || [];
        citations.forEach((citation) => sourceIds.add(citation.source_id));
      } else {
        const citations = state.data.citationsByEntityKey.get(`${item.target_type}:${item.target_id}`) || [];
        citations.forEach((citation) => sourceIds.add(citation.source_id));
      }
    });

    const sources = [...sourceIds]
      .map((sourceId) => state.data.sourceById.get(sourceId))
      .filter(Boolean)
      .slice(0, 6);

    if (!sources.length) {
      elements.evidenceLens.innerHTML = `
        <div class="empty-state">
          The current consequence set does not map directly to cited entities in the export. The cockpit is still using traceable profile, fit, and maturity records.
        </div>
      `;
      return;
    }

    elements.evidenceLens.innerHTML = sources.map((source) => `
      <article class="evidence-card">
        <h4>${escapeHtml(source.id)} · ${escapeHtml(source.title)}</h4>
        <p>${escapeHtml(source.publisher || "Unknown publisher")} · ${escapeHtml(source.source_type || "source")}</p>
        <div class="source-grid">
          <a href="${escapeHtml(source.url)}" target="_blank" rel="noreferrer">Open source</a>
        </div>
      </article>
    `).join("");
  }

  function updateHash() {
    const params = new URLSearchParams();
    Object.entries(state.selectedAssumptions).forEach(([dimensionId, valueId]) => {
      if (valueId) {
        params.set(dimensionId, valueId);
      }
    });
    SLIDER_CONFIG.forEach((slider) => params.set(slider.key, String(state.sliders[slider.key])));
    if (state.activePresetId) {
      params.set("preset", state.activePresetId);
    }
    const nextHash = params.toString();
    if (window.location.hash.slice(1) !== nextHash) {
      history.replaceState(null, "", `${window.location.pathname}${window.location.search}#${nextHash}`);
    }
  }

  function hydrateStateFromHash() {
    const hash = window.location.hash.slice(1);
    if (!hash) {
      return false;
    }
    const params = new URLSearchParams(hash);
    let hasState = false;
    state.activePresetId = params.get("preset");
    SLIDER_CONFIG.forEach((slider) => {
      if (params.has(slider.key)) {
        state.sliders[slider.key] = params.get(slider.key);
        hasState = true;
      }
    });
    state.selectedAssumptions = {};
    params.forEach((value, key) => {
      if (SLIDER_CONFIG.some((slider) => slider.key === key) || key === "preset") {
        return;
      }
      state.selectedAssumptions[key] = value;
      hasState = true;
    });
    return hasState;
  }

  function buildShareUrl() {
    return `${window.location.origin}${window.location.pathname}${window.location.search}${window.location.hash}`;
  }

  function resolveEntityName(targetType, targetId) {
    return state.data.entityNameLookup.get(`${targetType}:${targetId}`) || targetId;
  }

  function dedupeBy(items, getKey) {
    const seen = new Set();
    return items.filter((item) => {
      const key = getKey(item);
      if (seen.has(key)) {
        return false;
      }
      seen.add(key);
      return true;
    });
  }

  function normalizeSlider(value) {
    return (Number(value) - 50) / 50;
  }

  function parseSliderValue(value, fallback) {
    const numeric = Number(value);
    if (!Number.isFinite(numeric)) {
      return fallback;
    }
    return clamp(numeric, 0, 100);
  }

  function shortenVariantName(name) {
    return name
      .replace("Platform", "")
      .replace("Specialist", "")
      .replace("System", "")
      .trim();
  }

  function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
  }

  function escapeHtml(value) {
    return String(value ?? "")
      .replaceAll("&", "&amp;")
      .replaceAll("<", "&lt;")
      .replaceAll(">", "&gt;")
      .replaceAll('"', "&quot;")
      .replaceAll("'", "&#39;");
  }
})();
