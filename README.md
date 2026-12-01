# Desafio - Packer + Ansible na AWS

Construção de uma imagem de máquina virtual (AMI) com Apache configurado, usando
**HashiCorp Packer** e **Ansible**, seguindo o conceito de infraestrutura imutável.

## Provedor utilizado

- **AWS** (Amazon Web Services), região `us-east-2` (Ohio)
- Imagem-base: Ubuntu 24.04 LTS (AMI oficial da Canonical)
- Tipo de instância: `t3.micro` (nível gratuito)
- AMI gerada: `ami-0685f785d78bd37ed`

Obs.: a região `us-east-1` estava bloqueada na conta por uma política da organização (SCP),
por isso o build foi feito em `us-east-2`.

## Arquivos

| Arquivo | Descrição |
|---|---|
| `desafio.pkr.hcl` | Configuração do Packer (plugin, imagem-base, provisionamento) |
| `apache.yml` | Playbook Ansible que instala o Apache e cria a página HTML |
| `evidencias/` | Prints da execução |

## Etapas executadas

1. Instalação do Packer, Ansible e AWS CLI no Ubuntu (WSL).
2. Configuração das credenciais da AWS com `aws configure` (usuário IAM, fora do repositório).
3. `packer init` e `packer validate` para preparar e validar a configuração.
4. `packer build` para criar a AMI:
   - o Packer sobe uma instância EC2 temporária;
   - o provisioner `shell` instala o Ansible;
   - o provisioner `ansible-local` executa o `apache.yml`;
   - o Packer gera a AMI e apaga a instância temporária.
5. Verificação da AMI no console EC2 (AMIs).
6. Criação de um Security Group liberando a porta 80 (HTTP).
7. Criação de uma instância EC2 a partir da AMI gerada.
8. Acesso HTTP ao IP público da instância (`curl`), exibindo a página personalizada.
9. Remoção dos recursos (instância, AMI, snapshot e Security Group) ao final.

## Evidências

| Evidência | Arquivo |
|---|---|
| Packer e Ansible instalados | `evidencias/00-ferramentas-instaladas.png` |
| Credenciais AWS configuradas (chaves ocultadas) | `evidencias/01-credenciais-aws-configuradas.png` |
| Build do Packer concluído | `evidencias/02-packer-build-concluido.png` |
| AMI disponível na AWS | `evidencias/03-ami-disponivel.png` |
| Security Group e instância criada a partir da AMI | `evidencias/04-security-group-e-instancia.png` |
| Acesso HTTP retornando a página personalizada | `evidencias/05-validacao-http.png` |

## Segurança

Nenhuma credencial, chave ou token está neste repositório. As credenciais da AWS
ficam apenas em `~/.aws/` na máquina local (ver `.gitignore`).
