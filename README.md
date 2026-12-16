<div align="center">

<img src="images/cover.png" alt="An n8n AI agent powered by Amazon Nova Pro in your own AWS account: chat trigger, AI Agent and AWS Bedrock Chat Model, least privilege IAM, no OpenAI key" width="100%" />

# 🤖 n8n AI Agent on Amazon Bedrock

### Build an AI agent in n8n whose brain is **Amazon Nova Pro**, running on Amazon Bedrock inside **your own AWS account**. No OpenAI key, no third party API, just a small IAM policy.

[![n8n](https://img.shields.io/badge/n8n-AI%20Agent-EA4B71?style=flat-square&logo=n8n&logoColor=white)](https://n8n.io)
[![Model](https://img.shields.io/badge/Model-Amazon%20Nova%20Pro-FF9900?style=flat-square&logo=amazonaws&logoColor=white)](https://aws.amazon.com/bedrock/nova/)
[![Bedrock](https://img.shields.io/badge/Amazon-Bedrock-232F3E?style=flat-square&logo=amazonaws&logoColor=white)](https://aws.amazon.com/bedrock/)
[![IAM](https://img.shields.io/badge/IAM-least%20privilege-12A150?style=flat-square)](#-least-privilege-iam)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=flat-square&logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![Series](https://img.shields.io/badge/n8n%20on%20AWS-series-7C3AED?style=flat-square)](https://www.youtube.com/playlist?list=PLUQvwk3sgTIg)
[![License: MIT](https://img.shields.io/badge/License-MIT-F5C518?style=flat-square)](LICENSE)
[![Playlist](https://img.shields.io/badge/YouTube-n8n%20on%20AWS%20playlist-FF0000?style=flat-square&logo=youtube&logoColor=white)](https://www.youtube.com/playlist?list=PLUQvwk3sgTIg)

[![Stars](https://img.shields.io/github/stars/simplynadaf/n8n-bedrock-chat-agent-on-aws?style=social)](https://github.com/simplynadaf/n8n-bedrock-chat-agent-on-aws/stargazers)
[![Forks](https://img.shields.io/github/forks/simplynadaf/n8n-bedrock-chat-agent-on-aws?style=social)](https://github.com/simplynadaf/n8n-bedrock-chat-agent-on-aws/network/members)

> ### Three nodes on the n8n canvas, one IAM user, and Nova Pro answers in about a second. The model list starts empty on purpose, then three read only permissions fill it live.

<table align="center">
<tr>
<td align="center"><b>0.96 to 1.18 s</b><br/>per Bedrock reply<br/><sub>three live calls, n8n logs</sub></td>
<td align="center"><b>3 nodes</b><br/>Chat trigger, AI Agent,<br/>AWS Bedrock Chat Model</td>
<td align="center"><b>5 IAM actions</b><br/>2 invoke + 3 list<br/><sub>Bedrock only</sub></td>
<td align="center"><b>0</b><br/>OpenAI keys<br/><sub>model stays in your account</sub></td>
</tr>
</table>

[🤔 What It Does](#-what-it-does) · [📸 See It Live](#-see-it-live) · [🧠 How It Works](#-how-it-works) · [🚀 Getting Started](#-getting-started) · [🔐 IAM](#-least-privilege-iam) · [🐛 Troubleshooting](#-troubleshooting) · [❓ FAQ](#-faq) · [🎬 Video](#-video-article-and-series)

</div>

---

<img src="images/banners/01-what.png" alt="01 What It Does" width="100%" />

## 🤔 What It Does

Most "AI in n8n" tutorials start with an **OpenAI key**: a third party API, a separate bill, and your prompts leaving your account. If you already run on AWS, you do not need any of that.

**Amazon Bedrock** gives you models like Amazon Nova, Claude and Llama behind one AWS API, billed to your AWS account and controlled by IAM. n8n ships a bundled **AWS Bedrock Chat Model** node (`lmChatAwsBedrock`) that plugs straight into the **AI Agent** node. So the whole agent is built on the canvas, and the only "code" is a small IAM policy.

<table>
<tr>
<td width="25%" valign="top">

**🧱 1. Self host n8n**
- Amazon Linux 2023 on EC2
- Docker + Compose v2
- n8n + Postgres, hardened baseline from [secure-n8n-on-aws](https://github.com/simplynadaf/secure-n8n-on-aws)

</td>
<td width="25%" valign="top">

**🤖 2. Build the agent**
- **On chat message** trigger
- **AI Agent** node
- **AWS Bedrock Chat Model** sub node
- Model: **US Nova Pro**

</td>
<td width="25%" valign="top">

**🔑 3. Scoped credential**
- A throwaway IAM user
- Starts **invoke only**
- n8n tests it on save
- Separate from every other credential

</td>
<td width="25%" valign="top">

**🔍 4. The IAM proof**
- Model list is **empty** at first
- Add three **list** actions live
- The list fills from Bedrock
- Real answers, then teardown

</td>
</tr>
</table>

> 🔐 Least privilege by design: the credential n8n uses can only talk to Bedrock. It is separate from the EC2 instance role. Use test data while you follow along, and tear the demo user down when you are done.

---

<img src="images/banners/02-live.png" alt="02 See It Live" width="100%" />

## 📸 See It Live

Real screenshots from the recorded build. Nothing is mocked: real `aws iam` calls, a real credential test in n8n, real Amazon Nova Pro answers.

| 1️⃣ Chat trigger + AI Agent | 2️⃣ The starting policy: invoke only |
|---|---|
| <img src="images/01-canvas.png" alt="Chat trigger and AI Agent on the n8n canvas, the agent still needs a chat model" width="440"> | <img src="images/02-policy.png" alt="Invoke only IAM policy shown in the terminal" width="440"> |
| **3️⃣ n8n tests the credential** | **4️⃣ Model list is empty (no list permissions)** |
| <img src="images/03-credential-ok.png" alt="n8n AWS credential: Connection tested successfully" width="440"> | <img src="images/04-empty-list.png" alt="Empty model dropdown showing No data" width="440"> |
| **5️⃣ Grant three read only actions** | **6️⃣ Pick US Nova Pro** |
| <img src="images/05-grant.png" alt="grant-list-perms.sh attaching the discovery permissions" width="440"> | <img src="images/06-nova-pro.png" alt="US Nova Pro selected in the AWS Bedrock Chat Model node" width="440"> |
| **7️⃣ A real Nova Pro answer** | **8️⃣ Logs: time and tokens for each call** |
| <img src="images/07-chat-answer.png" alt="Nova Pro answer in the n8n chat, with the logs showing input and output" width="440"> | <img src="images/08-logs.png" alt="n8n logs showing Success in 571ms and the token count" width="440"> |
| **9️⃣ The finished workflow** | **🔟 Teardown: key, policies and user deleted** |
| <img src="images/09-workflow.png" alt="The finished n8n workflow: chat trigger, AI Agent and AWS Bedrock Chat Model" width="440"> | <img src="images/10-teardown.png" alt="teardown-demo-iam.sh deleting the access key, both policies and the demo user" width="440"> |

**A real exchange from the take** (US Nova Pro, Bedrock call finished in 956 ms, about 47 tokens):

```text
You     : In two short sentences, what does least privilege mean for an AWS IAM user?
Nova Pro: Least privilege for an AWS IAM user means granting only the permissions
          necessary to perform their job functions, minimizing access to sensitive
          resources and reducing security risks.
```

The three calls in the recording finished in **0.96 s, 1.18 s and 0.99 s** (the "Success in" time n8n shows in its logs). Your times will vary with region and load.

---

<img src="images/banners/03-arch.png" alt="03 How It Works" width="100%" />

## 🧠 How It Works

<p align="center"><img src="images/diagram.png" alt="How the workflow works: chat message, AI Agent, AWS Bedrock Chat Model in n8n on EC2, signed call with the IAM access key to US Nova Pro on Amazon Bedrock in your AWS account" width="900"></p>

| Step | What happens | Where |
|---|---|---|
| 1 | You type a message in the n8n chat | n8n on your EC2 |
| 2 | The **AI Agent** hands it to its chat model | n8n |
| 3 | **AWS Bedrock Chat Model** signs the call with the IAM access key | n8n → AWS |
| 4 | **US Nova Pro** (`us.amazon.nova-pro-v1:0`) answers through the US cross region inference profile | Amazon Bedrock |
| 5 | The reply shows in the chat, with time and tokens in the logs | n8n |

### 📊 Before vs after the list permissions

| | ❌ Invoke only | ✅ Invoke + list |
|---|---|---|
| Model list in n8n | **empty** ("No data") | **full** list from Bedrock |
| `bedrock:ListFoundationModels` | denied | allowed |
| `bedrock:ListInferenceProfiles` | denied | allowed |
| Profile only models (Nova, newer Claude) | not visible | visible as inference profiles |
| Invoke a model | works if you type the ID by hand | works, and you can pick it |
| Credential scope | Bedrock only | Bedrock only |

### 🛠️ Tech stack

| Part | Technology |
|---|---|
| ⚙️ Automation | [n8n](https://n8n.io) `1.123.x` (Docker) |
| ☁️ Cloud | AWS EC2, Amazon Linux 2023 |
| 📦 Runtime | Docker Compose (n8n + PostgreSQL 16) |
| 🤖 Model | Amazon Nova Pro on [Amazon Bedrock](https://aws.amazon.com/bedrock/), US inference profile |
| 🧩 n8n nodes | On chat message (or Manual trigger), AI Agent, AWS Bedrock Chat Model |
| 🛡️ Access | IAM user scoped to Bedrock only |
| 🌐 Production TLS | [Caddy 2](https://caddyserver.com) hardened baseline (from [secure-n8n-on-aws](https://github.com/simplynadaf/secure-n8n-on-aws)) |

---

<img src="images/banners/04-start.png" alt="04 Getting Started" width="100%" />

## 🚀 Getting Started

### 📋 Prerequisites

- ✅ An **Amazon Linux 2023** EC2 instance with SSH access
- ✅ AWS CLI with an admin session, only to create the throwaway demo user
- ✅ Bedrock **model access** for Amazon Nova Pro in `us-east-1` (listing works without it, invoking does not)

### 1️⃣ Self host n8n

```bash
git clone https://github.com/simplynadaf/n8n-bedrock-chat-agent-on-aws.git
cd n8n-bedrock-chat-agent-on-aws

# Docker + the Compose v2 plugin (Amazon Linux 2023 does not bundle Compose)
sudo dnf install -y docker
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -fsSL https://github.com/docker/compose/releases/download/v2.29.7/docker-compose-linux-x86_64 \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
sudo systemctl enable --now docker

cd hardened
cp .env.example .env      # edit it, or load secrets from AWS Secrets Manager (see secure-n8n-on-aws)
sudo docker compose up -d
```

Open your n8n URL, finish the first run wizard, and you land on an empty canvas.

### 2️⃣ Build the agent

1. New workflow, add the **On chat message** trigger.
2. Add the **AI Agent** node. It shows a red mark until it has a chat model.
3. On the agent's **Chat Model** port, add **AWS Bedrock Chat Model**. It ships with n8n.

Or import [`workflow/n8n-bedrock-agent.json`](workflow/n8n-bedrock-agent.json) (Manual trigger, AI Agent, AWS Bedrock Chat Model), then attach your credential and pick the model.

### 3️⃣ Create the invoke only IAM user

```bash
./scripts/create-demo-iam.sh
```

It creates the user, attaches the invoke only policy, and prints the Access Key ID. The secret is masked on screen; read it from the key file (only you can read it, and teardown deletes it):

```bash
cat /tmp/ep2-iam-keys.env    # EP2_AK=... and EP2_SK=...
```

In n8n, open **Credential to connect with → Create new credential → AWS (IAM)**, region `us-east-1`, enter the key ID and secret, and save. n8n should say **Connection tested successfully**.

### 4️⃣ See the empty list, then fix it

Set **Model Source** to **Inference Profiles** and open **Model**: it says **No data**. Now add the three read only actions:

```bash
./scripts/grant-list-perms.sh
```

Close and reopen the node. The model list is full. Search **Nova Pro** and pick **US Nova Pro**.

### 5️⃣ Chat with it

Back on the canvas, save, click **Open chat**, and ask something. The reply comes from Nova Pro, and the logs show the Bedrock time and tokens.

### 6️⃣ Tear down

```bash
./scripts/teardown-demo-iam.sh    # deletes the access key, both policies, and the user
cd hardened && sudo docker compose down
```

### 📁 Project structure

```text
n8n-bedrock-chat-agent-on-aws/
├── README.md
├── LICENSE
├── iam/
│   ├── bedrock-chat-model-policy-BEFORE-no-list.json   # invoke only (empty model list)
│   └── bedrock-chat-model-policy.json                  # invoke + list (final)
├── scripts/
│   ├── create-demo-iam.sh       # throwaway user + both policies, invoke only attached
│   ├── grant-list-perms.sh      # attach the list permissions (the fix)
│   └── teardown-demo-iam.sh     # remove the key, policies and user
├── workflow/
│   └── n8n-bedrock-agent.json   # importable: Manual trigger, AI Agent, AWS Bedrock Chat Model
├── hardened/                    # n8n hardened baseline from [secure-n8n-on-aws](https://github.com/simplynadaf/secure-n8n-on-aws)
│   ├── docker-compose.yml       # n8n + Postgres + Caddy, no public 5678
│   ├── Caddyfile                # TLS + IP restricted editor
│   └── .env.example
├── images/                      # cover, section banners, diagram, screenshots
└── docs/                        # brand.html + render.py that draw the cover and banners
```

---

<img src="images/banners/05-iam.png" alt="05 Least Privilege IAM" width="100%" />

## 🔐 Least Privilege IAM

The final policy, exactly as in [`iam/bedrock-chat-model-policy.json`](iam/bedrock-chat-model-policy.json). It can **list** and **invoke** Bedrock models, nothing else:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "BedrockModelDiscoveryForDropdown",
      "Effect": "Allow",
      "Action": [
        "bedrock:ListFoundationModels",
        "bedrock:ListInferenceProfiles",
        "bedrock:GetInferenceProfile"
      ],
      "Resource": "*"
    },
    {
      "Sid": "BedrockInvokeForAgentRun",
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel",
        "bedrock:InvokeModelWithResponseStream"
      ],
      "Resource": [
        "arn:aws:bedrock:us-east-1::foundation-model/*",
        "arn:aws:bedrock:us-east-1:*:inference-profile/*",
        "arn:aws:bedrock:*::foundation-model/*",
        "arn:aws:bedrock:*:*:inference-profile/*"
      ]
    }
  ]
}
```

**Why `"Resource": "*"` for the list actions?** List calls read the model catalog. They are not tied to one model, so AWS needs `*` there. They cannot run anything.

**Why the `*` regions on invoke?** US Nova Pro is a **cross region inference profile**. Bedrock can route the call to `us-east-1`, `us-east-2` or `us-west-2`, so invoke must cover the model in those regions too. To tighten it, replace the `*` account in the profile ARN with your account ID.

### 🔍 Why the model list was empty

n8n fills the model list with live Bedrock **list** calls. An invoke only key can still call a model, but it cannot list any, so the list says "No data". That is least privilege working, not a bug. And in `us-east-1` most current chat models (Nova, newer Claude, Llama 4) are only offered as **inference profiles**, so you need `ListInferenceProfiles` to see them.

- [`iam/bedrock-chat-model-policy-BEFORE-no-list.json`](iam/bedrock-chat-model-policy-BEFORE-no-list.json): invoke only, the empty list.
- [`iam/bedrock-chat-model-policy.json`](iam/bedrock-chat-model-policy.json): adds the three list actions, the list fills.

### 🚀 Production upgrade: AgentCore

When one chat model node is not enough, AWS publishes a verified community node, `@aws/n8n-nodes-agentcore`, with memory across sessions, real tools and session isolation inside your VPC. Install it from **Settings → Community Nodes**.

> ⚠️ AgentCore creates **billed** resources (runtime, managed memory, VPC endpoints). Treat it as the production path and clean up when you are done. It is covered in a later episode.

### ⚙️ Customization

| What | Where |
|---|---|
| Change the model | AWS Bedrock Chat Model → Model, or the workflow JSON |
| Change the region | the n8n AWS (IAM) credential + `AWS_REGION` for `create-demo-iam.sh` |
| Tighten the invoke ARNs | `iam/bedrock-chat-model-policy.json` |
| Use temporary credentials | n8n **AWS (Assume Role)** credential + an IAM role |
| Change the n8n version | `hardened/docker-compose.yml` → `image:` |
| Domain and admin IP for TLS | `hardened/Caddyfile` |

---

<img src="images/banners/06-debug.png" alt="06 Troubleshooting" width="100%" />

## 🐛 Troubleshooting

| What you see | Why | Fix |
|---|---|---|
| Model list says **No data** | The key has no list permissions | Run `./scripts/grant-list-perms.sh`, wait about 10 s, reopen the node |
| **No message found in Bedrock response** on every chat | Empty or wrong credential, or no model picked | Re-enter and save the credential, check the Model field shows US Nova Pro |
| Old models show, but no Nova or newer Claude | Those are inference profile only | Set Model Source to **Inference Profiles** and allow `ListInferenceProfiles` |
| `AccessDeniedException` when you chat | No invoke permission for that region, or model access not granted | Keep the `*` region ARNs, grant model access in the Bedrock console |
| Credential test fails right after creating the key | IAM is eventually consistent | Wait ten seconds and save again |
| `create-demo-iam.sh` AccessDenied | Not an admin session | Run it with a role that can create IAM users and policies |
| `docker compose` not found | Amazon Linux 2023 does not bundle Compose | Install the Compose v2 plugin (Getting Started step 1) |
| n8n not reachable | It needs a few seconds after `compose up` | `sudo docker compose ps` and check the n8n container logs |

### 🔐 Security

- The n8n → Bedrock credential is scoped to **Bedrock only** and is separate from the EC2 instance role.
- **Never commit access keys.** `.gitignore` ignores `.env`. The demo secret is masked on screen, kept in a `chmod 600` file, and removed by teardown.
- For real use, prefer **temporary credentials** (n8n **AWS (Assume Role)**, IAM Identity Center) over long lived keys.

Found a security issue in this repo? Please use [private vulnerability reporting](https://github.com/simplynadaf/n8n-bedrock-chat-agent-on-aws/security/advisories/new) instead of a public issue. For n8n itself, use the [n8n security advisories](https://github.com/n8n-io/n8n/security/advisories).

---

<img src="images/banners/07-faq.png" alt="07 FAQ" width="100%" />

## ❓ FAQ

<details>
<summary><b>Do I need an OpenAI or any third party API key?</b></summary>

No. The AI Agent talks to **Amazon Bedrock** with an IAM credential in your own AWS account. No third party key, no separate bill.
</details>

<details>
<summary><b>Why Nova Pro?</b></summary>

It is an Amazon model available in Bedrock through the US inference profile, fast (about a second per call in the recording) and a good fit for a general agent. You can switch the model in the node at any time; keep the invoke ARNs in the policy matching.
</details>

<details>
<summary><b>Why was the model list empty at first?</b></summary>

The demo user starts invoke only. n8n fills the list with `ListFoundationModels` and `ListInferenceProfiles`. Without them there is nothing to list. `grant-list-perms.sh` adds them and the list fills.
</details>

<details>
<summary><b>Do I need to grant Bedrock model access?</b></summary>

Yes, to invoke. Listing works without it, but calling a model needs access granted in the Bedrock console for that model.
</details>

<details>
<summary><b>Can I use temporary credentials instead of an access key?</b></summary>

Yes, and you should for anything real. Use n8n's **AWS (Assume Role)** credential with an IAM role. The demo uses a throwaway user only to keep the walkthrough self contained.
</details>

<details>
<summary><b>Is this the same n8n as secure-n8n-on-aws?</b></summary>

Yes. The `hardened/` baseline (no public 5678, Postgres, Caddy TLS) comes from [secure-n8n-on-aws](https://github.com/simplynadaf/secure-n8n-on-aws), so you build the agent on a properly self hosted n8n.
</details>

---

<img src="images/banners/08-series.png" alt="08 Video, Article and Series" width="100%" />

## 🎬 Video, Article and Series

▶️ **Full series playlist:** [n8n on AWS: Zero to AI Agent](https://www.youtube.com/playlist?list=PLUQvwk3sgTIg)

📺 **Video walkthrough:** _coming soon_ · 📝 **Dev.to article:** _coming soon_

| Build | Repo |
|---|---|
| 🔒 Secure self hosted n8n on AWS | [secure-n8n-on-aws](https://github.com/simplynadaf/secure-n8n-on-aws) |
| 🧱 Self host n8n on EC2 | [self-host-n8n-on-ec2](https://github.com/simplynadaf/self-host-n8n-on-ec2) |
| **🤖 n8n AI agent on Amazon Bedrock with Nova Pro (this repo)** | **you are here** |
| 📚 Production RAG agent with Nova Pro | [n8n-bedrock-rag-agent-on-aws](https://github.com/simplynadaf/n8n-bedrock-rag-agent-on-aws) |
| 🚨 AWS ops agent: investigates real alarms, reboots only after you approve | [n8n-bedrock-ops-agent-on-aws](https://github.com/simplynadaf/n8n-bedrock-ops-agent-on-aws) |

---

## 🤝 Contributing

Ideas that would help:

- 🏗️ Terraform or CloudFormation for the demo IAM user and policies
- 🔁 An **AWS (Assume Role)** variant with temporary credentials
- 🧰 More example workflows (RAG over S3, a tool using agent with HTTP tools)
- ✅ A GitHub Action that validates the IAM JSON and the workflow export

Fork, create a branch, commit, and open a pull request.

## 📝 License

MIT. See [LICENSE](LICENSE).

## ⭐ Star History

[![Star History Chart](https://api.star-history.com/svg?repos=simplynadaf/n8n-bedrock-chat-agent-on-aws&type=Date)](https://star-history.com/#simplynadaf/n8n-bedrock-chat-agent-on-aws&Date)

---

<div align="center">

### 👨‍💻 Sarvar Nadaf

Cloud Architect · AI Infrastructure & DevOps

[![Website](https://img.shields.io/badge/Web-sarvarnadaf.com-EA4B71?style=flat-square&logo=googlechrome&logoColor=white)](https://sarvarnadaf.com)
[![YouTube](https://img.shields.io/badge/YouTube-@sarvar--nadaf-FF0000?style=flat-square&logo=youtube&logoColor=white)](https://www.youtube.com/@sarvar-nadaf)
[![Dev.to](https://img.shields.io/badge/Dev.to-@sarvar__04-0A0A0A?style=flat-square&logo=devdotto&logoColor=white)](https://dev.to/sarvar_04)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-sarvar04-0A66C2?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/sarvar04/)
[![X](https://img.shields.io/badge/X-@SarvarN__04-000000?style=flat-square&logo=x&logoColor=white)](https://x.com/SarvarN_04)
[![GitHub](https://img.shields.io/badge/GitHub-simplynadaf-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/simplynadaf)

**If this helped you run an n8n agent on Bedrock, a ⭐ helps others find it.**

</div>
