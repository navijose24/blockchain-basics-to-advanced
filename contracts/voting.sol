// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Voting {

    struct Voter {
        uint weight;
        bool if_voted;
        address delegated_to;
        uint vote;
    }

    struct Proposal {
        string name;   // ✅ changed from bytes32 to string
        uint voteCount;
    }

    address public chairperson;

    mapping(address => Voter) public voters;

    Proposal[] public proposals;

    // ✅ constructor now accepts string array
    constructor(string[] memory proposalNames) {
        chairperson = msg.sender;
        voters[chairperson].weight = 1;

        for (uint i = 0; i < proposalNames.length; i++) {
            proposals.push(Proposal({
                name: proposalNames[i],
                voteCount: 0
            }));
        }
    }

    function giveRightToVote(address voter) public {
        require(
            msg.sender == chairperson,
            "Only the chairperson can assign voting rights."
        );
        require(!voters[voter].if_voted, "The voter has used their ballot.");
        require(voters[voter].weight == 0, "Voter already has voting right.");

        voters[voter].weight = 1;
    }

    function delegate(address to) public {
        Voter storage sender = voters[msg.sender];

        require(!sender.if_voted, "You have already voted.");
        require(to != msg.sender, "You cannot delegate to yourself.");

        while (voters[to].delegated_to != address(0)) {
            to = voters[to].delegated_to;
            require(to != msg.sender, "Found loop in delegation!");
        }

        sender.if_voted = true;
        sender.delegated_to = to;

        Voter storage delegate_ = voters[to];

        if (delegate_.if_voted) {
            proposals[delegate_.vote].voteCount += sender.weight;
        } else {
            delegate_.weight += sender.weight;
        }
    }

    function vote(uint proposal) public {
        Voter storage sender = voters[msg.sender];

        require(sender.weight != 0, "Cannot vote");
        require(!sender.if_voted, "Has already voted.");
        require(proposal < proposals.length, "Invalid proposal.");

        sender.if_voted = true;
        sender.vote = proposal;

        proposals[proposal].voteCount += sender.weight;
    }

    function winningProposal() public view returns (uint winningProposal_) {
        uint winningVoteCount = 0;

        for (uint p = 0; p < proposals.length; p++) {
            if (proposals[p].voteCount > winningVoteCount) {
                winningVoteCount = proposals[p].voteCount;
                winningProposal_ = p;
            }
        }
    }

    // ✅ returns string now
    function winnerName() public view returns (string memory winnerName_) {
        winnerName_ = proposals[winningProposal()].name;
    }
}