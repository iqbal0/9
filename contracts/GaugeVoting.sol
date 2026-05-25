// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract GaugeVoting {
    struct Gauge {
        uint256 id;
        string name;
        uint256 totalVotes;
    }

    uint256 public gaugeCount;
    uint256 public totalVotesAllGauges;
    uint256 public weeklyEmissionRate = 1000000 * 10**18; // 1,000,000 tokens per week

    mapping(uint256 => Gauge) public gauges;
    mapping(address => uint256) public veTokenBalance;
    mapping(address => uint256) public userUsedVotes;
    mapping(address => mapping(uint256 => uint256)) public userVotes;

    event GaugeAdded(uint256 indexed id, string name);
    event Voted(address indexed user, uint256 indexed gaugeId, uint256 amount);
    event VoteRemoved(address indexed user, uint256 indexed gaugeId, uint256 amount);

    constructor() {
        // Initialize with some default DeFi pools
        addGauge("USDC/ETH Liquidity Pool");
        addGauge("WBTC/ETH Liquidity Pool");
        addGauge("veTOKEN/ETH Liquidity Pool");
        addGauge("DAI/USDC Stable Pool");
    }

    function addGauge(string memory _name) public {
        gauges[gaugeCount] = Gauge(gaugeCount, _name, 0);
        emit GaugeAdded(gaugeCount, _name);
        gaugeCount++;
    }

    // Mock function to get veTokens for testing the UI
    function mintVeToken() public {
        require(veTokenBalance[msg.sender] == 0, "Already minted test tokens");
        veTokenBalance[msg.sender] = 10000 * 10**18; // 10,000 veTokens
    }

    function vote(uint256 gaugeId, uint256 amount) public {
        require(gaugeId < gaugeCount, "Invalid gauge");
        require(userUsedVotes[msg.sender] + amount <= veTokenBalance[msg.sender], "Insufficient veToken voting power");
        require(amount > 0, "Amount must be greater than 0");

        userUsedVotes[msg.sender] += amount;
        userVotes[msg.sender][gaugeId] += amount;
        gauges[gaugeId].totalVotes += amount;
        totalVotesAllGauges += amount;

        emit Voted(msg.sender, gaugeId, amount);
    }

    function removeVote(uint256 gaugeId, uint256 amount) public {
        require(gaugeId < gaugeCount, "Invalid gauge");
        require(userVotes[msg.sender][gaugeId] >= amount, "Insufficient votes in this gauge");
        require(amount > 0, "Amount must be greater than 0");

        userUsedVotes[msg.sender] -= amount;
        userVotes[msg.sender][gaugeId] -= amount;
        gauges[gaugeId].totalVotes -= amount;
        totalVotesAllGauges -= amount;

        emit VoteRemoved(msg.sender, gaugeId, amount);
    }

    function getEmissionShare(uint256 gaugeId) public view returns (uint256) {
        if (totalVotesAllGauges == 0) return 0;
        // Returns basis points (10000 = 100%)
        return (gauges[gaugeId].totalVotes * 10000) / totalVotesAllGauges;
    }

    function getProjectedEmissions(uint256 gaugeId) public view returns (uint256) {
        if (totalVotesAllGauges == 0) return 0;
        return (gauges[gaugeId].totalVotes * weeklyEmissionRate) / totalVotesAllGauges;
    }
}
