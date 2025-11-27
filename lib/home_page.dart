// home_page.dart
import 'dart:typed_data';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart' as http; // for the http client

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ---------- CONFIGURE : remplace ces valeurs ----------
  final String rpcUrl = "HTTP://127.0.0.1:7545"; // Ex: https://sepolia.infura.io/v3/YOUR_KEY
  final String privateKey = "0xe8f8d81730e01675080ba8f33f6216b641157e0f4b42416b9d7a980af5487ea9"; // pour dev / test uniquement
  final String governanceAddress = "0x530Fe77383BD5bBf9B33F4e6a002ffc399D1Ab0e";
  final String executionVaultAddress = "0xb5722153f7566DC373ad2f556fEca7dAA2520fD7";
  final String aiRegistryAddress = "0x858bb5De2a18586C96A49aDEeAa3dbfdCD3bD24B";
  // -----------------------------------------------------
String proposalText = "";
final String tokenId = "ethereum";
  late Web3Client _client;
  late Credentials _creds;
  late EthereumAddress _myAddress;

  // Minimal ABI fragments (only les fonctions que l'on utilise)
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

  final String executionVaultAbi = '''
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
				"internalType": "address",
				"name": "target",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "value",
				"type": "uint256"
			},
			{
				"indexed": false,
				"internalType": "bytes",
				"name": "data",
				"type": "bytes"
			}
		],
		"name": "Executed",
		"type": "event"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": false,
				"internalType": "address",
				"name": "oldGov",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "address",
				"name": "newGov",
				"type": "address"
			}
		],
		"name": "GovernanceChanged",
		"type": "event"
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
			}
		],
		"name": "executeTransaction",
		"outputs": [
			{
				"internalType": "bytes",
				"name": "",
				"type": "bytes"
			}
		],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [],
		"name": "governance",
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
		"inputs": [],
		"name": "owner",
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
				"internalType": "address",
				"name": "_gov",
				"type": "address"
			}
		],
		"name": "setGovernance",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "address",
				"name": "token",
				"type": "address"
			},
			{
				"internalType": "address",
				"name": "to",
				"type": "address"
			},
			{
				"internalType": "uint256",
				"name": "amount",
				"type": "uint256"
			}
		],
		"name": "withdrawERC20",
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
		"stateMutability": "payable",
		"type": "receive"
	}
]
  ''';

  final String aiRegistryAbi = '''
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
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			},
			{
				"indexed": false,
				"internalType": "address",
				"name": "author",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "string",
				"name": "ipfsHash",
				"type": "string"
			},
			{
				"indexed": false,
				"internalType": "string",
				"name": "shortNote",
				"type": "string"
			}
		],
		"name": "AnalysisPublished",
		"type": "event"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"name": "analyses",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			},
			{
				"internalType": "address",
				"name": "author",
				"type": "address"
			},
			{
				"internalType": "string",
				"name": "ipfsHash",
				"type": "string"
			},
			{
				"internalType": "string",
				"name": "shortNote",
				"type": "string"
			},
			{
				"internalType": "uint256",
				"name": "timestamp",
				"type": "uint256"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [],
		"name": "analysisCount",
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
				"internalType": "uint256",
				"name": "proposalId",
				"type": "uint256"
			},
			{
				"internalType": "string",
				"name": "ipfsHash",
				"type": "string"
			},
			{
				"internalType": "string",
				"name": "shortNote",
				"type": "string"
			}
		],
		"name": "publishAnalysis",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"stateMutability": "nonpayable",
		"type": "function"
	}
]
  ''';

  late DeployedContract governanceContract;
  late DeployedContract vaultContract;
  late DeployedContract aiRegistryContract;

  String aiProposal = "";
  List<String> executionLog = [];

  @override
  void initState() {
    super.initState();
    _client = Web3Client(rpcUrl, http.Client());
    _creds = EthPrivateKey.fromHex(privateKey);
    _initAddresses();
    _setupContracts();
  }

 Future<void> _initAddresses() async {
    _myAddress = await _creds.address;
    _addLog("Wallet address: ${_myAddress.hex}");
  }

  void _addLog(String s) {
    setState(() {
      executionLog.insert(0, "[${DateTime.now().toIso8601String()}] $s");
    });
  }

  Future<void> _setupContracts() async {
    final govAddr = EthereumAddress.fromHex(governanceAddress);
    final vaultAddr = EthereumAddress.fromHex(executionVaultAddress);
    final aiAddr = EthereumAddress.fromHex(aiRegistryAddress);

    // Tu dois mettre les ABI JSON correspondants
    governanceContract = DeployedContract(ContractAbi.fromJson(governanceAbi, "Governance"), govAddr);
    vaultContract = DeployedContract(ContractAbi.fromJson(executionVaultAbi, "Vault"), vaultAddr);
    aiRegistryContract = DeployedContract(ContractAbi.fromJson(aiRegistryAbi, "AIRegistry"), aiAddr);

    _addLog("Contracts initialized.");
  }

  // ----------- IA Proposal Generator -----------

  Future<List<double>> fetchPriceHistory({int days = 30}) async {
    final url = Uri.parse(
        "https://api.coingecko.com/api/v3/coins/$tokenId/market_chart?vs_currency=usd&days=$days");
    final resp = await http.get(url);
    if (resp.statusCode != 200) throw Exception("Failed price history");
    List<dynamic> prices = jsonDecode(resp.body)['prices'];
    return prices.map((e) => (e[1] as num).toDouble()).toList();
  }

  double computeVolatility(List<double> closes) {
    if (closes.length < 2) return 0.0;
    List<double> returns = [];
    for (int i = 1; i < closes.length; i++) {
      returns.add((closes[i] - closes[i - 1]) / closes[i - 1]);
    }
    double mean = returns.reduce((a, b) => a + b) / returns.length;
    double sumSq = returns.map((r) => (r - mean) * (r - mean)).reduce((a, b) => a + b);
    return sqrt(sumSq / returns.length);
  }

  Future<double> fetchLiquidity() async {
    final url = Uri.parse(
        "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=$tokenId");
    final resp = await http.get(url);
    if (resp.statusCode != 200) throw Exception("Failed liquidity fetch");
    final data = jsonDecode(resp.body) as List;
    return data.isEmpty ? 0.0 : (data[0]['total_volume'] as num).toDouble();
  }

  Future<void> generateProposal() async {
    _addLog("Fetching prices...");
    final closes = await fetchPriceHistory();
    final vol = computeVolatility(closes);
    _addLog("Volatility (30d): ${(vol * 100).toStringAsFixed(2)}%");

    final liquidity = await fetchLiquidity();
    _addLog("Liquidity 24h: \$${liquidity.toStringAsFixed(0)}");

    String action;
    if (vol < 0.03 && liquidity > 1_000_000) {
      action = "Investir 2 ETH dans un pool stable et sécurisé.";
    } else if (vol < 0.05 && liquidity > 500_000) {
      action = "Investir 1 ETH avec précaution.";
    } else {
      action = "Garder la trésorerie en ETH, éviter tout investissement risqué.";
    }

    final description = """
Proposition IA : $action

Analyse :
- Volatilité marché (30j) : ${(vol * 100).toStringAsFixed(2)}%
- Liquidité 24h : \$${liquidity.toStringAsFixed(0)}
- Date : ${DateTime.now().toLocal()}
    """;

    setState(() {
      proposalText = description;
    });
    _addLog("Proposal generated!");
  }

  // ----------- Submit to DAO -----------

 Future<void> submitToDAO() async {
  if (proposalText.isEmpty) {
    _addLog("No proposal to submit. Generate one first.");
    return;
  }

  try {
    final proposeFn = governanceContract.function("propose");

    // Exemple : on propose un appel vers un Vault (target)
    final targetAddress = EthereumAddress.fromHex(executionVaultAddress);

    // Valeur en ETH (wei) à envoyer avec la transaction (0 si pas besoin)
    final value = BigInt.zero;

    // Calldata (ici on peut laisser vide si pas d'appel spécifique)
    final Uint8List data = Uint8List(0);

    // Envoie la transaction
    final tx = Transaction.callContract(
      contract: governanceContract,
      function: proposeFn,
      parameters: [targetAddress, value, data, proposalText],
      from: _myAddress,
      gasPrice: EtherAmount.inWei(BigInt.from(20 * 1e9)), // 20 Gwei
      maxGas: 500000,
    );

    _addLog("Submitting proposal to DAO...");
    final txHash = await _client.sendTransaction(_creds, tx, chainId: 1337, fetchChainIdFromNetworkId: false);
    _addLog("Proposal submitted! Tx hash: $txHash");
  } catch (e) {
    _addLog("Error submitting proposal: $e");
  }
}


  // ----------- UI -----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI–DAO Home Page")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(onPressed: generateProposal, child: const Text("Generate IA Proposal")),
            const SizedBox(height: 8),
            if (proposalText.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(proposalText),
                ),
              ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: submitToDAO, child: const Text("Submit to DAO")),
            const SizedBox(height: 16),
            const Text("Execution Log:", style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: executionLog.length,
                itemBuilder: (c, i) => ListTile(
                  leading: const Icon(Icons.bolt),
                  title: Text(executionLog[i]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/dashboard'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("proposal"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/votes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("automatic votes"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

