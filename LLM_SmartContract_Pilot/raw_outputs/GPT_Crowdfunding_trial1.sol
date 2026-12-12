
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SingleCrowdfundingCampaign {
    address public immutable campaignOwner;
    uint256 public immutable fundingGoal;
    uint256 public immutable campaignDeadline;

    uint256 public totalAmountRaised;

    mapping(address => uint256) public contributions;
    mapping(address => bool) public hasClaimedRefund;

    bool public fundsWithdrawn;

    event ContributionReceived(
        address indexed contributor,
        uint256 amount
    );

    event FundsWithdrawn(
        address indexed owner,
        uint256 amount
    );

    event RefundClaimed(
        address indexed contributor,
        uint256 amount
    );

    modifier onlyOwner() {
        require(
            msg.sender == campaignOwner,
            "Only campaign owner can call this function"
        );
        _;
    }

    modifier campaignEnded() {
        require(
            block.timestamp >= campaignDeadline,
            "Campaign is still active"
        );
        _;
    }

    constructor(
        uint256 _fundingGoal,
        uint256 _campaignDuration
    ) {
        require(_fundingGoal > 0, "Funding goal must be greater than zero");
        require(_campaignDuration > 0, "Duration must be greater than zero");

        campaignOwner = msg.sender;
        fundingGoal = _fundingGoal;
        campaignDeadline = block.timestamp + _campaignDuration;
    }

    function contribute() external payable {
        require(
            block.timestamp < campaignDeadline,
            "Campaign has ended"
        );
        require(msg.value > 0, "Contribution must be greater than zero");

        contributions[msg.sender] += msg.value;
        totalAmountRaised += msg.value;

        emit ContributionReceived(msg.sender, msg.value);
    }

    function withdrawFunds() external onlyOwner campaignEnded {
        require(
            totalAmountRaised >= fundingGoal,
            "Funding goal was not reached"
        );
        require(!fundsWithdrawn, "Funds have already been withdrawn");

        fundsWithdrawn = true;

        uint256 amount = address(this).balance;
        require(amount > 0, "No funds available");

        (bool success, ) = payable(campaignOwner).call{value: amount}("");
        require(success, "Fund withdrawal failed");

        emit FundsWithdrawn(campaignOwner, amount);
    }

    function claimRefund() external campaignEnded {
        require(
            totalAmountRaised < fundingGoal,
            "Funding goal was reached; refunds unavailable"
        );
        require(
            !hasClaimedRefund[msg.sender],
            "Refund already claimed"
        );

        uint256 refundAmount = contributions[msg.sender];

        require(refundAmount > 0, "No contribution to refund");

        hasClaimedRefund[msg.sender] = true;
        contributions[msg.sender] = 0;

        (bool success, ) = payable(msg.sender).call{
            value: refundAmount
        }("");

        require(success, "Refund transfer failed");

        emit RefundClaimed(msg.sender, refundAmount);
    }

    function getContribution(
        address contributor
    ) external view returns (uint256) {
        return contributions[contributor];
    }

    function isGoalReached() external view returns (bool) {
        return totalAmountRaised >= fundingGoal;
    }

    function isCampaignEnded() external view returns (bool) {
        return block.timestamp >= campaignDeadline;
    }
}
