# Microsoft Dev Box Enablement Guide

Use this guide **before** the main GitHub Copilot Enterprise setup if you want a cloud-hosted workstation for the enablement work.

Microsoft Dev Box gives you a ready-to-use Windows development environment that runs in the cloud. Instead of installing and running every tool on your own machine, you connect to a dev box from the Windows App or a browser, set up GitHub Copilot there, and keep your local hardware free for everyday work.

## Why Start With Dev Box?

Choose Dev Box first if any of these sound familiar:

1. Your local machine is older, short on storage, or already running hot during builds, indexing, or GenAI-assisted work.
2. You want an always-on workspace that keeps your tools, repos, terminal history, and VS Code setup in one place.
3. You move between devices and want your AI-enabled workspace available anywhere you have an internet connection.
4. You want to keep heavy installs, experiments, automation, and repo setup off your personal hardware.

This is especially useful for GitHub Copilot enablement because VS Code, the GitHub Copilot app, Copilot CLI, Git, MCP servers, and browser automation can all live inside the dev box. Your laptop becomes the window into the environment instead of the machine doing all the work.

## What You Need

Before you can create or use a dev box, your organization must already have a Dev Box project and pool available to you, and you need permission to create or access a dev box in that project.

**Microsoft Federal users:** start with this access path:

[Dev Box access via CSS-SSD MyAccess](https://aka.ms/CSS-SSD/MyAccess)

If you don't see an available project, pool, or dev box after access is granted, contact your local admin or project owner and ask whether you have **Dev Box User** access.

## Setup Steps

### 1. Request access

1. Open [Dev Box access via CSS-SSD MyAccess](https://aka.ms/CSS-SSD/MyAccess).
2. Follow the access request flow for the secure group or site path your organization provides.
3. Wait for approval before you try to create or connect to a dev box.

### 2. Open the developer portal

After access is approved, open the Microsoft Dev Box developer portal:

[Microsoft Dev Box developer portal](https://aka.ms/devbox-portal)

The portal shows the dev box projects and pools available to your account.

### 3. Create a dev box

1. In the developer portal, select **New dev box**.
2. Choose the project and pool that match your team or workload.
3. Give the dev box a simple name, such as `ghcp-workstation`.
4. Create the dev box and wait for provisioning to finish.

If your organization already created a dev box for you, skip this step and connect to the existing dev box tile.

### 4. Connect from wherever you work

You can connect in two common ways:

1. **Windows App** - Best for a full desktop experience, multiple monitors, and regular daily work.
2. **Browser** - Useful for quick access from a device where you don't want to install anything.

In the developer portal, select **Connect via app** on the dev box tile to use the Windows App, or open the connection menu and choose the browser option if your environment allows it.

### 5. Install your GitHub Copilot tools inside the dev box

Once you're connected, treat the dev box as your setup machine for the rest of the enablement process.

**Fastest:** inside the dev box, run [`setup.ps1`](README.md#fast-path-automated-setup-with-setupps1). It installs the tools and configures the MCP servers and WorkIQ plugin in one run.

To set things up step by step instead, follow the main guide in this order:

1. Install PowerShell 7, Git, GitHub CLI, and VS Code with the copy-and-paste WinGet commands in [section 1 of the main guide](README.md#1-install-the-core-tools-with-winget).
2. Create and secure your personal GitHub account ([section 2](README.md#2-create-and-secure-your-personal-github-account)) and activate your Copilot Enterprise license ([section 3](README.md#3-activate-your-github-copilot-enterprise-license)) if you haven't already.
3. Install the GitHub Copilot app and Copilot CLI ([section 4](README.md#4-install-the-github-copilot-app-and-copilot-cli)).
4. Sign in to VS Code with the personal GitHub account linked to your Microsoft corporate account ([section 5](README.md#5-connect-github-copilot-to-vs-code)).
5. Configure your MCP servers inside the dev box ([section 6](README.md#6-configure-mcp-servers-once-for-vs-code-and-copilot-cli)).
6. Continue with the rest of the main guide.

> [!NOTE]
> Copilot reads its personal MCP file (`%USERPROFILE%\.copilot\mcp-config.json`) and installed plugins on the machine where Copilot runs. Your laptop's MCP servers and plugins aren't copied to the dev box, so add them inside the dev box.

## Daily Use Tips

1. Keep the dev box focused on work setup, repos, automation, and AI tooling.
2. Use the Windows App when you expect to work for a while, especially with VS Code and terminal sessions.
3. Use browser access for quick checks, pull request reviews, or small edits.
4. Shut down, hibernate, or restart the dev box from the developer portal when your organization expects cost-conscious usage.
5. If your dev box supports snapshots or restore points, use them before major experiments.

## Quick Troubleshooting

| Symptom | What to check |
| --- | --- |
| You can't see any projects or pools | Confirm the access request was approved and that you have Dev Box User permissions. |
| The dev box tile exists but won't connect | Try the browser option, then use the portal's troubleshoot or repair action if available. |
| The Windows App doesn't show the dev box | Sign in with the same Microsoft account you used in the developer portal. |
| Tool installs seem blocked | Check whether your dev box image or organization policy restricts admin rights or software installation. |
| Performance feels slow | Check network quality, close unused apps in the dev box, and ask whether a larger pool or SKU is available for your workload. |

## Helpful Links

1. [Dev Box access via CSS-SSD MyAccess](https://aka.ms/CSS-SSD/MyAccess)
2. [Microsoft Dev Box developer portal](https://aka.ms/devbox-portal)
3. [Microsoft Dev Box overview](https://learn.microsoft.com/en-us/azure/dev-box/overview-what-is-microsoft-dev-box)
4. [Use the Microsoft Dev Box developer portal](https://learn.microsoft.com/en-us/azure/dev-box/how-to-create-dev-boxes-developer-portal)
5. [Windows App](https://apps.microsoft.com/detail/9n1f85v9t8bn)

## Next Step

After your dev box is ready, continue with the main enablement process:

[GitHub Copilot Enterprise setup guide](README.md)
