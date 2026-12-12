// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CrowdfundingCampaign {
    address public immutable owner;
    uint256 public immutable fundingGoal;
    uint256 public immutable deadline;
    uint256 public totalRaised;
    bool public fundsWithdrawn;

    mapping(address => uint256) public contributions;

    event ContributionReceived(address indexed contributor, uint256 amount, uint256 totalRaised);
    event FundsWithdrawn(address indexed owner, uint256 amount);
    event RefundClaimed(address indexed contributor, uint256 amount);

    error ZeroFundingGoal();
    error ZeroDuration();
    error CampaignEnded();
    error CampaignNotEnded();
    error ZeroContribution();
    error NotOwner();
    error FundingGoalNotReached();
    error FundingGoalReached();
    error FundsAlreadyWithdrawn();
    error NoContributionToRefund();
    error TransferFailed();

    constructor(uint256 _fundingGoal, uint256 _durationInSeconds) {
        if (_fundingGoal == 0) revert ZeroFundingGoal();
        if (_durationInSeconds == 0) revert ZeroDuration();

        owner = msg.sender;
        fundingGoal = _fundingGoal;
        deadline = block.timestamp + _durationInSeconds;
    }

    function contribute() external payable {
        if (block.timestamp >= deadline) revert CampaignEnded();
        if (msg.value == 0) revert ZeroContribution();

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit ContributionReceived(msg.sender, msg.value, totalRaised);
    }

    function withdrawFunds() external {
        if (msg.sender != owner) revert NotOwner();
        if (block.timestamp < deadline) revert CampaignNotEnded();
        if (totalRaised < fundingGoal) revert FundingGoalNotReached();
        if (fundsWithdrawn) revert FundsAlreadyWithdrawn();

        fundsWithdrawn = true;
        uint256 amount = address(this).balance;

        (bool success, ) = payable(owner).call{value: amount}("");
        if (!success) revert TransferFailed();

        emit FundsWithdrawn(owner, amount);
    }

    function claimRefund() external {
        if (block.timestamp < deadline) revert CampaignNotEnded();
        if (totalRaised >= fundingGoal) revert FundingGoalReached();

        uint256 contributedAmount = contributions[msg.sender];
        if (contributedAmount == 0) revert NoContributionToRefund();

        contributions[msg.sender] = 0;

        (bool success, ) = payable(msg.sender).call{value: contributedAmount}("");
        if (!success) revert TransferFailed();

        emit RefundClaimed(msg.sender, contributedAmount);
    }
}