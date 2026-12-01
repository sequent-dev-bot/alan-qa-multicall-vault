# alan-qa-multicall-vault

QA fixture: a Foundry project whose vault inherits OpenZeppelin's `MulticallUpgradeable`
from the `lib/openzeppelin-contracts-upgradeable` submodule (with its nested
`lib/openzeppelin-contracts`), mapped by a root `remappings.txt`.

Accounting rule to check: `totalDeficit <= totalAssets` holds after `initialize`
and after every successful external call, including calls batched through `multicall`.
