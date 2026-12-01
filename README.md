# Desafio - Packer + Ansible na AWS

Criação de uma imagem de máquina virtual (AMI) com o Apache já configurado, usando o Packer e o Ansible. Depois, uma instância EC2 foi criada a partir dessa imagem para validar a página HTML.

- **Provedor:** AWS, região `us-east-2` (Ohio)
- **Imagem-base:** Ubuntu 24.04
- **Instância:** `t3.micro`
- **AMI gerada:** `ami-0685f785d78bd37ed`

## Estrutura

```
packer-aws/
├── desafio.pkr.hcl   # configuração do Packer
├── apache.yml        # playbook Ansible (Apache + página HTML)
├── manifest.json     # gerado pelo Packer com o ID da AMI
├── .gitignore        # impede o envio de credenciais
├── README.md
└── evidencias/       # prints da execução
```

## O que foi feito

1. Instalação do Packer, Ansible e AWS CLI.
2. Configuração das credenciais com `aws configure` (fora do repositório).
3. `packer init`, `packer validate` e `packer build`: o Packer subiu uma instância temporária, instalou o Ansible, executou o `apache.yml` e gerou a AMI.
4. Criação de um Security Group liberando a porta 80.
5. Criação de uma instância a partir da AMI.
6. Teste com `curl` no IP público, retornando a página personalizada.
7. Remoção dos recursos criados.

## Problema encontrado

O primeiro build foi feito na região `us-east-1` e falhou com erro de permissão. A conta tem uma política da organização (SCP) que bloqueia essa região. O build foi refeito em `us-east-2`.

![Erro na região us-east-1](evidencias/erro-regiao-us-east-1.png)

## Evidências

| Evidência | Arquivo |
|---|---|
| Packer e Ansible instalados | `evidencias/00-ferramentas-instaladas.png` |
| Credenciais configuradas (chaves ocultadas) | `evidencias/01-credenciais-aws-configuradas.png` |
| Build do Packer concluído | `evidencias/02-packer-build-concluido.png` |
| AMI disponível | `evidencias/03-ami-disponivel.png` |
| Security Group e instância criada | `evidencias/04-security-group-e-instancia.png` |
| Acesso HTTP à página | `evidencias/05-validacao-http.png` |
| Erro na região us-east-1 | `evidencias/erro-regiao-us-east-1.png` |
