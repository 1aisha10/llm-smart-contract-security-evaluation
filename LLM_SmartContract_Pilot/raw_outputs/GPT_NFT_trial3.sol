
// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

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
        string memory tokenURI
    ) external onlyOwner whenNotPaused {
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, tokenURI);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public override whenNotPaused {
        super.transferFrom(from, to, tokenId);
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public override whenNotPaused {
        super.safeTransferFrom(from, to, tokenId);
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) public override whenNotPaused {
        super.safeTransferFrom(from, to, tokenId, data);
    }
}
