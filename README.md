# Criptomoeda-Token-
Alguns projetos com licença do MIT



Sowise (SWI)

Token ERC-20 em Solidity criado por **Ciber-E (Cristino Gomes)** para **fins de estudo e acadêmicos**.

Este contrato **não foi auditado** e não tem testes automatizados. Use em ambiente de aprendizado ou em redes de teste. Não use com valores reais sem uma revisão de segurança.

---

## Objetivo e forma de uso

O Sowise é um token ERC-20 simples e totalmente comentado em português, pensado para quem quer **estudar como um token funciona por dentro**: saldo, transferência, autorização (`approve`), queima (`burn`) e controle de dono.

Como usar:

- **Estudar**: leia o arquivo `contracts/Sowise.sol` de cima para baixo. Ele está na ordem de leitura: `SafeMath`, `Context`, `IERC20`, `Ownable`, `ERC20` e, por fim, `Sowise`.
- **Testar**: faça o deploy numa VM do Remix ou numa rede de teste (veja [Como colocar no Remix](#como-colocar-no-remix)).
- **Adaptar**: copie o projeto, mude nome, símbolo e quantidade (veja [Quantidade de moedas](#quantidade-de-moedas-e-onde-editar)) e faça o seu próprio token de estudo.

### Características

| Campo | Valor |
|---|---|
| Nome | Sowise |
| Símbolo | SWI |
| Decimais | 18 |
| Supply total | 400.000.000 SWI |
| Dono inicial | Carteira que faz o deploy |
| Solidity | 0.7.6 |
| Licença | MIT |

- Todo o supply é criado no deploy e entregue ao dono.
- **Não existe função de mint**: o supply só pode diminuir, por queima.
- Qualquer holder pode queimar os próprios tokens (`burn` / `burnFrom`).
- Troca de dono em duas etapas (`transferOwnership` + `acceptOwnership`), para não perder o controle por um endereço digitado errado.
- O dono é a carteira que faz o deploy. Nenhum endereço fica fixo no código.

### Funções

**ERC-20 padrão**

| Função | O que faz |
|---|---|
| `name()` / `symbol()` / `decimals()` | Dados do token |
| `totalSupply()` | Supply atual (diminui com burns) |
| `balanceOf(account)` | Saldo de um endereço |
| `transfer(recipient, amount)` | Envia tokens |
| `approve(spender, amount)` | Autoriza um endereço a gastar seus tokens |
| `allowance(owner, spender)` | Consulta uma autorização |
| `transferFrom(sender, recipient, amount)` | Envia tokens usando uma autorização |
| `increaseAllowance` / `decreaseAllowance` | Ajusta uma autorização sem sobrescrevê-la |

**Queima**

| Função | O que faz |
|---|---|
| `burn(amount)` | Queima tokens da sua própria carteira |
| `burnFrom(account, amount)` | Queima tokens de outra carteira, usando a autorização dada a você |

**Dono**

| Função | O que faz |
|---|---|
| `owner()` | Endereço do dono atual |
| `transferOwnership(newOwner)` | Só o dono. Indica o novo dono (fica pendente) |
| `acceptOwnership()` | Só o dono pendente. Conclui a troca |
| `withdraw(amount, token)` | Só o dono. Saca tokens ERC-20 (ou POL, com `token = address(0)`) que estejam no contrato |

---

## Quantidade de moedas e onde editar

O supply fixo é de **400.000.000 SWI**, definido no construtor do contrato `Sowise`, no arquivo `contracts/Sowise.sol` (linhas 253 a 257):

```solidity
constructor() {
    uint256 factor = 10 ** uint256(18);
    _name = "Sowise";
    _symbol = "SWI";
    _decimals = 18;
    _totalSupply = 400000000 * factor;   // <- quantidade de moedas
    ...
}
```

| O que mudar | Onde | Exemplo |
|---|---|---|
| Quantidade de moedas | `_totalSupply = 400000000 * factor;` | `1000000 * factor` para 1.000.000 de tokens |
| Nome do token | `_name = "Sowise";` | `"MeuToken"` |
| Símbolo | `_symbol = "SWI";` | `"MTK"` |
| Casas decimais | `_decimals = 18;` e `10 ** uint256(18)` | Mantenha os **dois** números iguais |

Observações:

- Escreva a quantidade **sem pontos e sem vírgulas**. O `factor` (10¹⁸) já cuida das casas decimais, então `400000000 * factor` significa 400 milhões de tokens inteiros.
- Se mudar as decimais, altere `_decimals` **e** o `18` dentro de `factor`. Os dois precisam ser o mesmo valor.
- Depois de editar, compile e faça o deploy de novo. Um contrato já publicado não pode ter o supply alterado.
- Também atualize o texto no topo do arquivo e este README, para não ficarem desatualizados.

---

## Como colocar no Remix

1. Abra o [Remix](https://remix.ethereum.org).
2. No painel **File Explorer**, crie um arquivo chamado `Sowise.sol` e cole o conteúdo de `contracts/Sowise.sol`. (Também dá para importar do GitHub pela opção **Clone** / **Load from GitHub**.)
3. Abra a aba **Solidity Compiler**:
   - Escolha a versão **0.7.6**.
   - Clique em **Compile Sowise.sol**.
4. Abra a aba **Deploy & Run Transactions**:
   - Em **Environment**, escolha uma **Remix VM** (para estudo) ou **Injected Provider - MetaMask** (para rede de teste ou Polygon).
   - Em **Account**, confirme a conta ativa. **Ela será o dono do contrato e receberá todo o supply.**
   - Em **Contract**, selecione **Sowise**.
5. Clique em **Deploy**. O construtor não tem argumentos. Se usar MetaMask, confirme a transação.
6. Confira em **Deployed Contracts**:
   - `name()` retorna `Sowise`
   - `symbol()` retorna `SWI`
   - `balanceOf(<sua carteira>)` retorna `400000000000000000000000000` (400.000.000 × 10¹⁸)

Para ver o token na carteira (MetaMask), use **Importar tokens** e informe o endereço do contrato gerado no deploy.

> Dica: se aparecer erro de versão, confira se o compilador está em **0.7.6**. O contrato usa `SafeMath` porque nessa versão o Solidity ainda não verifica overflow sozinho.

---

## Estrutura do repositório

```
sowise/
├── contracts/
│   └── Sowise.sol    # contrato completo (arquivo único)
├── LICENSE
└── README.md
```

## Notas de segurança

- Sem mint: ninguém pode criar tokens depois do deploy.
- O dono é definido pelo `msg.sender` no deploy. Confira qual conta está ativa antes de publicar.
- `withdraw` serve para recuperar tokens ERC-20 enviados por engano ao contrato.
- Código sem auditoria e sem testes automatizados neste repositório.

---

## Licença

Distribuído sob a **licença MIT**. Você pode usar, copiar, modificar e distribuir o código, inclusive para fins comerciais, desde que mantenha o aviso de copyright e a licença nas cópias. O software é fornecido "como está", sem garantias. Veja o arquivo [LICENSE](LICENSE).



## Autor

**Ciber-E (Cristino Gomes)**

