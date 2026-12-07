# 🏆 GitHub Copilot Enterprise, App, and CLI for Microsoft FTEs

A step-by-step guide for Microsoft full-time employees (FTEs) to activate a **GitHub Copilot Enterprise** license, install the **GitHub Copilot app**, **Visual Studio Code**, and **GitHub Copilot CLI**, and connect trusted **Model Context Protocol (MCP) servers** for tool-backed help.

> [!NOTE]
> Last verified: **December 4, 2026**. Product screens, available models, and enterprise policies change often. When this guide and the product disagree, follow the product prompt and the linked official documentation.

**Prefer a Word document?** Download [GHCP_Enterprise_Enablement.docx](GHCP_Enterprise_Enablement.docx). If it differs from this page, follow this page; it's the most current.

## What You'll Set Up

| Step | What you do | You're done when |
| --- | --- | --- |
| [1](#1-install-the-core-tools-with-winget) | Install PowerShell 7, Git, GitHub CLI, and VS Code with WinGet | Every tool prints a version number |
| [2](#2-create-and-secure-your-personal-github-account) | Create or reuse a personal GitHub account and turn on 2FA | 2FA or a passkey is active |
| [3](#3-activate-your-github-copilot-enterprise-license) | Link your Microsoft identity to GitHub, accept your Copilot seat, and bill usage to Microsoft Open Source | GitHub shows an active Copilot Enterprise license and **Usage billed to** shows **Microsoft Open Source** |
| [4](#4-install-the-github-copilot-app-and-copilot-cli) | Install the GitHub Copilot app (which brings Copilot CLI) | The app starts a session and `copilot --version` works |
| [5](#5-connect-github-copilot-to-vs-code) | Sign in to Copilot in VS Code | Copilot Chat answers a prompt |
| [6](#6-configure-mcp-servers-once-for-vs-code-and-copilot-cli) | Add Microsoft Learn, Context7, and the WorkIQ plugin **once** for both VS Code and Copilot CLI, with no `npx` | `copilot mcp list` and VS Code both show your servers |
| [7](#7-use-github-copilot-cli) | Sign in to Copilot CLI and test your MCP tools | A test prompt calls a documentation tool and WorkIQ |

> [!TIP]
> **Short on time?** [`setup.ps1`](#fast-path-automated-setup-with-setupps1) installs the tools and configures the MCP servers in one run. You still create your GitHub account, activate your license, and sign in yourself.

## Before You Start

You need:

- A Windows 10 or Windows 11 computer, or a [Microsoft Dev Box](#optional-use-a-microsoft-dev-box).
- Your Microsoft corporate identity and access to the internal account-linking sites used in [section 3](#3-activate-your-github-copilot-enterprise-license).
- A personal GitHub account. You can create one in [section 2](#2-create-and-secure-your-personal-github-account).
- Permission to install software. Some managed devices require administrator approval.
- **Windows Package Manager (WinGet)**. It ships with current versions of Windows 10 and 11 as part of App Installer. [Section 1](#1-install-the-core-tools-with-winget) shows how to check.

> [!TIP]
> Run the commands in this guide in **PowerShell 7 inside Windows Terminal** unless a code block says otherwise. Lines that start with `/` (for example, `/login`) are typed **inside** a Copilot CLI session, not at the PowerShell prompt.

Optional: [join the Microsoft AI community](https://aka.ms/garage/skillupai/viva) for peer support and events.

## Contents
<!-- no toc -->
- [What You'll Set Up](#what-youll-set-up)
- [Before You Start](#before-you-start)
- [Optional: Use a Microsoft Dev Box](#optional-use-a-microsoft-dev-box)
- [Fast Path: Automated Setup with setup.ps1](#fast-path-automated-setup-with-setupps1)
- [1. Install the Core Tools with WinGet](#1-install-the-core-tools-with-winget)
- [2. Create and Secure Your Personal GitHub Account](#2-create-and-secure-your-personal-github-account)
- [3. Activate Your GitHub Copilot Enterprise License](#3-activate-your-github-copilot-enterprise-license)
- [4. Install the GitHub Copilot App and Copilot CLI](#4-install-the-github-copilot-app-and-copilot-cli)
- [5. Connect GitHub Copilot to VS Code](#5-connect-github-copilot-to-vs-code)
- [6. Configure MCP Servers Once for VS Code and Copilot CLI](#6-configure-mcp-servers-once-for-vs-code-and-copilot-cli)
- [7. Use GitHub Copilot CLI](#7-use-github-copilot-cli)
- [8. Explore GitHub Copilot CLI](#8-explore-github-copilot-cli)
- [9. Join the Microsoft AI Community](#9-join-the-microsoft-ai-community)
- [10. Product Maker AI Workspace](#10-product-maker-ai-workspace)
- [Keep Everything Up to Date](#keep-everything-up-to-date)
- [Troubleshooting](#troubleshooting)
- [Valuable Resources](#valuable-resources)

---

## Optional: Use a Microsoft Dev Box

If your laptop is older, short on storage, or already working hard during GenAI-assisted work, consider setting up a Microsoft Dev Box first. A Dev Box is an always-on cloud workstation where VS Code, GitHub Copilot, terminal sessions, MCP servers, and automation run without taxing your local CPU, memory, storage, or battery. Because it lives in the cloud, it's available wherever you have an internet connection, whether you connect from your laptop, another device, the Windows App, or a browser.

Start here: [Microsoft Dev Box Enablement Guide](devbox-enablement.md)

---

## Fast Path: Automated Setup with setup.ps1

[`setup.ps1`](setup.ps1) runs the install and MCP steps of this guide for you. It always installs the latest versions, never uses `npx`, and is safe to run more than once.

| The script does this for you | You still do this yourself |
| --- | --- |
| Installs or updates PowerShell 7, Git, GitHub CLI, VS Code, the GitHub Copilot app, and Copilot CLI with WinGet ([sections 1](#1-install-the-core-tools-with-winget) and [4](#4-install-the-github-copilot-app-and-copilot-cli)) | Create and secure your personal GitHub account ([section 2](#2-create-and-secure-your-personal-github-account)) |
| Adds Microsoft Learn and Context7 to your personal Copilot MCP configuration ([section 6](#6-configure-mcp-servers-once-for-vs-code-and-copilot-cli)) | Link your accounts, activate your Copilot Enterprise license, and set **Usage billed to** ([section 3](#3-activate-your-github-copilot-enterprise-license)) |
| Installs the hosted WorkIQ plugin after you confirm its license terms ([section 6](#step-3-add-workiq-no-nodejs-or-npx)) | Sign in to the Copilot app, GitHub CLI, Copilot CLI, VS Code, and WorkIQ ([sections 4](#4-install-the-github-copilot-app-and-copilot-cli), [5](#5-connect-github-copilot-to-vs-code), and [7](#7-use-github-copilot-cli)) |
| Checks every tool and prints your next steps | Run the validation prompts ([section 6, Step 6](#step-6-validate-in-vs-code-and-copilot-cli)) |

### Run the script

Open **Windows PowerShell** or **PowerShell 7** as yourself (not as administrator), then run:

```powershell
# 1. Download the script to your Downloads folder
$script = Join-Path $env:USERPROFILE 'Downloads\setup.ps1'
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/dcodev1702/GitHub-Copilot-How-To/main/setup.ps1' -OutFile $script -UseBasicParsing

# 2. Review the script before you run it
notepad $script

# 3. Run it
Unblock-File -Path $script
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $script
```

Approve any Windows security prompts that installers show. When the script asks whether you accept the WorkIQ license terms, review them first; the script never accepts them for you. It saves a log file in your `%TEMP%` folder and prints its location at the end.

Already cloned this repository? Run `.\setup.ps1` from the repository folder instead.

| Option | What it does |
| --- | --- |
| `-IncludeNodeJs` | Also installs or updates Node.js LTS. The default setup doesn't need it. |
| `-SkipApps` | Skips the WinGet installs and only configures MCP servers and the WorkIQ plugin. |
| `-SkipMcp` | Skips the MCP server and WorkIQ plugin configuration. |
| `-SkipWorkIQ` | Skips the WorkIQ plugin. |

For example: `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File $script -IncludeNodeJs`

> [!IMPORTANT]
> If your organization's policy doesn't allow you to run scripts, don't try to work around it. Follow sections 1 through 7 instead; the script runs the same commands shown there.

> [!TIP]
> **Done when:** the script's final check shows `[OK]` for every tool and lists Microsoft Learn and Context7 as configured MCP servers. Then continue with the sign-in steps it prints.


---

## 1. Install the Core Tools with WinGet

### Check that WinGet is available

Open **Windows Terminal** and run:

```powershell
winget --version
```

If the command isn't recognized, install or update **App Installer** from the Microsoft Store, then open a new Terminal window and try again.

### Install PowerShell 7

```powershell
# Install PowerShell 7 (silent, non-interactive)
winget install --id Microsoft.PowerShell --exact --source winget --silent --accept-package-agreements --accept-source-agreements
```

> [!IMPORTANT]
> After PowerShell 7 installs, close **every** Windows Terminal window and open Terminal again. Until you do, **PowerShell** won't appear as a profile option.

Make **PowerShell 7** your default profile: **Windows Terminal** → **Settings** → **Startup** → **Default profile** → **PowerShell** → **Save**.

![PowerShell 7 selected as the default Windows Terminal profile](images/pwsh_7_terminal_defaultProfile.jpg)

![PowerShell 7 running in Windows Terminal](images/pwsh_7_terminal.jpg)

### Install Git, GitHub CLI, and VS Code

| Tool | WinGet ID | Why you need it |
| --- | --- | --- |
| Git for Windows | `Git.Git` | Version control. The Copilot app requires Git, and most repository workflows use it. |
| GitHub CLI (`gh`) | `GitHub.cli` | Work with GitHub from the terminal. Copilot CLI can also reuse its sign-in. |
| Visual Studio Code | `Microsoft.VisualStudioCode` | Code editor with GitHub Copilot built in. |

Install all three with one copy-and-paste. Open **PowerShell 7** and run:

```powershell
# Install Git, GitHub CLI, and VS Code (silent, non-interactive)
$packages = @(
    'Git.Git',
    'GitHub.cli',
    'Microsoft.VisualStudioCode'
)

foreach ($id in $packages) {
    Write-Host "Installing $id..." -ForegroundColor Cyan
    winget install --id $id --exact --source winget --silent --accept-package-agreements --accept-source-agreements
}
```

<details>
<summary>Prefer to install one tool at a time? Expand for individual commands.</summary>

```powershell
winget install --id Git.Git --exact --source winget --silent --accept-package-agreements --accept-source-agreements
winget install --id GitHub.cli --exact --source winget --silent --accept-package-agreements --accept-source-agreements
winget install --id Microsoft.VisualStudioCode --exact --source winget --silent --accept-package-agreements --accept-source-agreements
```

</details>

If a tool is already installed, WinGet detects it and upgrades it when a newer version is available.

<details>
<summary>Optional: Node.js LTS (not needed for the default setup)</summary>

This guide's default setup doesn't use Node.js or `npx`. Install Node.js LTS only if you need it for development or for the optional npm-based fallbacks in [section 6](#browser-automation-without-npx), and only if your device policy allows it.

```powershell
winget install --id OpenJS.NodeJS.LTS --exact --source winget --silent --accept-package-agreements --accept-source-agreements
```

</details>

### Verify the installs

Close **every** Windows Terminal window (a new tab doesn't pick up PATH changes), open Terminal again, and run:

```powershell
pwsh --version
git --version
gh --version
code --version
```

> [!TIP]
> **Done when:** every command above prints a version number and PowerShell 7 is your default Terminal profile.

---

## 2. Create and Secure Your Personal GitHub Account

> [!IMPORTANT]
> The Microsoft FTE licensing workflow in [section 3](#3-activate-your-github-copilot-enterprise-license) links this **personal** GitHub account to your Microsoft corporate identity. Protect it with a strong password and either two-factor authentication (2FA) or a passkey.

1. Create a [personal GitHub account](https://github.com/signup) if you don't already have one.
1. Turn on 2FA: **Profile picture → Settings → Password and authentication → Enable two-factor authentication**.
1. Choose your preferred method and store your recovery codes somewhere safe. See the [GitHub 2FA documentation](https://docs.github.com/en/authentication/securing-your-account-with-two-factor-authentication-2fa).
1. Optional: install **GitHub Mobile** on your phone and sign in.

![GitHub password and authentication settings with two-factor authentication enabled](images/GH_Enable_MFA.jpg)

> [!TIP]
> **Done when:** your personal GitHub account has 2FA or a passkey configured and your recovery codes are stored safely.

---

## 3. Activate Your GitHub Copilot Enterprise License

> [!CAUTION]
> This is the **critical step** in the Microsoft FTE GitHub Copilot Enterprise workflow. Finish it before you install the Copilot app or CLI.

![Overview of linking a Microsoft corporate identity to a personal GitHub account](images/GitHub_Copilot_Linking_Accounts.jpg)

### Link your Microsoft and GitHub accounts

1. Open the [Microsoft GitHub Copilot account-linking site](https://copilot.github.microsoft.com/).
1. Sign in with your Microsoft corporate identity when prompted.
1. Link the personal GitHub account you secured in [section 2](#2-create-and-secure-your-personal-github-account).
1. Accept the invitation, then select the green **Get Copilot** button.
1. When you're finished, your screen should match the overview image above.
1. Open the [Microsoft Open Source portal](https://repos.opensource.microsoft.com/link) and confirm that your accounts are linked.

![Confirmation page for linked Microsoft and GitHub accounts](images/GitHub_Copilot_Linking_Accounts_2.jpg)

### Confirm the license in GitHub

In GitHub, open **Profile → Settings → Billing and licensing → Licensing** and confirm that your Copilot Enterprise license appears.

![GitHub Copilot Enterprise license in GitHub billing and licensing settings](images/GHCP_Enterprise_License.jpg)

### Set Usage billed to Microsoft Open Source

With your accounts linked and your seat active, choose who pays for your Copilot usage. Until you do, Copilot in VS Code reports that you have no usage.

1. Open your GitHub Copilot settings at [github.com/settings/copilot](https://github.com/settings/copilot) (**Profile picture → Settings → Copilot**).
1. Under **Billing**, find **Usage billed to** (*Select who pays for your AI credits usage*).
1. Open the drop-down and select **Microsoft Open Source**.

![GitHub Copilot settings with Usage billed to set to Microsoft Open Source](images/GHCP-Billing_Settings.svg)

> [!CAUTION]
> **VS Code says you have no Copilot usage? Check this setting first.**
>
> If **Usage billed to** isn't set to **Microsoft Open Source**, signing in to VS Code with your personal GitHub account shows a message that you don't have Copilot usage available and that you should contact your organization's administrator for assistance. Before you contact anyone, return to [github.com/settings/copilot](https://github.com/settings/copilot), set **Usage billed to** to **Microsoft Open Source**, and then reload VS Code (`Ctrl+Shift+P` → **Developer: Reload Window**).

For more help, follow the [Microsoft walkthrough for GitHub Copilot and VS Code](https://github.com/mcaps-microsoft/Getting-Started-with-GitHub-Copilot-and-VSCode/blob/main/Getting_Started_with_GitHub_Copilot_and_VSCode.md).

> [!TIP]
> **Done when:** the Open Source portal confirms the account link, GitHub shows an active Copilot Enterprise license, and **Usage billed to** is set to **Microsoft Open Source**.

---

## 4. Install the GitHub Copilot App and Copilot CLI

### Names at a glance

Several GitHub tools have similar names. This guide installs the first three.

| Name | What it is | WinGet ID | How you open it |
| --- | --- | --- | --- |
| **GitHub Copilot app** | Desktop app for running Copilot agent sessions. Built on Copilot CLI. | `GitHub.CopilotApp` | **GitHub Copilot** in the Start menu |
| **GitHub Copilot CLI** | Copilot's agent in the terminal | `GitHub.Copilot` | `copilot` |
| **GitHub CLI** | GitHub's general command-line tool for repositories, issues, and pull requests | `GitHub.cli` | `gh` |
| **GitHub Desktop** | GitHub's Git client app. **Not used in this guide**, and it doesn't include Copilot. | `GitHub.GitHubDesktop` | **GitHub Desktop** in the Start menu |

### Where Copilot runs

GitHub Copilot runs in three places, and this guide sets up all three:

| Where | Best for |
| --- | --- |
| **GitHub Copilot app** (desktop) | Running several agent sessions in parallel, each on its own branch, and taking work from issue to pull request in one place |
| **GitHub Copilot CLI** (terminal) | Agentic help in the terminal: planning, editing files, running commands, and calling MCP tools |
| **VS Code** (editor) | Chat, agent mode, and inline suggestions while you write code |

### Option A (recommended): Install the GitHub Copilot app

The [GitHub Copilot app](https://docs.github.com/en/copilot/concepts/copilot-surfaces/github-copilot-app) is GitHub's desktop app for agent-driven development. It's built on GitHub Copilot CLI, and installing it also gives you the `copilot` command.

```powershell
# Install the GitHub Copilot app (silent, non-interactive)
winget install --id GitHub.CopilotApp --exact --source winget --silent --accept-package-agreements --accept-source-agreements
```

Prefer a browser download? Use the [GitHub Copilot download page](https://github.com/features/copilot).

1. Open **GitHub Copilot** from the Start menu.
1. Select **Sign in to GitHub** and sign in with the **personal GitHub account** linked in [section 3](#3-activate-your-github-copilot-enterprise-license).
1. When prompted, choose a repository or local folder to work in. You can skip this and add one later.
1. Confirm that the app recognizes your Copilot Enterprise license and shows a model selector.

![GitHub Copilot app signed in and ready for an agent session](images/GHCP_Desktop_Application.jpg)

Next, confirm that Copilot CLI is available. Close every Terminal window, open a new one, and run:

```powershell
copilot --version
```

If PowerShell reports that `copilot` isn't recognized, install the CLI on its own with Option B.

### Option B: Install Copilot CLI on its own

Use **one** of these methods:

| Method | Command | Notes |
| --- | --- | --- |
| WinGet (recommended on Windows) | `winget install --id GitHub.Copilot --exact --source winget` | Prerelease channel: `GitHub.Copilot.Prerelease` |
| GitHub CLI | `gh copilot` | The first time you run it, `gh` offers to install Copilot CLI, then launches it |
| npm | `npm install -g @github/copilot` | Requires Node.js 22 or later |

Then verify:

```powershell
copilot --version
```

### Sign in to GitHub CLI (recommended)

Signing in to `gh` lets you clone repositories and work with issues and pull requests from the terminal. Copilot CLI can also fall back to this sign-in when it has no login of its own.

```powershell
gh auth login --hostname github.com --git-protocol https --web
gh auth status
```

Sign in with the same **personal GitHub account** linked in [section 3](#3-activate-your-github-copilot-enterprise-license).

> [!NOTE]
> Your enterprise controls access with separate **GitHub Copilot app** and **Copilot CLI** policies. If the app or CLI says Copilot isn't available even though your license is active, a policy is blocking it, and you can't fix that on your PC. Return to the [account-linking site](https://copilot.github.microsoft.com/) and confirm your eligibility.

> [!TIP]
> **Done when:** the Copilot app accepts your linked personal GitHub account and can start a session, `copilot --version` prints a version, and `gh auth status` shows you're signed in.

---

## 5. Connect GitHub Copilot to VS Code

Current VS Code releases include GitHub Copilot, so there's no extension to install. You only need to sign in.

> [!NOTE]
> VS Code chat sessions run on a **harness**. Use the **Copilot** harness, which shares its runtime and MCP configuration with Copilot CLI and the Copilot app. The older **Local** harness is deprecated and will be removed in February 2027.

### Sign in

1. Open VS Code. If it asks whether you trust the folder, trust it. Copilot setup and agent tools don't run in Restricted Mode.
1. Select **Accounts** (the person icon in the Activity Bar) → **Sign in to use GitHub Copilot**. You can also select **Sign In** in the title bar or the Copilot icon in the Status Bar.
1. Choose **GitHub** and sign in with the **personal GitHub account** linked in [section 3](#3-activate-your-github-copilot-enterprise-license).
1. Confirm that the Copilot icon in the Status Bar shows an active status.

![VS Code Accounts menu used to sign in with GitHub](https://github.com/user-attachments/assets/5b7554c5-b423-498f-a779-0856933fd349)

### Verify Copilot Chat and the model selector

1. Open the Chat view with `Ctrl+Alt+I`, or select the chat icon near the top of VS Code.
1. Make sure **Copilot** is selected in the session target dropdown.
1. Open the model selector and confirm that it lists at least one model approved by your organization.
1. Send a simple prompt, such as `Explain what you can help me do in this workspace.`

![GitHub Copilot model selector in VS Code](images/GHCP_Model_Selection.jpg)

The model list varies by plan, enterprise policy, region, and rollout date, so treat the screenshot as an example. Seeing the model selector with at least one approved model is what matters.

> [!TIP]
> **Done when:** Copilot Chat answers a prompt and the model selector shows at least one model available to your account.

---

## 6. Configure MCP Servers Once for VS Code and Copilot CLI

MCP is an open standard that connects an AI model to external tools and data sources. In this guide:

- **Microsoft Learn** and **Context7** are remote documentation servers. There's nothing to install.
- **WorkIQ** connects Microsoft FTEs to authorized Microsoft 365 work context. It installs as a **hosted plugin**, so it doesn't need Node.js or `npx`.
- **Browser automation** uses the built-in browser tools in the Copilot app and VS Code. Playwright MCP is an optional fallback.

> [!NOTE]
> **No `npx` required.** Many corporate devices block `npx`. The default setup in this section uses only remote (HTTP) servers and a hosted plugin, so nothing is downloaded from npm. If you ran [`setup.ps1`](#fast-path-automated-setup-with-setupps1), Steps 2 and 3 are already done; continue with the WorkIQ sign-in in Step 3 and the checks in Step 6.

### How MCP configuration works now

VS Code, Copilot CLI, and the GitHub Copilot app now run on the same Copilot runtime, and they share **one personal MCP file**. Add a server once and it's available in VS Code (Copilot sessions) and Copilot CLI on the same machine.

| File | Format | Read by | Use it for |
| --- | --- | --- | --- |
| `%USERPROFILE%\.copilot\mcp-config.json` | `mcpServers` | Copilot CLI, and VS Code Copilot sessions (shown as **Copilot Global**) | **Your personal servers. This guide uses this file.** |
| `.mcp.json` at the repository root | `mcpServers` | Copilot CLI and VS Code Copilot sessions | Servers you want to share with a team through source control (never with secrets) |
| `.github/mcp.json` | `mcpServers` | Copilot CLI | Shared, committed repository configuration |
| `.vscode/mcp.json` or a VS Code profile `mcp.json` | `servers` | VS Code's **Local** harness only | **Don't use for new setups.** The Local harness is deprecated and will be removed in February 2027, and Copilot CLI no longer reads this file. |

**Plugins** are the other half of the picture. A plugin bundles MCP servers with skills and instructions. Plugins you install with Copilot CLI are stored in `%USERPROFILE%\.copilot\installed-plugins`, and VS Code discovers them automatically. Their servers don't appear in `mcp-config.json`.

> [!WARNING]
> An MCP server is code or a remote service that Copilot can call on your behalf. A local `stdio` server runs with your user permissions, and a remote server can receive any data included in tool requests. Install only servers and plugins from publishers you trust, and review the publisher, source, command or URL, and available tools before you approve them. WorkIQ can access Microsoft 365 work data permitted by your identity and tenant policy; use its results according to Microsoft data-handling requirements.

### Step 1: Confirm the prerequisites

Git for Windows was installed in [section 1](#1-install-the-core-tools-with-winget), and Copilot CLI in [section 4](#4-install-the-github-copilot-app-and-copilot-cli). Confirm they're available:

```powershell
git --version
copilot --version
```

### Step 2: Add the documentation servers

Pick **one** of these methods. They all write to the same `%USERPROFILE%\.copilot\mcp-config.json` file, so don't repeat a server with a second method.

#### Method A (fastest): Copy and paste the CLI commands

Run these in **PowerShell**, outside a Copilot session:

```powershell
# Microsoft Learn: official Microsoft documentation (remote, no sign-in)
copilot mcp add --transport http --tools "microsoft_docs_search,microsoft_code_sample_search,microsoft_docs_fetch" MicrosoftLearn https://learn.microsoft.com/api/mcp

# Context7: current library and framework documentation (remote, keyless)
copilot mcp add --transport http --tools "resolve-library-id,query-docs" Context7 https://mcp.context7.com/mcp
```

#### Method B: Use the VS Code interface

1. In the VS Code Chat view, make sure **Copilot** is selected in the session target dropdown.
1. Run **Chat: Open Customizations** from the Command Palette (`Ctrl+Shift+P`) and select **MCP Servers**.
1. Select **Add Server (+)** in the **User** group.
1. Choose **HTTP** and enter the server URL, for example `https://learn.microsoft.com/api/mcp` for Microsoft Learn.
1. Enter a unique server ID, such as `microsoftLearn`.
1. Select **Global** → **Copilot Global**. This writes to the shared personal file, so Copilot CLI sees the server too.
1. Review any trust request before you accept it.

![VS Code interface for adding and configuring MCP servers](images/GHCP_MCP_Selection.jpg)

#### Method C: Let Copilot set it up for you

Paste this prompt into Copilot Chat in VS Code or into a Copilot CLI session. It covers Steps 2 and 3, and it asks Copilot to explain security-sensitive actions and validate each server instead of silently editing configuration files.

```text
Use this README as the setup guide:
https://github.com/dcodev1702/GitHub-Copilot-How-To/blob/main/README.md

Start from section 6 and work one step at a time.

1. Verify Git for Windows and GitHub Copilot CLI, and offer to install missing
   tools with WinGet.
2. Ask before running an elevated command.
3. Do not use npx or install anything from npm. npx is blocked on our
   corporate devices.
4. Add Microsoft Learn and keyless Context7 to my personal Copilot
   configuration (%USERPROFILE%\.copilot\mcp-config.json, top-level
   "mcpServers") with copilot mcp add. Do not create or edit .vscode/mcp.json
   or a VS Code profile mcp.json.
5. Show me the WorkIQ license terms and ask me to accept them; do not accept
   them for me. Then install the hosted WorkIQ plugin with
   copilot plugin marketplace add microsoft/work-iq and
   copilot plugin install workiq@work-iq.
6. For the WorkIQ sign-in, use my Microsoft corporate identity through
   Microsoft Entra ID with Windows Web Account Manager or browser
   authentication, never device-code authentication.
7. If WorkIQ requires tenant admin consent, stop and show me the official
   tenant administrator enablement guide.
8. Before adding any server or plugin, show me its publisher, source,
   command or URL, and requested tools.
9. Never ask me to paste a secret into chat or write one into a configuration
   file. Use ${NAME} environment-variable references instead.
10. Validate with copilot mcp list, copilot plugin list, and a test tool call,
    show the available tools, and report any errors.

Do not configure Product Maker AI Workspace in section 10.
```

![Copilot Chat prompt used to configure MCP prerequisites and servers](images/MCP_Config_via_Prompt.jpg)

### Step 3: Add WorkIQ (no Node.js or npx)

WorkIQ and GitHub Copilot use separate identities. GitHub Copilot signs in with your linked **personal GitHub account**. WorkIQ signs in to Microsoft 365 through **Microsoft Entra ID** with your Microsoft corporate identity.

The WorkIQ plugin connects to a hosted WorkIQ endpoint, so there's no local server to run. Tenant consent and Microsoft 365 licensing still apply.

1. Review the [WorkIQ license terms](https://github.com/microsoft/work-iq/blob/main/LICENSE). Installing and using the plugin means you accept them.
1. Install the plugin. Run these in **PowerShell**:

   ```powershell
   copilot plugin marketplace add microsoft/work-iq
   copilot plugin install workiq@work-iq
   ```

   VS Code discovers plugins installed with Copilot CLI automatically and lists them under **Chat: Open Customizations** → **Plugins**. In the Copilot app, check **Customize** → **Plugins**; if WorkIQ isn't listed there, install it from the same marketplace.

   > Using VS Code without Copilot CLI? Select [**Install WorkIQ in VS Code**](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dmicrosoft%252Fwork-iq%26plugin%3Dworkiq) and confirm the prompts, or open **Chat: Open Customizations** → **Browse** → **Configure Marketplaces**, add `microsoft/work-iq`, and install **workiq**.

1. Sign in. The first time Copilot uses WorkIQ, it signs you in with Microsoft Entra ID. On Windows, Copilot uses Windows Web Account Manager (WAM), usually without a prompt; if asked, choose your Microsoft corporate account. To start or redo the sign-in in Copilot CLI, run `/mcp auth workiq` in a Copilot session. In VS Code, select **Authenticate** in the server's actions when it's offered.
1. If an administrator-consent dialog appears, follow the official [WorkIQ tenant administrator enablement guide](https://github.com/microsoft/work-iq/blob/main/ADMIN-INSTRUCTIONS.md). If you aren't a tenant administrator, send that guide to your administrator rather than trying another authentication method.

> [!IMPORTANT]
> Don't use device-code authentication, and don't paste tokens into chat or configuration files. Conditional Access and tenant consent policies still apply. The WorkIQ plugin includes read **and** write operations, so run `/mcp show workiq` in a Copilot session to review its tools, and approve consequential actions one at a time.

If you followed an earlier version of this guide and added WorkIQ with `npx`, remove that entry so you don't have two WorkIQ servers:

```powershell
copilot mcp remove WorkIQ
```

### Step 4: Check the result

Open `%USERPROFILE%\.copilot\mcp-config.json` (for example, `code $env:USERPROFILE\.copilot\mcp-config.json`). After Step 2, it should look similar to this:

```json
{
  "mcpServers": {
    "MicrosoftLearn": {
      "type": "http",
      "url": "https://learn.microsoft.com/api/mcp",
      "tools": ["microsoft_docs_search", "microsoft_code_sample_search", "microsoft_docs_fetch"]
    },
    "Context7": {
      "type": "http",
      "url": "https://mcp.context7.com/mcp",
      "tools": ["resolve-library-id", "query-docs"]
    }
  }
}
```

WorkIQ doesn't appear in this file because its server comes from the plugin. Run `copilot plugin list` to confirm the plugin is installed.

You can edit this file directly, but don't add VS Code-only fields such as `inputs`, `envFile`, `dev`, or `sandboxEnabled`; the shared format doesn't support them.

### Step 5 (optional): Add a Context7 API key securely

Context7 works without a key at lower rate limits. If you need a key, create it in the [Context7 dashboard](https://context7.com/dashboard), then store it as an **environment variable** and reference it from the configuration. The shared format reads `${NAME}` references; it doesn't support VS Code input prompts.

1. In **PowerShell 7**, save the key as a user environment variable. `Read-Host -MaskInput` keeps it off the screen and out of your command history:

   ```powershell
   $key = Read-Host -Prompt 'Context7 API key' -MaskInput
   [Environment]::SetEnvironmentVariable('CONTEXT7_API_KEY', $key, 'User')
   Remove-Variable key
   ```

1. Close and reopen Windows Terminal and VS Code so they pick up the new variable.
1. Replace the Context7 entry with one that sends the key as a header. Use **single quotes** so PowerShell doesn't expand `${CONTEXT7_API_KEY}` itself:

   ```powershell
   copilot mcp remove Context7
   copilot mcp add --transport http --header 'CONTEXT7_API_KEY: ${CONTEXT7_API_KEY}' --tools "resolve-library-id,query-docs" Context7 https://mcp.context7.com/mcp
   ```

> [!IMPORTANT]
> The configuration file should contain only the `${CONTEXT7_API_KEY}` reference, never the key itself. A personal configuration file isn't a secret store, so never commit, sync, paste, or share it. A user environment variable keeps the key out of files and source control, but any process running as you can read it. Rotate the key if it's ever exposed.

### Step 6: Validate in VS Code and Copilot CLI

**In Copilot CLI**, run these in PowerShell:

```powershell
copilot mcp list
copilot plugin list
copilot mcp get MicrosoftLearn
```

Inside a Copilot session, run `/mcp show` to check each server's status and tools, including `workiq` from the plugin.

**In VS Code:**

1. Make sure **Copilot** is selected in the Chat view's session target dropdown.
1. Run **Chat: Open Customizations** and confirm that your servers are listed under **MCP Servers** and the WorkIQ plugin under **Plugins**.
1. Send this low-impact test prompt, then expand the tool call in the response to confirm it used Microsoft Learn:

   ```text
   Use the Microsoft Learn MCP tools to find the official documentation for the Kusto Query Language where operator. Summarize its syntax and link to the documentation. Do not change files.
   ```

1. Test WorkIQ with a permitted work-context request: `Using WorkIQ, show my next meeting.`

A plausible answer without a tool call doesn't prove the connection. Always check that the tool actually ran.

> [!TIP]
> **Done when:** `copilot mcp list` shows Microsoft Learn and Context7, `copilot plugin list` shows `workiq`, the same servers and plugin appear under **Chat: Open Customizations** in VS Code, WorkIQ signs in with your Microsoft corporate identity, and the test prompts show real tool calls without exposing a secret.

### Browser automation without npx

You don't need a separate MCP server for most browser tasks:

- **GitHub Copilot app:** browser use is built in. Allow it when a task needs to interact with a website.
- **VS Code:** Copilot sessions include built-in browser tools.

<details>
<summary>Optional: Playwright MCP, if your device allows global npm installs</summary>

This fallback installs Playwright MCP once with npm instead of running it through `npx`. It needs [Node.js LTS](#1-install-the-core-tools-with-winget) and a device policy that allows global npm packages. If your device blocks it, use the built-in browser tools instead.

```powershell
# Install (or update) Playwright MCP globally
npm install -g @playwright/mcp

# Confirm the command is available
Get-Command mcp-server-playwright

# Add it to Copilot, using the installed Microsoft Edge browser
copilot mcp add --tools "browser_navigate,browser_snapshot,browser_take_screenshot" Playwright -- mcp-server-playwright --browser msedge
```

`--browser msedge` uses the Microsoft Edge that's already on your PC, so Playwright doesn't have to download a browser. To update later, run `npm update -g @playwright/mcp`.

</details>

<details>
<summary>Optional: Local WorkIQ CLI, if your device allows global npm installs</summary>

The hosted plugin in Step 3 is recommended. If you also want the local WorkIQ command-line tool, and your device allows global npm packages, install it once with npm instead of `npx`. Use the plugin **or** this local server for MCP, not both.

```powershell
npm install -g @microsoft/workiq
workiq accept-eula
workiq auth login
copilot mcp add --tools "*" WorkIQ -- workiq mcp
```

`workiq accept-eula` shows the license and asks you to accept it. `workiq auth login` signs in with Microsoft Entra ID through WAM or your browser. To update later, run `npm update -g @microsoft/workiq`.

</details>

### Find more servers

- **Copilot CLI:** run `/mcp search` to browse the [GitHub MCP Registry](https://github.com/mcp), or `/mcp search QUERY` to find a specific server. Selecting a result opens a pre-filled form; press `Ctrl+S` to save.
- **VS Code:** run **Chat: Open Customizations** → **Browse** (Preview) and search with `@type:mcp`, or run **MCP: Browse MCP Servers**.
- **Copilot connectors (Preview):** for supported services, GitHub manages the MCP configuration and sign-in for you. In Copilot CLI, run `/mcp` and switch to the **Connectors** view. Your organization might need to allow connectors first.

Prefer remote (HTTP) servers and plugins when they're available. Many published servers start with `npx`, which won't work on devices that block it.

<details>
<summary>Migrating from an older <code>.vscode/mcp.json</code> setup</summary>

Earlier versions of this guide used VS Code's `servers` format and `npx`. To move to the current setup:

1. Remove the old `npx`-based WorkIQ entry (`copilot mcp remove WorkIQ`) and install the WorkIQ plugin from [Step 3](#step-3-add-workiq-no-nodejs-or-npx).
1. Put other personal servers in `%USERPROFILE%\.copilot\mcp-config.json`, and team servers in `.mcp.json` at the repository root.
1. Rename the top-level `servers` key to `mcpServers`.
1. Make sure every server has a `type` (`stdio` or `http`) and a `tools` list (`["*"]` for all tools).
1. Replace `${input:...}` prompts and `${env:NAME}` references with `${NAME}` environment-variable references.
1. Remove the `inputs`, `envFile`, `dev`, and `sandbox` sections; the shared format doesn't support them.
1. Run `copilot mcp list` to confirm the servers load, then delete the old entries.

For details, see the VS Code guide to [migrating customizations](https://code.visualstudio.com/docs/agent-customization/migrate-customizations).

</details>

---

## 7. Use GitHub Copilot CLI

[GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/overview) brings agentic help into the terminal: it can plan work, edit files, run commands, and call MCP tools. You installed it in [section 4](#4-install-the-github-copilot-app-and-copilot-cli), and it already has the MCP servers and WorkIQ plugin you added in [section 6](#6-configure-mcp-servers-once-for-vs-code-and-copilot-cli).

![GitHub Copilot CLI running in Windows Terminal](images/gh_cli_terminal.jpg)

### Step 1: Start Copilot CLI in a trusted folder

```powershell
cd C:\path\to\your\project
copilot
```

To show the optional startup banner, run `copilot --banner` instead. The first time you start Copilot CLI in a folder, it asks you to confirm that you trust the files there.

> [!WARNING]
> After you grant permission, Copilot CLI can read, modify, and run files in the current folder and its subfolders. Start it only in a folder you trust, review each tool request, and avoid session-wide approval for destructive or broadly scoped commands.

### Step 2: Sign in to GitHub

1. If Copilot prompts you to sign in (or at any time), enter:

   ```text
   /login
   ```

1. When asked which account to use, choose **GitHub.com**.
1. Choose **Sign in with your browser** and approve the sign-in with the **personal GitHub account** linked in [section 3](#3-activate-your-github-copilot-enterprise-license).
1. Enter `/user` to confirm which account is active.

   ![GitHub Copilot CLI login prompt](images/gh_cli_terminal_login.jpg)

> [!NOTE]
> `/login` also lists **Your organization (Microsoft Entra)**. That public-preview option depends on how a tenant is connected to GitHub and isn't part of this FTE workflow. Choose **GitHub.com**.

### Step 3: Complete the WorkIQ sign-in

Right after the GitHub sign-in, complete the separate WorkIQ Microsoft Entra ID sign-in:

1. Enter `/mcp show workiq` to check the server's status.
1. If it needs sign-in, enter `/mcp auth workiq`.
1. Choose your Microsoft corporate account. On Windows, Copilot uses Windows Web Account Manager and falls back to a browser window when needed. Never use device-code sign-in.

> [!NOTE]
> `/login` signs you in to GitHub Copilot. It doesn't sign WorkIQ in to Microsoft 365. This guide completes the WorkIQ sign-in immediately afterward so every new setup finishes the required Microsoft Entra ID sign-in as the second step.

### Step 4: Choose a model

1. Open the current model list:

   ```text
   /model
   ```

1. Choose a model shown as available to your account. Don't rely on a model name copied from a guide; availability varies by policy and changes over time.

### Step 5: Confirm your MCP tools

1. Run `/mcp show` to confirm that Microsoft Learn, Context7, and `workiq` are connected. The GitHub MCP server is built in.
1. Ask a documentation question that uses Microsoft Learn or Context7.
1. Ask `Using WorkIQ, show my next meeting` to confirm corporate authentication and Microsoft 365 access.

#### WorkIQ authentication and consent

WorkIQ uses the Microsoft Entra ID sign-in that Copilot completes through Windows Web Account Manager or your browser. If the session expires, or you need a different account or tenant, run `/mcp auth workiq` and select the correct corporate account. WorkIQ returns only data your account and tenant policy allow, but that data can still be sensitive. Keep work-derived results in approved Microsoft systems and follow the classification and sharing rules that apply to the source content.

> [!TIP]
> **Done when:** `copilot --version` succeeds, `/user` shows your linked personal GitHub account, `/model` shows an available model, WorkIQ is signed in with your corporate identity and has any required tenant consent, and test prompts invoke both a documentation tool and WorkIQ.

---

## 8. Explore GitHub Copilot CLI

| To do this | Use |
| --- | --- |
| See every slash command | `?` on an empty prompt, or `/help` |
| Plan before Copilot changes anything | `Shift+Tab` cycles standard, plan, and autopilot modes, or use `/plan` |
| Review what changed in this session | `/diff` |
| Resume recent work | `copilot --continue` from PowerShell, or `/resume` in a session |
| Open the current session in the Copilot app | `/app` in a session, or `copilot app` from PowerShell |
| Check which account is signed in | `/user` |
| See and manage plugins | `/plugin` in a session, or `copilot plugin list` from PowerShell |
| Update the CLI | `copilot update` from PowerShell, or `/update` in a session |

Use plan mode before a complex change, and review every proposed command. For more, read the official [GitHub Copilot CLI how-to documentation](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/overview) and the [command reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference).

---

## 9. Join the Microsoft AI Community

- Join the [Microsoft AI Community of Interest](https://aka.ms/garage/skillupai).
- Watch Scott Hanselman use GitHub Copilot CLI with MCP, Copilot Skills, and [Handy](https://handy.computer/).

---

## 10. Product Maker AI Workspace

Product Maker AI Workspace (PAW) is an advanced, optional workflow that builds on the GitHub Copilot Enterprise setup in this guide.

- Watch the [PAW video how-to](https://aka.ms/pawvideo).

---

## Keep Everything Up to Date

Update the tools from this guide in one pass:

```powershell
# Update the tools installed in this guide
$packages = @(
    'Microsoft.PowerShell',
    'Git.Git',
    'GitHub.cli',
    'Microsoft.VisualStudioCode',
    'OpenJS.NodeJS.LTS',
    'GitHub.CopilotApp',
    'GitHub.Copilot'
)

foreach ($id in $packages) {
    winget upgrade --id $id --exact --source winget --silent --accept-package-agreements --accept-source-agreements
}

# Update Copilot CLI plugins, including WorkIQ
copilot plugin update --all
```

Or rerun [`setup.ps1`](#fast-path-automated-setup-with-setupps1), which updates the same tools.

- WinGet reports "No installed package found" for anything you didn't install (for example, `GitHub.Copilot` if you used Option A, or Node.js if you skipped it). That's expected.
- If PowerShell 7 itself is upgraded, close and reopen Windows Terminal afterward.
- Copilot CLI can also update itself with `copilot update`.
- If you used the optional npm fallbacks, update them with `npm update -g @playwright/mcp @microsoft/workiq`.

---

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| `winget` isn't recognized | Install or update **App Installer** from the Microsoft Store, then open a new Terminal window. |
| `git`, `gh`, `code`, `node`, or `copilot` isn't recognized right after installing | Close **every** Windows Terminal window and open a new one. A new tab doesn't pick up PATH changes. |
| **PowerShell** isn't listed as a Terminal profile | Fully close Windows Terminal and reopen it after installing PowerShell 7. |
| A WinGet install fails on a managed device | Device policy may block installs or require administrator approval. Contact your IT administrator. |
| The Copilot app or CLI says Copilot isn't available | Confirm your license in [section 3](#3-activate-your-github-copilot-enterprise-license). The app and CLI have separate enterprise policies that an administrator must allow. |
| VS Code says you don't have Copilot usage and to contact your organization's administrator | Set **Usage billed to** to **Microsoft Open Source** in your [GitHub Copilot settings](https://github.com/settings/copilot), then reload VS Code. See [Set Usage billed to Microsoft Open Source](#set-usage-billed-to-microsoft-open-source) in section 3. |
| Copilot CLI is signed in as the wrong account | Run `/user` to check. A `COPILOT_GITHUB_TOKEN`, `GH_TOKEN`, or `GITHUB_TOKEN` environment variable overrides your `/login`; remove it and restart the CLI. |
| `npx` is blocked or refused | Expected on many corporate devices. Use the hosted WorkIQ plugin and built-in browser tools in [section 6](#6-configure-mcp-servers-once-for-vs-code-and-copilot-cli); this guide's default setup doesn't use `npx`. |
| WorkIQ shows "needs auth" or the wrong account | In a Copilot CLI session, run `/mcp auth workiq` and choose your Microsoft corporate account. |
| A script won't run because of execution policy | Don't work around your organization's policy. Follow the manual steps in sections 1 through 7 instead of `setup.ps1`. |
| WorkIQ asks for administrator consent | Follow the [WorkIQ tenant administrator enablement guide](https://github.com/microsoft/work-iq/blob/main/ADMIN-INSTRUCTIONS.md), or send it to your tenant administrator. |
| An MCP server won't start | In Copilot CLI, run `copilot mcp get SERVER-NAME` and `/mcp show`. In VS Code, open **Chat: Open Customizations** → **MCP Servers** and check the server's status. See [Manage and troubleshoot MCP servers](https://code.visualstudio.com/docs/agents/run/manage-mcp-servers). |
| Copilot CLI warns that `.vscode/mcp.json` support was removed, or VS Code Copilot sessions don't see your old servers | Move them to the shared `mcpServers` format. See [Migrating from an older `.vscode/mcp.json` setup](#6-configure-mcp-servers-once-for-vs-code-and-copilot-cli) in section 6. |

---

## Valuable Resources

### In this repository

- [`setup.ps1`](setup.ps1): automated install and MCP setup ([how to run it](#fast-path-automated-setup-with-setupps1))
- [Microsoft Dev Box Enablement Guide](devbox-enablement.md)
- [GHCP_Enterprise_Enablement.docx](GHCP_Enterprise_Enablement.docx): Word document

### Official documentation

- [GitHub Copilot documentation](https://docs.github.com/en/copilot)
- [Getting started with the GitHub Copilot app](https://docs.github.com/en/copilot/get-started/quickstart-copilot-app)
- [Installing GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli)
- [Authenticating GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/authenticate-copilot-cli)
- [GitHub Copilot CLI command reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference)
- [Set up GitHub Copilot in VS Code](https://code.visualstudio.com/docs/setup/copilot)
- [Add and use MCP servers in VS Code](https://code.visualstudio.com/docs/agent-customization/mcp-servers)
- [VS Code MCP configuration reference](https://code.visualstudio.com/docs/agents/reference/mcp-configuration)
- [Adding MCP servers for GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-mcp-servers)
- [GitHub MCP Registry](https://github.com/mcp)
- [Finding and installing plugins for GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/plugins-finding-installing)
- [Agent plugins in VS Code](https://code.visualstudio.com/docs/agent-customization/agent-plugins)
- [Microsoft Work IQ (WorkIQ) repository](https://github.com/microsoft/work-iq)
- [GitHub CLI manual](https://cli.github.com/manual/)

### Microsoft MCP servers and modules

- [Microsoft Teams MCP reference](https://learn.microsoft.com/en-us/microsoft-agent-365/mcp-server-reference/teams)
- [Microsoft Graph MCP Server overview](https://learn.microsoft.com/en-us/graph/mcp-server/overview)
- [Microsoft Sentinel data lake MCP overview](https://learn.microsoft.com/en-us/azure/sentinel/datalake/sentinel-mcp-overview)
- [Microsoft PowerShell Azure module (Az)](https://learn.microsoft.com/en-us/powershell/azure/new-azureps-module-az)

### Community and learning

- [Jesse Vincent - **SUPERPOWERS** (supported by Anthropic)](https://github.com/obra/superpowers)
- [Making Windows Terminal Awesome with GitHub Copilot CLI](https://developer.microsoft.com/blog/making-windows-terminal-awesome-with-github-copilot-cli)
- [Awesome Agent Skills from leading development teams and the community](https://github.com/VoltAgent/awesome-agent-skills)
- [Tim Myers - GenAI Spec-Driven Development demos](https://github.com/timothymeyers/sdd-demo-repo)
- [GitHub Copilot SDK announcement (GitHub blog)](https://github.blog/news-insights/company-news/build-an-agent-into-any-app-with-the-github-copilot-sdk/)
- [John Savill YouTube channel](https://www.youtube.com/@NTFAQGuy)
- [Azure Friday](https://azurefriday.com/)
