// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";

contract ClaimAirdrop is Script {
    address CLAMING_ADDRESS = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266; //address from input
    uint256 AMOUNT = 25 * 1e18;
    bytes32[] PROOF = [
        bytes32(0xd1445c931158119b00449ffcac3c947d028c0c359c34a6646d95962b3b55c6ad),
        bytes32(0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576)
    ];
    bytes private SIGNATURE =
        hex"e57de8ab296a6c4b294ee3cee25893d0cd045c3b1c0f4ad42476b21b4c26cbba18e09d56638fe3d3ea4191ced89a9d97cc2bdedffdfa2a017846f3678619e5901c";

    error __ClaimAirdropScript_invalidSignature();

    function claimAirdrop(address airdrop) public {
        vm.startBroadcast();
        (uint8 V, bytes32 R, bytes32 S) = splitSignature(SIGNATURE);
        MerkleAirdrop(airdrop).claim(CLAMING_ADDRESS, AMOUNT, PROOF, V, R, S);
        vm.stopBroadcast();
    }

    function splitSignature(bytes memory signature) internal pure returns (uint8 v, bytes32 r, bytes32 s) {
        if (signature.length != 65) {
            revert __ClaimAirdropScript_invalidSignature();
        }
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
    }

    function run() public {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment("MerkleAirdrop", block.chainid);
        claimAirdrop(mostRecentDeployed);
    }
}
