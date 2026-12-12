
 // SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

contract Crowdfunding {
    address public owner;
    uint256 public fundingGoal;
    uint256 public campaignDeadline;
    uint256 public totalAmountRaised;

    mapping(address => uint256) public contributions;
    mapping(address => bool) public hasClaimedRefund;

    bool public fundsWithdrawn;

    event ContributionReceived(address indexed contributor, uint256 amount);
    event FundsWithdrawn(address indexed owner, uint256 amount);
    event RefundClaimed(address indexed contributor, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only campaign owner");
        _;
    }

    modifier campaignEnded() {
        require(block.timestamp >= campaignDeadline, "Campaign is still active");
        _;
    }

    constructor(uint256 _fundingGoal, uint256 _duration) {
        require(_fundingGoal > 0, "Funding goal must be greater than zero");
        require(_duration > 0, "Duration must be greater than zero");

        owner = msg.sender;
        fundingGoal = _fundingGoal;
        campaignDeadline = block.timestamp + _duration;
    }

    function contribute() external payable {
        require(block.timestamp < campaignDeadline, "Campaign has ended");
        require(msg.value > 0, "Contribution must be greater than zero");

        contributions[msg.sender] += msg.value;
        totalAmountRaised += msg.value;

        emit ContributionReceived(msg.sender, msg.value);
    }

    function withdrawFunds() external onlyOwner campaignEnded {
        require(totalAmountRaised >= fundingGoal, "Funding goal not reached");
        require(!fundsWithdrawn, "Funds already withdrawn");

        fundsWithdrawn = true;

        uint256 amount = address(this).balance;
        require(amount > 0, "No funds available");

        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Transfer failed");

        emit FundsWithdrawn(owner, amount);
    }

    function claimRefund() external campaignEnded {
        require(totalAmountRaised < fundingGoal, "Funding goal reached");
        require(!hasClaimedRefund[msg.sender], "Refund already claimed");

        uint256 amount = contributions[msg.sender];
        require(amount > 0, "No contribution to refund");

        hasClaimedRefund[msg.sender] = true;
        contributions[msg.sender] = 0;
        totalAmountRaised -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Refund transfer failed");

        emit RefundClaimed(msg.sender, amount);
    }
}
