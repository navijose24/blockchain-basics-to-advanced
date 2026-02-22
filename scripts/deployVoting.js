const proposalNames = ["Proposal 1", "Proposal 2", "Proposal 3"]; // Add your proposal names here

const Voting = artifacts.require("Voting");
module.exports = async function (callback) {
    try {
        const voting = await Voting.new(proposalNames);
        console.log("Voting contract deployed to:", voting.address);
        callback();
    } catch (error) {
        console.error(error);
        callback(error);
    }
};