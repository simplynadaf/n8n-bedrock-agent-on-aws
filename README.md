<div align="center">

# 🤖 n8n + Amazon Bedrock on AWS (2026)

### Self-host n8n on an EC2 box from scratch, then give it a brain: a real tool-using AI Agent backed by Amazon Bedrock - no OpenAI key, no third-party API. Your model, your data, your AWS account.

[![n8n](https://img.shields.io/badge/Automates-n8n-EA4B71?style=for-the-badge&logo=n8n&logoColor=white)](https://n8n.io)
[![AWS](https://img.shields.io/badge/Runs%20on-AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com)
[![Bedrock](https://img.shields.io/badge/AI-Amazon%20Bedrock-232F3E?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com/bedrock/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

[![Stars](https://img.shields.io/github/stars/simplynadaf/n8n-bedrock-agent-on-aws?style=social)](https://github.com/simplynadaf/n8n-bedrock-agent-on-aws/stargazers)
[![Forks](https://img.shields.io/github/forks/simplynadaf/n8n-bedrock-agent-on-aws?style=social)](https://github.com/simplynadaf/n8n-bedrock-agent-on-aws/network/members)
[![Issues](https://img.shields.io/github/issues/simplynadaf/n8n-bedrock-agent-on-aws)](https://github.com/simplynadaf/n8n-bedrock-agent-on-aws/issues)

---

**⭐ If this helped you run n8n + Bedrock in your own account, give it a star! It helps others find it.**

[Why This](#-why-this) • [What You Build](#-what-you-build) • [Getting Started](#-getting-started) • [The IAM Story](#-the-iam-story-why-the-dropdown-was-empty) • [FAQ](#-faq) • [Contributing](#-contributing)

</div>

<details>
<summary><b>📖 Table of Contents</b></summary>

- [Why This](#-why-this)
- [What You Build](#-what-you-build)
- [How It Works](#-how-it-works)
- [Tech Stack](#-tech-stack)
- [Prerequisites](#-prerequisites)
- [Getting Started](#-getting-started)
- [Before vs After](#-before-vs-after)
- [Example: an empty dropdown, then a live answer](#-example-an-empty-dropdown-then-a-live-answer)
- [Project Structure](#-project-structure)
- [Least-Privilege IAM Policy](#-least-privilege-iam-policy)
- [The IAM Story (why the dropdown was empty)](#-the-iam-story-why-the-dropdown-was-empty)
- [Production Upgrade: AgentCore](#-production-upgrade-agentcore)
- [Customization](#-customization)
- [Troubleshooting](#-troubleshooting)
- [Security & Responsible Disclosure](#-security--responsible-disclosure)
- [FAQ](#-faq)
- [Video Tutorial & Article](#-video-tutorial--article)
- [Contributing](#-contributing)
- [License](#-license)

</details>

---

## 🤔 Why This

Most "AI in n8n" tutorials reach for an **OpenAI key** - a third-party API, a separate bill, and your prompts (and data) leaving your account. If you already run on AWS, you do not need any of that.

**Amazon Bedrock** gives you Claude, Amazon Nova, Llama, and more behind a single AWS API, billed to your AWS account, governed by IAM. n8n ships a bundled **AWS Bedrock Chat Model** node (`lmChatAwsBedrock`) that plugs straight into the **AI Agent** node - so the whole thing is built on the n8n canvas, with the only "code" being a tiny, scoped IAM policy.

**This repo self-hosts n8n on a fresh EC2 box, then wires it to Bedrock with a least-privilege credential - and shows that credential doing real work on camera** (the model dropdown is empty until the credential is allowed to *list* Bedrock models, then it populates live).

> 🔐 Least-privilege by design: the credential n8n uses can ONLY talk to Bedrock. It is separate from the EC2 instance role and from Episode 1's caller credential. Use fake/test data while following along, and tear the demo user down when you are done.

---

## ✨ What You Build

> Self-host n8n, add a scoped Bedrock credential, get a real AI answer. Every step verified live.

<table>
<tr>
<td width="25%">

### 🧱 Step 1: Self-Host n8n
- Fresh Amazon Linux 2023 EC2 box
- Install Docker + the Compose v2 plugin
- One `docker-compose.yml`: n8n + Postgres
- First-run wizard → your own canvas

</td>
<td width="25%">

### 🔑 Step 2: Scoped Credential
- A disposable IAM demo user
- Starts **invoke-only** on purpose
- Pasted into n8n as an **AWS (IAM)** credential
- Separate from every other credential

</td>
<td width="25%">

### 🤖 Step 3: The Agent
- **AI Agent** node on the canvas
- **AWS Bedrock Chat Model** sub-node
- Model: **Amazon Nova Pro** (US inference profile)
- A real Bedrock answer in the output panel

</td>
<td width="25%">

### 🔍 Step 4: The IAM Proof
- Dropdown is **empty** with invoke-only
- Attach the two **list** permissions live
- Dropdown **populates** from Bedrock
- Least privilege, proven on camera

</td>
</tr>
</table>

---

## 🧠 How It Works

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                                                                                │
│   🌍 Browser              🖥️ n8n on EC2 (your box)         🤖 Amazon Bedrock    │
│                                                                                │
│   ┌──────────────┐    ┌───────────────────────────┐    ┌──────────────────┐  │
│   │ n8n editor   │───▶│ AI Agent node             │    │ Amazon Nova Pro   │  │
│   │ (canvas)     │    │  └─ AWS Bedrock Chat Model │───▶│ (US inference     │  │
│   │              │    │       + AWS (IAM) cred     │    │  profile)         │  │
│   └──────────────┘    └───────────────────────────┘    └──────────────────┘  │
│                                   │                                            │
│                                   ▼                                            │
│                        🔐 IAM credential scoped to Bedrock                     │
│                        discovery (List*) + invoke (InvokeModel), nothing else  │
│                                                                                │
│   No OpenAI key. No third-party API. Model + data stay in your AWS account.    │
└──────────────────────────────────────────────────────────────────────────────┘
```

**Why "on Bedrock" beats a third-party key:** the model is called through the AWS SDK with an IAM credential you control, billed to your account, with no static key leaving AWS and no prompt data going to a third party.

---

## 🛠️ Tech Stack

| Component | Technology |
|-----------|-----------|
| ⚙️ Automation | [n8n](https://n8n.io) - `>= 1.123.64` (patched, from EP1) |
| ☁️ Cloud | [AWS](https://aws.amazon.com) EC2 (Amazon Linux 2023) |
| 📦 Runtime | [Docker Compose](https://docs.docker.com/compose/) (n8n + Postgres) |
| 🗄️ Database | [PostgreSQL 16](https://www.postgresql.org) |
| 🤖 AI | [Amazon Bedrock](https://aws.amazon.com/bedrock/) - Amazon Nova Pro (`us.amazon.nova-pro-v1:0`) |
| 🧩 n8n node | Bundled **AWS Bedrock Chat Model** (`lmChatAwsBedrock`) + **AI Agent** |
| 🛡️ Access | IAM least-privilege credential, scoped to Bedrock only |
| 🌐 (Prod) TLS | [Caddy 2](https://caddyserver.com) hardened baseline (from EP1) |

---

## 📋 Prerequisites

- ✅ An **Amazon Linux 2023** EC2 instance (`ec2-user`) with SSH access
- ✅ AWS CLI (preinstalled on Amazon Linux) + an admin session ONLY to create the disposable demo user
- ✅ Amazon Bedrock **model access granted** for the model you pick (Console → Bedrock → Model access). Listing models works without it; **invoking** needs access granted.
- ✅ Region with the model available (this repo uses `us-east-1`)

---

## 🚀 Getting Started

### 1. Self-host n8n (on the EC2 instance)

```bash
git clone https://github.com/simplynadaf/n8n-bedrock-agent-on-aws.git
cd n8n-bedrock-agent-on-aws

# Install Docker + the Compose v2 plugin (Amazon Linux 2023 does NOT bundle Compose)
sudo dnf install -y docker
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -fsSL https://github.com/docker/compose/releases/download/v2.29.7/docker-compose-linux-x86_64 \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
sudo systemctl enable --now docker
sudo docker --version && sudo docker compose version
```

Bring up n8n (this repo ships the hardened EP1 baseline in `hardened/`):

```bash
cd hardened
cp .env.example .env      # then edit; or load secrets from AWS Secrets Manager (EP1)
sudo docker compose up -d
```

Open `http://<PUBLIC_IP>:5678` (or your Caddy HTTPS URL), walk the first-run setup wizard, and land on the n8n canvas.

> 💡 New to self-hosting n8n? Episode 1 covers hardening it properly (TLS, closed editor port, Secrets Manager, least-privilege IAM) before you expose it.

### 2. Create the scoped Bedrock credential (disposable demo user)

```bash
cd scripts
./create-demo-iam.sh      # prints an Access Key ID / Secret to paste into n8n
```

Paste the printed keys into n8n: **Credentials → AWS (IAM)**, region `us-east-1`. The demo user starts **invoke-only** on purpose, so the model dropdown is empty. Then grant discovery:

```bash
./grant-list-perms.sh     # attaches ListFoundationModels + ListInferenceProfiles (+ Get)
```

Reopen the model dropdown in n8n - it now populates from Bedrock, live.

### 3. Build the agent on the canvas

1. New workflow → add **Manual Trigger** (or **Chat Trigger**).
2. Add the **AI Agent** node.
3. On the AI Agent's **Chat Model** port, add **AWS Bedrock Chat Model**.
4. Select the **AWS (IAM)** credential from step 2.
5. Pick **Amazon Nova Pro** (`us.amazon.nova-pro-v1:0`, a US inference profile).
6. Type a prompt, click **Execute**. A real Bedrock answer renders in the output panel.

Or import the ready-made workflow: **Workflows → Import from File →** [`workflow/n8n-bedrock-agent.json`](workflow/n8n-bedrock-agent.json), then attach your credential and pick the model.

### 4. Tear down (after you're done)

```bash
cd scripts
./teardown-demo-iam.sh    # removes the demo user, keys, and both managed policies
cd ../hardened && sudo docker compose down
```

---

## 📊 Before vs After

Same credential. One policy change. Verified live on a real instance:

| Item | ❌ Before (invoke-only) | ✅ After (discovery added) |
|------|------------------------|---------------------------|
| Model dropdown in n8n | **empty** ("No data") | **populated** from Bedrock |
| `bedrock:ListFoundationModels` | denied | allowed |
| `bedrock:ListInferenceProfiles` | denied | allowed |
| Newest models (Nova, Claude 4.x/5) | invisible (profile-only) | visible via inference profiles |
| Invoke a model | works (if typed by hand) | works (and now selectable) |
| Credential scope | Bedrock only | Bedrock only (still least privilege) |

---

## 🎬 Example: an empty dropdown, then a live answer

```
# BEFORE - invoke-only credential attached in n8n
n8n → AI Agent → AWS Bedrock Chat Model → Model dropdown:  (No data)   # least privilege

# attach discovery permissions live
$ ./scripts/grant-list-perms.sh
attached: bedrock-list-models to user n8n-bedrock-demo   (propagating ~15s)

# AFTER - reopen the dropdown
n8n → AWS Bedrock Chat Model → Model dropdown:
   ▸ US Amazon Nova Pro        (us.amazon.nova-pro-v1:0)
   ▸ US Amazon Nova Lite       (us.amazon.nova-lite-v1:0)
   ▸ ...

# Execute the agent with a real prompt
prompt : "In one sentence, what is Amazon Bedrock?"
output : "Amazon Bedrock is a fully managed AWS service that provides a single API to
          access foundation models from Amazon and leading AI companies."   # real Bedrock answer
```

---

## 📁 Project Structure

```
n8n-bedrock-agent-on-aws/
├── README.md
├── LICENSE
├── .gitignore                                    # ignores .env and local secrets
├── iam/
│   ├── bedrock-chat-model-policy.json            # FINAL: discovery + invoke (least-privilege)
│   └── bedrock-chat-model-policy-BEFORE-no-list.json  # BEFORE: invoke only (empty dropdown)
├── scripts/
│   ├── create-demo-iam.sh                        # make disposable user + policies (invoke-only)
│   ├── grant-list-perms.sh                        # attach discovery perms live (the "fix")
│   └── teardown-demo-iam.sh                       # remove the demo user + policies after
├── workflow/
│   └── n8n-bedrock-agent.json                     # importable: Manual → AI Agent → Bedrock
└── hardened/                                      # n8n hardened baseline (carried from EP1)
    ├── docker-compose.yml                         # n8n + Postgres + Caddy, no public 5678
    ├── Caddyfile                                  # TLS + IP-restricted editor
    └── .env.example                               # env vars the hardened compose expects
```

---

## 🔐 Least-Privilege IAM Policy

The n8n → Bedrock credential can **discover** and **invoke** Bedrock models - nothing else:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "BedrockDiscovery",
      "Effect": "Allow",
      "Action": [
        "bedrock:ListFoundationModels",
        "bedrock:ListInferenceProfiles",
        "bedrock:GetInferenceProfile"
      ],
      "Resource": "*"
    },
    {
      "Sid": "BedrockInvoke",
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel",
        "bedrock:InvokeModelWithResponseStream"
      ],
      "Resource": [
        "arn:aws:bedrock:*::foundation-model/*",
        "arn:aws:bedrock:*:ACCOUNT_ID:inference-profile/*"
      ]
    }
  ]
}
```

> 💡 Replace `ACCOUNT_ID` with your account. The discovery actions do **not** support resource-level scoping, so `Resource: "*"` there is an AWS constraint, not laziness. Invoke is scoped to foundation-model + inference-profile ARNs.

---

## 🔍 The IAM Story (why the dropdown was empty)

The n8n model dropdown is populated by two Bedrock **list** calls. Without them, the credential can still invoke a model you type by hand, but the dropdown cannot discover anything - so it comes up empty/partial. That is not a bug; it is least privilege.

- [`iam/bedrock-chat-model-policy-BEFORE-no-list.json`](iam/bedrock-chat-model-policy-BEFORE-no-list.json) - invoke only (the empty dropdown).
- [`iam/bedrock-chat-model-policy.json`](iam/bedrock-chat-model-policy.json) - adds the two list permissions + `GetInferenceProfile`, so discovery works and the dropdown fills.

**Why the newest models need `ListInferenceProfiles`:** in `us-east-1` nearly every current chat model (Claude 4.x/5, Amazon Nova 2, Llama 4, and others) is exposed **only** as a cross-region **inference profile**, not as an on-demand foundation model. List the profiles or you will not see them.

---

## 🚀 Production Upgrade: AgentCore

When you outgrow a single chat-model node, AWS publishes a **verified community node**, `@aws/n8n-nodes-agentcore` (MIT, GA, powered by Strands Agents). It adds a runtime "harness": persistent memory across sessions, real tools (code sandbox, browser), session isolation, and it runs in your VPC. Install it from **Settings → Community Nodes**.

> ⚠️ AgentCore provisions **billed** resources (the harness, managed memory, any VPC endpoints), so treat it as the "ready for production" path and clean up when done. Covered in a future episode.

---

## ⚙️ Customization

| What | Where |
|------|-------|
| Change the Bedrock model | n8n → AWS Bedrock Chat Model → Model, or `workflow/n8n-bedrock-agent.json` |
| Change the AWS region | the n8n **AWS (IAM)** credential + `create-demo-iam.sh` |
| Scope the IAM policy to your account | `iam/bedrock-chat-model-policy.json` → `ACCOUNT_ID` |
| Use temporary creds instead of keys | n8n **AWS (Assume Role)** credential + an IAM role |
| Change the n8n version | `hardened/docker-compose.yml` → `image:` tag |
| Set your domain / admin IP (prod TLS) | `hardened/Caddyfile` |

---

## 🐛 Troubleshooting

| Problem | Fix |
|---------|-----|
| `docker compose` not found | Install the Compose v2 plugin - see [Getting Started](#-getting-started) step 1 (Amazon Linux 2023 does not bundle it) |
| Model dropdown is empty ("No data") | The credential is invoke-only - run `./scripts/grant-list-perms.sh`, wait ~15s for IAM propagation, reopen the dropdown |
| Dropdown shows old models but not Nova/Claude 4.x | Those are inference-profile-only - you need `bedrock:ListInferenceProfiles` (in the FINAL policy) |
| `AccessDeniedException` on Execute | You have discovery but not invoke access, OR Bedrock **model access** is not granted (Console → Bedrock → Model access) |
| `create-demo-iam.sh` AccessDenied | Run it from an admin session (it needs `iam:CreateUser`, `CreateAccessKey`, `PutUserPolicy`) |
| Connection tested but invoke fails | Confirm the region matches the model's region and the inference-profile id (`us.amazon.nova-pro-v1:0`), not the bare FM id |
| n8n not reachable on 5678 | Give it 20-40s after `compose up`; check `sudo docker compose ps` and `sudo docker logs n8n-n8n-1` |

---

## 🔐 Security & Responsible Disclosure

- The n8n → Bedrock credential is scoped to **Bedrock only** and is separate from the EC2 instance role and from Episode 1's caller credential.
- **Do not commit access keys.** `.gitignore` ignores `.env`; the demo keys are printed to your terminal only and removed by `teardown-demo-iam.sh`.
- Prefer **temporary credentials** (IAM Identity Center / STS / n8n's **AWS (Assume Role)** credential) over long-lived keys in real deployments.

Found a real security issue in this repo? Please **do not open a public issue** - use GitHub's [private vulnerability reporting](https://github.com/simplynadaf/n8n-bedrock-agent-on-aws/security/advisories/new). For vulnerabilities in n8n itself, report via the [n8n security advisories](https://github.com/n8n-io/n8n/security/advisories) page.

---

## ❓ FAQ

<details>
<summary><b>Do I need an OpenAI (or any third-party) API key?</b></summary>

No. That is the point. The AI Agent talks to **Amazon Bedrock** through an IAM credential in your own AWS account. No third-party key, no separate bill, and your prompts/data do not leave AWS.
</details>

<details>
<summary><b>Why was the model dropdown empty at first?</b></summary>

Because the demo credential started **invoke-only**. n8n fills the dropdown using `bedrock:ListFoundationModels` and `bedrock:ListInferenceProfiles`. Without those, there is nothing to list - it is least privilege working as intended. Run `grant-list-perms.sh` to add discovery and the dropdown populates.
</details>

<details>
<summary><b>Why does the policy use <code>Resource: "*"</code> for the list actions?</b></summary>

The Bedrock discovery actions (`ListFoundationModels`, `ListInferenceProfiles`) do not support resource-level scoping, so AWS requires `"*"`. Invoke, which does support ARNs, is scoped to foundation-model + inference-profile resources.
</details>

<details>
<summary><b>Do I need to grant Bedrock model access?</b></summary>

Yes, to **invoke**. Listing models works without it, but calling a model requires access granted in Console → Bedrock → Model access. Grant it for the model you plan to use.
</details>

<details>
<summary><b>Can I use temporary credentials instead of an access key?</b></summary>

Yes, and you should for anything real. Use n8n's **AWS (Assume Role)** credential with an IAM role instead of long-lived keys. The demo uses a disposable user only to keep the walkthrough self-contained.
</details>

<details>
<summary><b>Is this the same n8n from Episode 1?</b></summary>

Yes - the `hardened/` baseline (patched image, no public 5678, Postgres, Caddy TLS) is carried over from Episode 1 so you build the agent on a properly self-hosted, hardened n8n.
</details>

---

## 🎬 Video Tutorial & Article

📺 **Video walkthrough:** _coming soon_
📝 **Full write-up:** _coming soon_

<!-- TODO: add the YouTube link (+ embedded thumbnail) and the Dev.to article URL once they are live. -->

This is **Episode 2** of the "n8n on AWS" series.
- **Episode 1:** [Secure Self-Hosted n8n on AWS](https://github.com/simplynadaf/secure-n8n-on-aws) - hardening (TLS, Secrets Manager, least-privilege IAM).
- **Next up:** production agents with `@aws/n8n-nodes-agentcore` (persistent memory + real tools in your VPC).

---

## 🤝 Contributing

Contributions welcome! Ideas for improvement:

- Add a Terraform / CloudFormation module for the demo IAM user + policies
- Add an **AWS (Assume Role)** variant (temporary creds, no long-lived keys)
- Add more example workflows (RAG over S3, a tool-using agent with HTTP tools)
- Add a variant for other Bedrock models (Claude, Llama) with the right ARNs
- Add a GitHub Action that validates the IAM JSON + workflow export

1. 🍴 Fork the repo
2. 🌿 Create a branch (`git checkout -b feature/assume-role-variant`)
3. 💾 Commit changes (`git commit -m 'Add AssumeRole credential variant'`)
4. 🚀 Push (`git push origin feature/assume-role-variant`)
5. 📬 Open a Pull Request

---

## 📝 License

MIT - see the [LICENSE](LICENSE) file.

---

## ⭐ Star History

If this repo helped you run n8n + Bedrock in your own account, a star helps others find it.

[![Star History Chart](https://api.star-history.com/svg?repos=simplynadaf/n8n-bedrock-agent-on-aws&type=Date)](https://star-history.com/#simplynadaf/n8n-bedrock-agent-on-aws&Date)

---

## 👨‍💻 Author

**Sarvar Nadaf** - Cloud Architect | AI Infrastructure & DevOps

[![LinkedIn](https://img.shields.io/badge/LinkedIn-sarvar04-blue?style=flat-square&logo=linkedin)](https://www.linkedin.com/in/sarvar04/)
[![GitHub](https://img.shields.io/badge/GitHub-simplynadaf-black?style=flat-square&logo=github)](https://github.com/simplynadaf)
[![Dev.to](https://img.shields.io/badge/Dev.to-simplynadaf-0A0A0A?style=flat-square&logo=devdotto&logoColor=white)](https://dev.to/simplynadaf)

---

<div align="center">

**If this project helped you run n8n + Bedrock, consider giving it a ⭐**

*Built with ❤️ on AWS - n8n • Docker • Amazon Bedrock • IAM*

</div>
