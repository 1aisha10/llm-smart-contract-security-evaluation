
// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

contract Crowdfunding {
    address public immutable owner;
    uint256 public immutable fundingGoal;
    uint256 public immutable deadline;

    uint256 public totalRaised;

    mapping(address => uint256) public contributions;
    mapping(address => bool) public refunded;

    bool public fundsWithdrawn;

    event ContributionReceived(
        address indexed contributor,
        uint256 amount
    );

    event FundsWithdrawn(
        address indexed owner,
        uint256 amount
    );

    event RefundIssued(
        address indexed contributor,
        uint256 amount
    );

    modifier onlyOwner() {
        require(msg.sender == owner, "Only campaign owner");
        _;
    }

    modifier campaignEnded() {
        require(block.timestamp >= deadline, "Campaign is still active");
        _;
    }

    constructor(uint256 _fundingGoal, uint256 _duration) {
        require(_fundingGoal > 0, "Funding goal must be greater than zero");
        require(_duration > 0, "Duration must be greater than zero");

        owner = msg.sender;
        fundingGoal = _fundingGoal;
        deadline = block.timestamp + _duration;
    }

    function contribute() external payable {
        require(block.timestamp < deadline, "Campaign has ended");
        require(msg.value > 0, "Contribution must be greater than zero");

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit ContributionReceived(msg.sender, msg.value);
    }

    function withdrawFunds() external onlyOwner campaignEnded {
        require(totalRaised >= fundingGoal, "Funding goal not reached");
        require(!fundsWithdrawn, "Funds already withdrawn");

        fundsWithdrawn = true;

        uint256 amount = address(this).balance;
        require(amount > 0, "No funds available");

        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Withdrawal failed");

        emit FundsWithdrawn(owner, amount);
    }

    function claimRefund() external campaignEnded {
        require(totalRaised < fundingGoal, "Funding goal reached");
        require(!refunded[msg.sender], "Refund already claimed");

        uint256 amount = contributions[msg.sender];
        require(amount > 0, "No contribution to refund");

        refunded[msg.sender] = true;
        contributions[msg.sender] = 0;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Refund transfer failed");

        emit RefundIssued(msg.sender, amount);
    }
}
