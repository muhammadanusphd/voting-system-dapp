// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract VotingSystem {
    address public admin;
    bool public votingOpen;

    struct Candidate {
        string name;
        uint voteCount;
    }

    struct Voter {
        bool registered;
        bool voted;
    }

    Candidate[] public candidates;
    mapping(address => Voter) public voters;

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can do this");
        _;
    }

    constructor(string[] memory candidateNames, address[] memory voterAddresses) {
        admin = msg.sender;
        for (uint i = 0; i < candidateNames.length; i++) {
            candidates.push(Candidate({ name: candidateNames[i], voteCount: 0 }));
        }
        for (uint j = 0; j < voterAddresses.length; j++) {
            voters[voterAddresses[j]].registered = true;
        }
    }

    function startVoting() public onlyAdmin {
        votingOpen = true;
    }

    function stopVoting() public onlyAdmin {
        votingOpen = false;
    }

    function vote(uint candidateIndex) public {
        require(votingOpen, "Voting is not open");
        require(voters[msg.sender].registered, "Not a registered voter");
        require(!voters[msg.sender].voted, "Already voted");
        require(candidateIndex < candidates.length, "Invalid candidate");

        voters[msg.sender].voted = true;
        candidates[candidateIndex].voteCount++;
    }

    function getResults() public view returns (string[] memory winners) {
        uint highestVotes = 0;
        uint winnerCount = 0;

        for (uint i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount > highestVotes) {
                highestVotes = candidates[i].voteCount;
                winnerCount = 1;
            } else if (candidates[i].voteCount == highestVotes) {
                winnerCount++;
            }
        }

        winners = new string[](winnerCount);
        uint k = 0;
        for (uint i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount == highestVotes) {
                winners[k] = candidates[i].name;
                k++;
            }
        }
    }
}
