# Define os plugins necessários para executar o build.
packer {
  required_plugins {
    # Plugin responsável por construir imagens na AWS (AMI).
    amazon = {
      # Origem oficial do plugin.
      source = "github.com/hashicorp/amazon"

      # Aceita versões compatíveis com a versão 1.x.
      version = "~> 1"
    }

    # Plugin que fornece o provisioner "ansible-local".
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1"
    }
  }
}

# Variáveis: permitem mudar região e tipo de máquina sem editar o resto do arquivo.
variable "region" {
  type    = string
  default = "us-east-2"
}

variable "instance_type" {
  type    = string
  # Tipo elegível ao nível gratuito (Free Tier).
  default = "t3.micro"
}

# Gera um carimbo de data/hora para dar um nome único à imagem.
locals {
  timestamp = regex_replace(timestamp(), "[- TZ:]", "")
}

# Define a origem da imagem que será construída.
# O builder "amazon-ebs" cria uma instância EC2 temporária, configura,
# gera a AMI a partir do disco (EBS) e depois apaga a instância temporária.
source "amazon-ebs" "ubuntu" {
  # Região da AWS onde a imagem será criada.
  region = var.region

  # Tipo da instância temporária usada durante o build.
  instance_type = var.instance_type

  # Nome da AMI final (precisa ser único na conta).
  ami_name        = "desafio-apache-${local.timestamp}"
  ami_description = "Ubuntu 24.04 com Apache configurado via Packer e Ansible"

  # Imagem-base: busca a AMI oficial mais recente do Ubuntu 24.04 (Canonical).
  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    # ID da conta oficial da Canonical na AWS.
    owners      = ["099720109477"]
    most_recent = true
  }

  # Usuário padrão das imagens Ubuntu na AWS.
  # O Packer cria uma chave SSH temporária para se conectar com ele.
  ssh_username = "ubuntu"

  # Tags para identificar a AMI no console da AWS.
  tags = {
    Name    = "desafio-apache"
    Projeto = "desafio-packer"
    Base    = "{{ .SourceAMIName }}"
  }

  # Tags da instância temporária (ajuda a identificar durante o build).
  run_tags = {
    Name = "packer-build-desafio"
  }
}

# Define o processo de construção da imagem.
build {
  # Nome identificador deste processo no Packer.
  name = "desafio-apache"

  # Indica qual origem de imagem será utilizada.
  sources = ["source.amazon-ebs.ubuntu"]

  # Primeira etapa: prepara o ambiente temporário.
  provisioner "shell" {
    inline = [
      # Aguarda o cloud-init terminar (evita conflito com o apt na inicialização).
      "cloud-init status --wait",

      # Atualiza a lista de pacotes do Ubuntu.
      "sudo apt-get update",

      # Instala Python e Ansible na instância temporária.
      # O Ansible executará o playbook durante o build.
      "sudo DEBIAN_FRONTEND=noninteractive apt-get install -y python3 ansible-core"
    ]
  }

  # Segunda etapa: envia o playbook e executa o Ansible na instância.
  provisioner "ansible-local" {
    # Arquivo que contém as tarefas de configuração.
    playbook_file = "apache.yml"

    # Argumentos adicionais enviados ao Ansible.
    extra_arguments = [
      # Executa as tarefas localmente.
      "--connection=local",

      # Usa localhost como destino das tarefas.
      "--inventory=localhost,"
    ]
  }

  # Pós-processamento: gera um arquivo com o ID da AMI criada (serve de evidência).
  post-processor "manifest" {
    output     = "manifest.json"
    strip_path = true
  }
}
