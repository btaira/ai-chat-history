for (const button of document.querySelectorAll("[data-copy-message]")) {
    const source = button.previousElementSibling.querySelector("code");
    const label = button.textContent;
    button.addEventListener("click", async () => {
        try {
            await navigator.clipboard.writeText(source.textContent);
            button.textContent = button.dataset.copyMessage;
        } catch {
            const range = document.createRange();
            range.selectNodeContents(source);
            const selection = window.getSelection();
            selection.removeAllRanges();
            selection.addRange(range);
            button.textContent = "Text selected. Press Ctrl+C.";
        }
        window.setTimeout(() => { button.textContent = label; }, 3000);
    });
}
