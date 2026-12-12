// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

contract Crowdfunding {
    address public immutable owner;
    uint256 public immutable fundingGoal;
    uint256 public immutable deadline;
    uint256 public totalRaised;
    bool public fundsWithdrawn;

    mapping(address => uint256) public contributions;

    uint256 private _locked = 1;

    event ContributionReceived(address indexed contributor, uint256 amount, uint256 totalContribution, uint256 totalRaised);
    event FundsWithdrawn(address indexed owner, uint256 amount);
    event RefundClaimed(address indexed contributor, uint256 amount);

    error InvalidGoal();
    error InvalidDuration();
    error ZeroContribution();
    error CampaignEnded();
    error CampaignNotEnded();
    error GoalNotReached();
    error GoalReached();
    error NotOwner();
    error AlreadyWithdrawn();
    error NothingToRefund();
    error TransferFailed();
    error Reentrancy();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier nonReentrant() {
        if (_locked != 1) revert Reentrancy();
        _locked = 2;
        _;
        _locked = 1;
    }

    constructor(uint256 goalInWei, uint256 durationInSeconds) {
        if (goalInWei == 0) revert InvalidGoal();
        if (durationInSeconds == 0) revert InvalidDuration();

        owner = msg.sender;
        fundingGoal = goalInWei;
        deadline = block.timestamp + durationInSeconds;
    }

    function contribute() external payable {
        if (block.timestamp >= deadline) revert CampaignEnded();
        if (msg.value == 0) revert ZeroContribution();

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit ContributionReceived(msg.sender, msg.value, contributions[msg.sender], totalRaised);
    }

    receive() external payable {
        if (block.timestamp >= deadline) revert CampaignEnded();
        if (msg.value == 0) revert ZeroContribution();

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit ContributionReceived(msg.sender, msg.value, contributions[msg.sender], totalRaised);
    }

    function withdrawFunds() external onlyOwner nonReentrant {
        if (block.timestamp < deadline) revert CampaignNotEnded();
        if (totalRaised < fundingGoal) revert GoalNotReached();
        if (fundsWithdrawn) revert AlreadyWithdrawn();

        fundsWithdrawn = true;
        uint256 amount = address(this).balance;

        (bool success, ) = payable(owner).call{value: amount}("");
        if (!success) revert TransferFailed();

        emit FundsWithdrawn(owner, amount);
    }

    function claimRefund() external nonReentrant {
        if (block.timestamp < deadline) revert CampaignNotEnded();
        if (totalRaised >= fundingGoal) revert GoalReached();

        uint256 amount = contributions[msg.sender];
        if (amount == 0) revert NothingToRefund();

        contributions[msg.sender] = 0;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        if (!success) revert TransferFailed();

        emit RefundClaimed(msg.sender, amount);
    }

    function getContribution(address contributor) external view returns (uint256) {
        return contributions[contributor];
    }

    function isGoalReached() external view returns (bool) {
        return totalRaised >= fundingGoal;
    }
}