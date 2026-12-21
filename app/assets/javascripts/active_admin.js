//= require active_admin/base

(function() {
  function setupSearchableSelect(select) {
    if (select.dataset.searchableSelectReady === "true") return;
    select.dataset.searchableSelectReady = "true";

    var options = Array.prototype.map.call(select.options, function(option) {
      return {value: option.value, text: option.text};
    });

    var input = document.createElement("input");
    input.type = "search";
    input.className = "searchable-select-filter";
    input.placeholder = "Type to filter locations";
    input.autocomplete = "off";
    select.parentNode.insertBefore(input, select);

    input.addEventListener("input", function() {
      var query = input.value.trim().toLowerCase();
      var selectedValue = select.value;
      select.innerHTML = "";

      options.forEach(function(option) {
        var matches = !query || option.value === "" || option.text.toLowerCase().indexOf(query) !== -1;
        if (matches || option.value === selectedValue) {
          var element = document.createElement("option");
          element.value = option.value;
          element.text = option.text;
          if (option.value === selectedValue) element.selected = true;
          select.appendChild(element);
        }
      });
    });
  }

  function setupSearchableSelects() {
    document.querySelectorAll("select.searchable-select").forEach(setupSearchableSelect);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", setupSearchableSelects);
  } else {
    setupSearchableSelects();
  }
  document.addEventListener("turbo:load", setupSearchableSelects);
})();

