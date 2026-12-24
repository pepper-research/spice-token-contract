// SPDX-License-Identifier: MIT
pragma solidity 0.8.38;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

/// @notice Base-first SPICE token with zero supply until one authorized issuance.
/// @dev Issuance authority ends permanently at mint. No proxy, tax or bridge privileges.
contract SpiceToken is ERC20, ERC20Burnable, ERC20Permit {
    uint256 public constant INITIAL_SUPPLY = 100_000_000 * 10 ** 18;

    address public mintAuthority;
    address public pendingMintAuthority;

    error InvalidMintAuthority();
    error UnauthorizedMintAuthority();
    error InvalidMintRecipient();
    error IssuanceCompleted();

    event MintAuthorityTransferStarted(address indexed currentAuthority, address indexed pendingAuthority);
    event MintAuthorityTransferred(address indexed previousAuthority, address indexed newAuthority);

    modifier onlyMintAuthority() {
        if (mintAuthority == address(0)) revert IssuanceCompleted();
        if (_msgSender() != mintAuthority) revert UnauthorizedMintAuthority();
        _;
    }

    /// @param initialMintAuthority Controls issuance until a completed handoff or the one-time mint.
    constructor(address initialMintAuthority) ERC20("SPICE", "SPICE") ERC20Permit("SPICE") {
        if (initialMintAuthority == address(0) || initialMintAuthority == address(this)) {
            revert InvalidMintAuthority();
        }
        mintAuthority = initialMintAuthority;
        emit MintAuthorityTransferred(address(0), initialMintAuthority);
    }

    /// @notice Nominate the issuer's controller; nominating the current authority cancels a pending handoff.
    function transferMintAuthority(address newAuthority) external onlyMintAuthority {
        if (newAuthority == address(0) || newAuthority == address(this)) revert InvalidMintAuthority();
        pendingMintAuthority = newAuthority == mintAuthority ? address(0) : newAuthority;
        emit MintAuthorityTransferStarted(mintAuthority, pendingMintAuthority);
    }

    /// @notice The nominated controller must accept before it can mint.
    function acceptMintAuthority() external {
        if (mintAuthority == address(0)) revert IssuanceCompleted();
        if (_msgSender() != pendingMintAuthority) revert UnauthorizedMintAuthority();
        address previousAuthority = mintAuthority;
        mintAuthority = pendingMintAuthority;
        pendingMintAuthority = address(0);
        emit MintAuthorityTransferred(previousAuthority, mintAuthority);
    }

    /// @notice Mint the entire fixed supply once and permanently remove all issuance authority.
    function mint(address initialRecipient) external onlyMintAuthority {
        if (initialRecipient == address(0) || initialRecipient == address(this)) revert InvalidMintRecipient();
        address previousAuthority = mintAuthority;
        mintAuthority = address(0);
        pendingMintAuthority = address(0);
        emit MintAuthorityTransferred(previousAuthority, address(0));
        _mint(initialRecipient, INITIAL_SUPPLY);
    }
}
