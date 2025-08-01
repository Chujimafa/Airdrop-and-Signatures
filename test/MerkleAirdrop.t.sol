//SPDX-License-Identifier:Mit

pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {BagelToken} from "../src/BagelToken.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ZkSyncChainChecker} from "lib/foundry-devops/src/ZkSyncChainChecker.sol";
import {DeployMerkleAirdrop} from "../script/DeployMerkleAirdrop.s.sol";

contract MerkleAirdropTest is Test, ZkSyncChainChecker {
    MerkleAirdrop public airdrop;
    BagelToken public token;

    uint256 public AMOUNT = 25 * 1e18;
    uint256 public AMOUNT_TO_CLAIM = AMOUNT * 4;
    bytes32 public constant ROOT = 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;

    bytes32[] public PROOF = [
        bytes32(0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a),
        bytes32(0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576)
    ];

    address public gaspayer;
    address user;
    uint256 userPrivatekey;

    function setUp() public {
        if (!ZkSyncChainChecker.isZkSyncChain()) {
            //deploy with script if not zkSync
            (airdrop, token) = new DeployMerkleAirdrop().run();
        } else {
            token = new BagelToken();
            airdrop = new MerkleAirdrop(ROOT, token);
            token.mint(token.owner(), AMOUNT_TO_CLAIM);
            token.transfer(address(airdrop), AMOUNT_TO_CLAIM);
        }
        (user, userPrivatekey) = makeAddrAndKey("user");
        gaspayer = makeAddr("gaspayer");
    }

    function testUserCanClaim() public {
        uint256 startingBalance = token.balanceOf(user);
        bytes32 digest = airdrop.getMessageHash(user, AMOUNT);

        //sign a message
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(userPrivatekey, digest);

        vm.prank(gaspayer);
        //gaspayer calls claim using the signature to send transaction for user
        airdrop.claim(user, AMOUNT, PROOF, v, r, s);

        uint256 endingBalance = token.balanceOf(user);
        console.log("endingBalance:", endingBalance);
        assert(endingBalance == startingBalance + AMOUNT);
    }
}
