# SPICE token

[SpiceToken.sol](contracts/SpiceToken.sol) implements Spicenet’s ERC-20 token. SPICE uses 18 decimals and supports signed approvals (ERC-2612) and burning.

## Issuance

The contract starts with zero supply. The mint authority can issue **100,000,000 SPICE** in one transaction to a single recipient. That transaction permanently clears both the current and pending mint authorities. Burning tokens reduces the supply and cannot restore minting rights.

Before issuance, the current authority can nominate a successor. The nominee must accept the transfer before it takes effect.

**Do not send tokens to the token contract itself.** The contract has no recovery function for ERC-20 tokens sent to its address.

## Reproduce the build

The [Solidity standard JSON input](compiler/standard-input.json) includes the contract and its [OpenZeppelin Contracts 5.4.0 dependencies](licenses/OpenZeppelin-MIT.txt). It targets Cancun with optimization enabled for 200 runs and `viaIR` disabled.

Use Solidity `0.8.38+commit.1835d247` from the repository root. The second command uses `jq` to extract the compiled contract.

```sh
solc --standard-json < compiler/standard-input.json > output.json
jq -e '.contracts["contracts/SpiceToken.sol"].SpiceToken' output.json
```

To verify the source, run `shasum -a 256 contracts/SpiceToken.sol`. The expected SHA-256 is `0806b47bfea4dcfc29f50d0c3864ee6e32a53306823dbc3949d4b07772b014e6`.

## Security review

[Vaultline Security’s November 8, 2026 initial report (PDF)](audits/Vaultline-SPICE-Token-2026-11-08.pdf) covers `SpiceToken.sol` and excludes imported contracts. It lists three open informational findings and no high, medium or low findings. The report does not identify a repository or commit.

## Deployment

This source release does not identify a verified deployment address.
