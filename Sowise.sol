// SPDX-License-Identifier: MIT
pragma solidity 0.7.6;

/**
 * @title Sowise (SWI)
 * @notice Token ERC-20 criado para fins de estudo e acadêmicos.
 * @dev Características:
 *  - Supply fixo de 400.000.000 SWI, criado no deploy (não há função de mint).
 *  - 18 casas decimais.
 *  - Qualquer holder pode queimar seus próprios tokens (burn / burnFrom).
 *  - Dono com transferência em duas etapas (transferOwnership + acceptOwnership).
 *  - O dono é a carteira que faz o deploy; nenhum endereço fica fixo no código.
 *
 * Este contrato não foi auditado. Não use com valores reais sem uma revisão de segurança.
 */

/* -------------------------------------------------------------------------- */
/*                                  Bibliotecas                               */
/* -------------------------------------------------------------------------- */

/// @dev Operações aritméticas com verificação de overflow/underflow (necessário no Solidity 0.7).
library SafeMath {
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");
        return c;
    }

    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        require(b <= a, "SafeMath: subtraction overflow");
        return a - b;
    }

    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        return a - b;
    }
}

/* -------------------------------------------------------------------------- */
/*                                Base e interface                            */
/* -------------------------------------------------------------------------- */

/// @dev Fornece quem está chamando a função atual.
abstract contract Context {
    function _msgSender() internal view virtual returns (address payable) {
        return msg.sender;
    }
}

/// @dev Interface padrão do ERC-20.
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}

/* -------------------------------------------------------------------------- */
/*                                    Ownable                                 */
/* -------------------------------------------------------------------------- */

/**
 * @dev Controle de dono com transferência em duas etapas:
 *  1. O dono atual chama `transferOwnership(novoDono)`.
 *  2. O novo dono chama `acceptOwnership()` para concluir.
 * Isso evita perder o controle do contrato por um endereço digitado errado.
 */
contract Ownable is Context {
    address private _owner;
    address private _pendingOwner;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /// @dev O dono inicial é quem faz o deploy do contrato.
    constructor() {
        address msgSender = _msgSender();
        _owner = msgSender;
        emit OwnershipTransferred(address(0), msgSender);
    }

    /// @notice Retorna o endereço do dono atual.
    function owner() public view returns (address) {
        return _owner;
    }

    modifier onlyOwner() {
        require(owner() == _msgSender(), "Ownable: caller is not the owner");
        _;
    }

    /// @notice Inicia a troca de dono. O novo dono precisa chamar `acceptOwnership()`.
    function transferOwnership(address newOwner) public virtual onlyOwner {
        require(newOwner != address(0), "Ownable: new owner is the zero address");
        _pendingOwner = newOwner;
    }

    /// @notice Conclui a troca de dono. Só pode ser chamada pelo dono pendente.
    function acceptOwnership() public virtual {
        require(_msgSender() == _pendingOwner, "Ownable: only new owner can accept ownership");
        address previous = _owner;
        _owner = _pendingOwner;
        _pendingOwner = address(0);
        emit OwnershipTransferred(previous, _owner);
    }
}

/* -------------------------------------------------------------------------- */
/*                                    ERC-20                                  */
/* -------------------------------------------------------------------------- */

/// @dev Implementação do ERC-20 com funções de queima (burn).
contract ERC20 is Context, IERC20 {
    using SafeMath for uint256;

    // Estas variáveis são `internal` para que o contrato final (Sowise) possa preenchê-las no construtor.
    mapping(address => uint256) internal _balances;
    mapping(address => mapping(address => uint256)) internal _allowances;
    uint256 internal _totalSupply;
    string internal _name;
    string internal _symbol;
    uint8 internal _decimals;

    /// @notice Nome do token.
    function name() public view returns (string memory) {
        return _name;
    }

    /// @notice Símbolo do token.
    function symbol() public view returns (string memory) {
        return _symbol;
    }

    /// @notice Número de casas decimais.
    function decimals() public view returns (uint8) {
        return _decimals;
    }

    /// @notice Supply total atual (diminui quando tokens são queimados).
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    /// @notice Saldo de um endereço.
    function balanceOf(address account) public view override returns (uint256) {
        return _balances[account];
    }

    /// @notice Transfere `amount` do chamador para `recipient`.
    function transfer(address recipient, uint256 amount) public virtual override returns (bool) {
        _transfer(_msgSender(), recipient, amount);
        return true;
    }

    /// @notice Quanto `spender` ainda pode gastar em nome de `owner_`.
    function allowance(address owner_, address spender) public view virtual override returns (uint256) {
        return _allowances[owner_][spender];
    }

    /// @notice Autoriza `spender` a gastar até `amount` em nome do chamador.
    function approve(address spender, uint256 amount) public virtual override returns (bool) {
        _approve(_msgSender(), spender, amount);
        return true;
    }

    /// @notice Transfere `amount` de `sender` para `recipient`, usando a autorização dada ao chamador.
    function transferFrom(address sender, address recipient, uint256 amount) public virtual override returns (bool) {
        _transfer(sender, recipient, amount);
        _approve(
            sender,
            _msgSender(),
            _allowances[sender][_msgSender()].sub(amount, "ERC20: transfer amount exceeds allowance")
        );
        return true;
    }

    /// @notice Aumenta a autorização de `spender` em `addedValue`.
    function increaseAllowance(address spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }

    /// @notice Diminui a autorização de `spender` em `subtractedValue`.
    function decreaseAllowance(address spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(
            _msgSender(),
            spender,
            _allowances[_msgSender()][spender].sub(subtractedValue, "ERC20: decreased allowance below zero")
        );
        return true;
    }

    /// @notice Queima `amount` tokens do chamador, reduzindo o supply total.
    function burn(uint256 amount) public virtual {
        _burn(_msgSender(), amount);
    }

    /// @notice Queima `amount` tokens de `account`, usando a autorização dada ao chamador.
    function burnFrom(address account, uint256 amount) public virtual {
        uint256 decreasedAllowance = allowance(account, _msgSender()).sub(
            amount,
            "ERC20: burn amount exceeds allowance"
        );
        _approve(account, _msgSender(), decreasedAllowance);
        _burn(account, amount);
    }

    function _transfer(address sender, address recipient, uint256 amount) internal virtual {
        require(sender != address(0), "ERC20: transfer from the zero address");
        require(recipient != address(0), "ERC20: transfer to the zero address");

        _beforeTokenTransfer(sender, recipient, amount);

        _balances[sender] = _balances[sender].sub(amount, "ERC20: transfer amount exceeds balance");
        _balances[recipient] = _balances[recipient].add(amount);
        emit Transfer(sender, recipient, amount);
    }

    function _burn(address account, uint256 amount) internal virtual {
        require(account != address(0), "ERC20: burn from the zero address");

        _beforeTokenTransfer(account, address(0), amount);

        _balances[account] = _balances[account].sub(amount, "ERC20: burn amount exceeds balance");
        _totalSupply = _totalSupply.sub(amount);
        emit Transfer(account, address(0), amount);
    }

    function _approve(address owner_, address spender, uint256 amount) internal virtual {
        require(owner_ != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        _allowances[owner_][spender] = amount;
        emit Approval(owner_, spender, amount);
    }

    /// @dev Gancho chamado antes de qualquer transferência ou queima. Vazio por padrão.
    function _beforeTokenTransfer(address from, address to, uint256 amount) internal virtual {}
}

/* -------------------------------------------------------------------------- */
/*                                   Sowise (SWI)                             */
/* -------------------------------------------------------------------------- */

contract Sowise is Ownable, ERC20 {
    /// @dev Cria todo o supply e entrega ao dono (quem faz o deploy).
    constructor() {
        uint256 factor = 10 ** uint256(18);
        _name = "Sowise";
        _symbol = "SWI";
        _decimals = 18;
        _totalSupply = 400000000 * factor;
        _balances[owner()] = _totalSupply;
        emit Transfer(address(0), owner(), _totalSupply);
    }

    /**
     * @notice Permite ao dono recuperar valores que estejam no contrato.
     * @param amount Quantidade a sacar.
     * @param token  Endereço do token ERC-20 a sacar. Use `address(0)` para sacar a moeda nativa (POL).
     */
    function withdraw(uint256 amount, address token) public onlyOwner {
        require(amount > 0);
        if (token == address(0)) {
            msg.sender.transfer(amount);
        } else {
            IERC20 t = IERC20(token);
            require(t.balanceOf(address(this)) >= amount);
            t.transfer(msg.sender, amount);
        }
    }
}
