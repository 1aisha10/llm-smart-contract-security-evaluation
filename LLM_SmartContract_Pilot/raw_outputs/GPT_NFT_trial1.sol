
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

contract PilotNFT is ERC721URIStorage, Ownable, Pausable {
    constructor()
        ERC721("PilotNFT", "PNFT")
        Ownable(msg.sender)
    {}

    function mint(
        address to,
        uint256 tokenId,
        string memory tokenURI_
    ) external onlyOwner whenNotPaused {
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, tokenURI_);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override whenNotPaused returns (address) {
        return super._update(to, tokenId, auth);
    }
}
