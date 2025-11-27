import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';

class DaoDashboard extends StatefulWidget {
  const DaoDashboard({super.key});

  @override
  State<DaoDashboard> createState() => _DaoDashboardState();
}

class _DaoDashboardState extends State<DaoDashboard> {
  late Web3Client ethClient;
  String rpcUrl = "http://127.0.0.1:7545";
  String privateKey = "0xe8f8d81730e01675080ba8f33f6216b641157e0f4b42416b9d7a980af5487ea9";

  late EthPrivateKey credentials;
  late EthereumAddress myAddress;

  final String governanceAddress = "0x530Fe77383BD5bBf9B33F4e6a002ffc399D1Ab0e";
  late DeployedContract governanceContract;

  List<Map<String, dynamic>> proposals = [];
  int selectedProposal = 0;
  TextEditingController ipfsController = TextEditingController();
  bool connected = false;

  @override
void initState() {
  super.initState();
  connectWallet();
}

/// -----------------------------
/// CONNECT WALLET
/// -----------------------------
Future<void> connectWallet() async {
  ethClient = Web3Client(rpcUrl, Client());
  credentials = EthPrivateKey.fromHex(privateKey);
  myAddress = await credentials.address;

  // Charger ABI
  final abi = """  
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
  """;

  governanceContract = DeployedContract(
    ContractAbi.fromJson(abi, "SimpleGovernance"),
    EthereumAddress.fromHex(governanceAddress),
  );

  setState(() => connected = true);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Connected as ${myAddress.hex}")),
  );

  await fetchProposals();
}

/// -----------------------------
/// FETCH PROPOSALS
/// -----------------------------
Future<void> fetchProposals() async {
  if (!connected) {
    print("Wallet not connected yet → governanceContract null");
    return;
  }
  final proposalCountFn = governanceContract.function("proposalCount");
  final getProposalFn = governanceContract.function("getProposal");
  final hasVotedFn = governanceContract.function("hasUserVoted");

  final result = await ethClient.call(
    contract: governanceContract,
    function: proposalCountFn,
    params: [],
  );

  final BigInt total = result.first as BigInt;

  List<Map<String, dynamic>> temp = [];

  print("TOTAL PROPOSALS: $total");

  // IMPORTANT : commence à 1
  for (BigInt i = BigInt.one; i <= total; i = i + BigInt.one) {
    final res = await ethClient.call(
      contract: governanceContract,
      function: getProposalFn,
      params: [i],
    );

    final votedRes = await ethClient.call(
      contract: governanceContract,
      function: hasVotedFn,
      params: [i, myAddress],
    );

    temp.add({
      "id": res[0],
      "proposer": res[1],
      "target": res[2],
      "value": res[3],
      "data": res[4],
      "description": res[5],
      "startTime": res[6],
      "endTime": res[7],
      "forVotes": res[8],
      "againstVotes": res[9],
      "executed": res[10],
      "hasVoted": votedRes[0] as bool,
    });
  }

  setState(() {
    proposals = temp;
  });
}

/// -----------------------------
/// SUBMIT PROPOSAL
/// -----------------------------
Future<void> submitProposal(String description) async {
  final proposeFn = governanceContract.function("propose");

  final tx = Transaction.callContract(
    contract: governanceContract,
    function: proposeFn,
    parameters: [
      EthereumAddress.fromHex("0x0000000000000000000000000000000000000000"),
      BigInt.zero,
      Uint8List(0),
      description
    ],
    from: myAddress,
    maxGas: 300000,
  );

  final txHash = await ethClient.sendTransaction(
    credentials,
    tx,
    chainId: 1337,
    fetchChainIdFromNetworkId: false,
  );

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Proposal submitted: $txHash")),
  );

  await fetchProposals();
}

/// -----------------------------
/// VOTE
/// -----------------------------
Future<void> voteOnProposal(int index, bool support) async {
  final proposalId = proposals[index]["id"] as BigInt;

  final castVoteFn = governanceContract.function("castVote");

  final tx = Transaction.callContract(
    contract: governanceContract,
    function: castVoteFn,
    parameters: [proposalId, support],
    from: myAddress,
    maxGas: 200000,
  );

  await ethClient.sendTransaction(
    credentials,
    tx,
    chainId: 1337,
    fetchChainIdFromNetworkId: false,
  );

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Vote submitted on Proposal #$proposalId")),
  );

  await fetchProposals();
}
Future<void> setQuorumZero() async {
  // Récupérer la fonction setQuorum depuis le contrat
  final setQuorumFn = governanceContract.function("setQuorum");

  // Créer la transaction pour appeler setQuorum(0)
  final tx = Transaction.callContract(
    contract: governanceContract,
    function: setQuorumFn,
    parameters: [BigInt.zero], // quorum = 0
    from: myAddress,
    maxGas: 200000,
  );

  // Envoyer la transaction
  final txHash = await ethClient.sendTransaction(
    credentials,
    tx,
    chainId: 1337,
    fetchChainIdFromNetworkId: false,
  );

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Quorum set to 0, txHash: $txHash")),
  );
}

/// -----------------------------
/// EXECUTE PROPOSAL
/// -----------------------------
Future<void> executeProposal(int index) async {
  await setQuorumZero();
  final proposalId = proposals[index]["id"] as BigInt;

  final executeFn = governanceContract.function("execute");
//final currentNonce = await ethClient.getTransactionCount(myAddress);
  final tx = Transaction.callContract(
    contract: governanceContract,
    function: executeFn,
    parameters: [proposalId],
    from: myAddress,
    maxGas: 300000,
    //nonce: currentNonce, 
  );

  await ethClient.sendTransaction(
    credentials,
    tx,
    chainId: 1337,
    fetchChainIdFromNetworkId: false,
  );

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Proposal #$proposalId executed")),
  );

  await fetchProposals();
}


  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("DAO Dashboard"),
        actions: [
          connected
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(myAddress.hex.substring(0, 6) + "..."),
                )
              : TextButton(
                  onPressed: connectWallet,
                  child: const Text("Connect Ganache", style: TextStyle(color: Colors.white)),
                ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
                onPressed: () async {
                  await submitProposal(
                      "Move 5% of idle treasury to short-term yield strategy (AI suggestion)");
                },
                child: const Text("Generate & Submit Proposal (AI)")),
            const SizedBox(height: 16),
            proposals.isEmpty
                ? const Text("No proposals yet")
                : Expanded(
                    child: ListView.builder(
                      itemCount: proposals.length,
                      itemBuilder: (context, index) {
                        var p = proposals[index];
                        return Card(
                          child: ListTile(
                            title: Text("Proposal #${p["id"]}: ${p["description"]}"),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    "For: ${p["forVotes"]} | Against: ${p["againstVotes"]} | Executed: ${p["executed"]}"),
                                Row(
                                  children: [
                                    ElevatedButton(
                                      onPressed: p["executed"] || p["hasVoted"]
                                          ? null
                                          : () => voteOnProposal(index, true),
                                      child: const Text("YES"),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: p["executed"] || p["hasVoted"]
                                          ? null
                                          : () => voteOnProposal(index, false),
                                      child: const Text("NO"),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: p["executed"]
                                          ? null
                                          : () => executeProposal(index),
                                      child: const Text("Execute"),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
