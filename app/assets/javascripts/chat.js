document.addEventListener("DOMContentLoaded", () => {
  const form = document.getElementById("chat-form");
  if (!form) return;

  const input = document.getElementById("input");
  const messages = document.getElementById("messages");
  const fileInput = document.getElementById("pdfFile");
  const csrfToken = document
    .querySelector("meta[name='csrf-token']")
    ?.getAttribute("content");

  /* =========================
     💬 Add Message
     ========================= */
  function addMessage(text, sender) {
    const msg = document.createElement("div");
    msg.className = `msg ${sender}`;

    msg.innerHTML = `
      <div class="avatar">${sender === "user" ? "🧑" : "🤖"}</div>
      <div class="bubble">${text}</div>
    `;

    messages.appendChild(msg);
    messages.scrollTop = messages.scrollHeight;
  }

  /* =========================
     ⏳ Typing Indicator
     ========================= */
  function showTyping() {
    if (document.getElementById("typing")) return;

    const div = document.createElement("div");
    div.id = "typing";
    div.className = "typing";
    div.textContent = "🤖 AI is typing...";
    messages.appendChild(div);
    messages.scrollTop = messages.scrollHeight;
  }

  function hideTyping() {
    document.getElementById("typing")?.remove();
  }

  /* =========================
     ✍️ Auto-grow textarea
     ========================= */
  input.addEventListener("input", () => {
    input.style.height = "auto";
    input.style.height = input.scrollHeight + "px";
  });

  input.focus();

  /* =========================
     🚀 Form Submit
     ========================= */
  form.addEventListener("submit", async (e) => {
    e.preventDefault();

    const text = input.value.trim();
    const file = fileInput.files[0];

    if (!text && !file) return;

    addMessage(text || "📄 PDF uploaded", "user");

    const formData = new FormData();
    if (text) formData.append("message", text);
    if (file) formData.append("pdf", file);

    input.value = "";
    fileInput.value = "";
    input.style.height = "auto";

    showTyping();

    try {
      const response = await fetch("/chat", {
        method: "POST",
        body: formData,
        headers: {
          "X-CSRF-Token": csrfToken,
          Accept: "application/json",
        },
      });

      const data = await response.json();
      hideTyping();

      addMessage(data.reply || "⚠️ No response from AI", "ai");
    } catch (error) {
      console.error(error);
      hideTyping();
      addMessage("⚠️ Something went wrong", "ai");
    }
  });

  /* =========================
     🌙 Theme persistence
     ========================= */
  if (localStorage.getItem("theme") === "dark") {
    document.body.classList.add("dark");
  }
});

/* =========================
   🌙 Dark Mode Toggle (GLOBAL)
   ========================= */
window.toggleTheme = function () {
  document.body.classList.toggle("dark");

  if (document.body.classList.contains("dark")) {
    localStorage.setItem("theme", "dark");
  } else {
    localStorage.setItem("theme", "light");
  }
};
