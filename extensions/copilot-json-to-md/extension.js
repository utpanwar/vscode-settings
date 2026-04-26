// Copilot JSON to Markdown — VS Code extension
// Converts the active editor's Copilot JSON array format into readable Markdown in-place.
// Works on unsaved/untitled tabs. Triggered via Command Palette: "Convert Copilot JSON to Markdown"

const vscode = require('vscode');

function activate(context) {
    const cmd = vscode.commands.registerCommand('copilotJsonToMd.convert', async () => {
        const editor = vscode.window.activeTextEditor;
        if (!editor) {
            vscode.window.showWarningMessage('No active editor');
            return;
        }

        const doc = editor.document;
        const raw = doc.getText();

        let text;
        try {
            const parsed = JSON.parse(raw);
            const items = Array.isArray(parsed) ? parsed : [parsed];
            const parts = items
                .filter(item => item && typeof item.content === 'string')
                .map(item => item.content);
            if (parts.length === 0) {
                vscode.window.showWarningMessage('No "content" field found in JSON');
                return;
            }
            text = parts.join('\n');
        } catch {
            vscode.window.showErrorMessage('Active file is not valid JSON');
            return;
        }

        const fullRange = new vscode.Range(
            doc.positionAt(0),
            doc.positionAt(raw.length)
        );

        await editor.edit(editBuilder => {
            editBuilder.replace(fullRange, text);
        });

        await vscode.languages.setTextDocumentContentOptions?.(doc.uri, {}) ||
            vscode.languages.setTextDocumentLanguage(doc, 'markdown');

        vscode.window.showInformationMessage(`Converted (${text.length} chars)`);
    });

    context.subscriptions.push(cmd);
}

function deactivate() {}

module.exports = { activate, deactivate };
