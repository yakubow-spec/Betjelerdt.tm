<!DOCTYPE html>
<html lang="ru">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Betjelerdt.tm — Чат</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: system-ui, -apple-system, sans-serif; }
    body { background: #0f172a; color: #f8fafc; height: 100dvh; display: flex; flex-direction: column; }
    header { background: #1e293b; padding: 12px 16px; border-bottom: 1px solid #334155; display: flex; gap: 8px; flex-wrap: wrap; }
    header input { background: #0f172a; color: #fff; border: 1px solid #475569; border-radius: 8px; padding: 8px 10px; font-size: 14px; flex: 1; min-width: 120px; }
    #messages { flex: 1; overflow-y: auto; padding: 14px; display: flex; flex-direction: column; gap: 10px; }
    .msg { max-width: 82%; padding: 10px 12px; border-radius: 12px; background: #1e293b; border: 1px solid #334155; word-wrap: break-word; }
    .msg.mine { align-self: flex-end; background: #2563eb; border-color: #3b82f6; }
    .meta { font-size: 11px; opacity: 0.75; margin-bottom: 4px; }
    form { background: #1e293b; padding: 10px; border-top: 1px solid #334155; display: flex; gap: 8px; }
    form input { flex: 1; background: #0f172a; color: #fff; border: 1px solid #475569; border-radius: 10px; padding: 10px 12px; font-size: 15px; }
    form button { background: #2563eb; color: #fff; border: none; border-radius: 10px; padding: 0 16px; font-weight: 600; cursor: pointer; }
  </style>
</head>
<body>
  <header>
    <input id="nick" type="text" placeholder="Твоё имя" maxlength="24" />
    <input id="room" type="text" placeholder="Комната (например: main)" value="main" maxlength="24" />
  </header>

  <div id="messages"></div>

  <form id="chatForm">
    <input id="textInput" type="text" placeholder="Напиши сообщение..." autocomplete="off" required />
    <button type="submit">Отправить</button>
  </form>

  <script type="module">
    import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
    import { getDatabase, ref, push, onValue, query, limitToLast } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-database.js";

    const app = initializeApp({
      databaseURL: "https://planning-with-ai-e9684-default-rtdb.firebaseio.com/"
    });
    const db = getDatabase(app);

    const nickEl = document.getElementById("nick");
    const roomEl = document.getElementById("room");
    const messagesEl = document.getElementById("messages");
    const formEl = document.getElementById("chatForm");
    const inputEl = document.getElementById("textInput");

    nickEl.value = localStorage.getItem("chat_nick") || "";
    nickEl.addEventListener("input", () => localStorage.setItem("chat_nick", nickEl.value.trim()));

    let unsubscribe = null;

    function subscribeRoom() {
      if (unsubscribe) unsubscribe();
      const roomName = (roomEl.value.trim() || "main").replace(/[.#$[\]/]/g, "_");
      const q = query(ref(db, "rooms/" + roomName), limitToLast(100));
      messagesEl.innerHTML = "";

      unsubscribe = onValue(q, (snap) => {
        messagesEl.innerHTML = "";
        const myNick = nickEl.value.trim() || "Аноним";
        snap.forEach((child) => {
          const d = child.val();
          const div = document.createElement("div");
          div.className = "msg" + (d.author === myNick ? " mine" : "");
          div.innerHTML = `<div class="meta">${escapeHtml(d.author || "Аноним")}</div><div>${escapeHtml(d.text || "")}</div>`;
          messagesEl.appendChild(div);
        });
        messagesEl.scrollTop = messagesEl.scrollHeight;
      });
    }

    function escapeHtml(s) {
      return String(s).replace(/[&<>"']/g, (m) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[m]));
    }

    roomEl.addEventListener("change", subscribeRoom);
    subscribeRoom();

    formEl.addEventListener("submit", async (e) => {
      e.preventDefault();
      const text = inputEl.value.trim();
      if (!text) return;
      const author = nickEl.value.trim() || "Аноним";
      const roomName = (roomEl.value.trim() || "main").replace(/[.#$[\]/]/g, "_");

      await push(ref(db, "rooms/" + roomName), {
        author,
        text,
        ts: Date.now()
      });
      inputEl.value = "";
    });
  </script>
</body>
</html>
