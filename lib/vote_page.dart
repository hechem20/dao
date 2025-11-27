import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart'; // Client HTTP

class VotePage extends StatefulWidget {
  const VotePage({super.key});

  @override
  State<VotePage> createState() => _VotePageState();
}

class _VotePageState extends State<VotePage> {
  // ------------------------- CONFIGURATION -------------------------
  final String rpcUrl = "HTTP://127.0.0.1:7545";
  final String privateKey = "0xe8f8d81730e01675080ba8f33f6216b641157e0f4b42416b9d7a980af5487ea9";
  final String governanceContractAddress = "0x530Fe77383BD5bBf9B33F4e6a002ffc399D1Ab0e";

  late Web3Client client;
  late EthPrivateKey credentials;
  late DeployedContract governanceContract;

  final String governanceAbi = '''
  [
	{
		"inputs": [],
		"stateMutability": "nonpayable",
		"type": "constructor"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "id",
				"type": "uint256"
			},
			{
				"indexed": false,
				"internalType": "address",
				"name": "proposer",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "address",
				"name": "target",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "string",
				"name": "description",
				"type": "string"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "startTime",
				"type": "uint256"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "endTime",
				"type": "uint256"
			}
		],
		"name": "ProposalCreated",
		"type": "event"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			},
			{
				"indexed": false,
				"internalType": "address",
				"name": "executor",
				"type": "address"
			}
		],
		"name": "ProposalExecuted",
		"type": "event"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			},
			{
				"indexed": false,
				"internalType": "address",
				"name": "voter",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "bool",
				"name": "support",
				"type": "bool"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "weight",
				"type": "uint256"
			}
		],
		"name": "VoteCast",
		"type": "event"
	},
	{
		"inputs": [],
		"name": "admin",
		"outputs": [
			{
				"internalType": "address",
				"name": "",
				"type": "address"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			},
			{
				"internalType": "bool",
				"name": "support",
				"type": "bool"
			}
		],
		"name": "castVote",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			}
		],
		"name": "execute",
		"outputs": [
			{
				"internalType": "bool",
				"name": "",
				"type": "bool"
			}
		],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			}
		],
		"name": "getProposal",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "id",
				"type": "uint256"
			},
			{
				"internalType": "address",
				"name": "proposer",
				"type": "address"
			},
			{
				"internalType": "address",
				"name": "target",
				"type": "address"
			},
			{
				"internalType": "uint256",
				"name": "value",
				"type": "uint256"
			},
			{
				"internalType": "bytes",
				"name": "data",
				"type": "bytes"
			},
			{
				"internalType": "string",
				"name": "description",
				"type": "string"
			},
			{
				"internalType": "uint256",
				"name": "startTime",
				"type": "uint256"
			},
			{
				"internalType": "uint256",
				"name": "endTime",
				"type": "uint256"
			},
			{
				"internalType": "uint256",
				"name": "forVotes",
				"type": "uint256"
			},
			{
				"internalType": "uint256",
				"name": "againstVotes",
				"type": "uint256"
			},
			{
				"internalType": "bool",
				"name": "executed",
				"type": "bool"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [],
		"name": "governanceToken",
		"outputs": [
			{
				"internalType": "contract IERC20",
				"name": "",
				"type": "address"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			},
			{
				"internalType": "address",
				"name": "user",
				"type": "address"
			}
		],
		"name": "hasUserVoted",
		"outputs": [
			{
				"internalType": "bool",
				"name": "",
				"type": "bool"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [],
		"name": "proposalCount",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "address",
				"name": "target",
				"type": "address"
			},
			{
				"internalType": "uint256",
				"name": "value",
				"type": "uint256"
			},
			{
				"internalType": "bytes",
				"name": "data",
				"type": "bytes"
			},
			{
				"internalType": "string",
				"name": "description",
				"type": "string"
			}
		],
		"name": "propose",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [],
		"name": "quorum",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "address",
				"name": "_token",
				"type": "address"
			}
		],
		"name": "setGovernanceToken",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "_quorum",
				"type": "uint256"
			}
		],
		"name": "setQuorum",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "_seconds",
				"type": "uint256"
			}
		],
		"name": "setVotingPeriod",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [],
		"name": "votingPeriod",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"stateMutability": "payable",
		"type": "receive"
	}
]
  ''';

  List<Map<String, dynamic>> proposals = [];

  @override
  void initState() {
    super.initState();
    client = Web3Client(rpcUrl, Client());
    credentials = EthPrivateKey.fromHex(privateKey);
    governanceContract = DeployedContract(
      ContractAbi.fromJson(governanceAbi, "SimpleGovernance"),
      EthereumAddress.fromHex(governanceContractAddress),
    );
    fetchProposals();
  }

  // ------------------------- RÉCUPÉRER LES PROPOSITIONS -------------------------
  Future<void> fetchProposals() async {
    final proposalCountFunction = governanceContract.function("proposalCount");
    final result = await client.call(contract: governanceContract, function: proposalCountFunction, params: []);
    final BigInt total = result.first as BigInt;

    List<Map<String, dynamic>> tempProposals = [];
    for (BigInt i = BigInt.one; i <= total; i = i + BigInt.one) {
      final getProposalFunction = governanceContract.function("getProposal");
      final data = await client.call(contract: governanceContract, function: getProposalFunction, params: [i]);
      tempProposals.add({
        "id": data[0],
        "proposer": data[1],
        "target": data[2],
        "value": data[3],
        "description": utf8.decode(data[4] as Uint8List),
        "startTime": data[5],
        "endTime": data[6],
        "forVotes": data[7],
        "againstVotes": data[8],
        "executed": data[9],
      });
    }

    setState(() {
      proposals = tempProposals;
    });
  }

  // ------------------------- CALCUL DU SCORE -------------------------
  double calculateAIConfidence(String description) => 60 + (description.length % 30).toDouble();
  double calculateDAOAlignment(String description) {
    double score = 0;
    if (description.toLowerCase().contains("stable")) score += 50;
    if (description.toLowerCase().contains("safe")) score += 50;
    return score;
  }
  double calculateHistoricalSuccess(String type) => type.toLowerCase().contains("defi") ? 70 : 60;
  double calculateHumanRating(List<int> ratings) => ratings.isEmpty ? 50 : ratings.reduce((a,b)=>a+b)/ratings.length;
  double calculateExternalFactors(double volatility, double liquidity) => ((100 - volatility*100) * 0.7 + (liquidity/1000000)*30).clamp(0,100).toDouble();

  double calculateProposalScore({
    required double aiConfidence,
    required double daoAlignment,
    required double historicalSuccess,
    required double humanRating,
    required double externalFactors,
  }) {
    return aiConfidence*0.4 + daoAlignment*0.25 + historicalSuccess*0.15 + humanRating*0.1 + externalFactors*0.1;
  }

  // ------------------------- VOTER AUTOMATIQUEMENT -------------------------
  Future<void> castVote(BigInt proposalId, bool support) async {
    final castVoteFunction = governanceContract.function("castVote");
    final tx = Transaction.callContract(
      contract: governanceContract,
      function: castVoteFunction,
      parameters: [proposalId, support],
      gasPrice: EtherAmount.inWei(BigInt.from(20000000000)),
      maxGas: 100000,
    );
    await client.sendTransaction(credentials, tx, chainId: 1337);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Vote envoyé pour proposition $proposalId, support: $support")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vote DAO IA")),
      body: proposals.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: proposals.length,
              itemBuilder: (context, index) {
                final proposal = proposals[index];

                double aiConfidence = calculateAIConfidence(proposal["description"]);
                double daoAlignment = calculateDAOAlignment(proposal["description"]);
                double historicalSuccess = calculateHistoricalSuccess("DeFi");
                double humanRating = calculateHumanRating([]);
                double externalFactors = calculateExternalFactors(0.02, 500000);

                double score = calculateProposalScore(
                  aiConfidence: aiConfidence,
                  daoAlignment: daoAlignment,
                  historicalSuccess: historicalSuccess,
                  humanRating: humanRating,
                  externalFactors: externalFactors,
                );

                bool voteYes = score >= 70;

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text("Proposition #${proposal["id"]}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Description: ${proposal["description"]}"),
                        Text("Score IA: ${score.toStringAsFixed(2)}"),
                        Text("Vote recommandé: ${voteYes ? "YES" : "NO"}"),
                      ],
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => castVote(proposal["id"], voteYes),
                      child: const Text("Voter"),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
