// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721URIStorage} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {ERC721Pausable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Pausable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract PilotNFT is ERC721, ERC721URIStorage, ERC721Pausable, Ownable {
    mapping(uint256 tokenId => bool) private _mintedTokens;

    error TokenIdAlreadyUsed(uint256 tokenId);

    constructor() ERC721("PilotNFT", "PNFT") Ownable(msg.sender) {}

    function safeMint(address to, uint256 tokenId, string memory uri) public onlyOwner {
        if (_mintedTokens[tokenId]) {
            revert TokenIdAlreadyUsed(tokenId);
        }
        _mintedTokens[tokenId] = true;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
    }

    function pause() public onlyOwner {
        _pause();
    }

    function unpause() public onlyOwner {
        _unpause();
    }

    function _update(address to, uint256 tokenId, address auth)
        internal
        override(ERC721, ERC721Pausable)
        returns (address)
    {
        return super._update(to, tokenId, auth);
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}