# croacworks/install

Scripts públicos de instalação para os sistemas Croacworks.
Cada script é um bootstrapper standalone — não contém segredos.

## Como usar

Execute no VPS como root ou usuário de deploy:

```bash
bash <(curl -sL https://raw.githubusercontent.com/croacworks/install/main/<script>.sh)
```

## Sistemas disponíveis

| Script | Sistema | Repositório privado |
|---|---|---|
| `portal-basic.sh` | Portal Basic | `croacworks/portal-basic` |

## O que cada script faz

1. Pede o **GitHub Token** (PAT) interativamente — nunca fica na URL
2. Clona o repositório privado do sistema
3. Salva o token em `key.txt` (chmod 600) para uso pelo Composer
4. Remove a credencial global do git
5. Executa `install.sh` dentro do repositório, que orquestra todo o resto:
   - Configura o `.env` via prompts
   - Cria redes Docker externas
   - Sobe os containers
   - Instala dependências Composer (incluindo `croacworks/yii2-basics`)
   - Roda migrations
   - Ajusta symlinks e permissões

## Token necessário

GitHub Personal Access Token (PAT) com acesso de leitura (`Contents: read-only`) aos repositórios:
- O repositório do sistema (ex: `croacworks/portal-basic`)
- `croacworks/yii2-basics` (dependência privada do Composer)

Gere em: **GitHub → Settings → Developer settings → Personal access tokens → Fine-grained tokens**
