import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'fs';
import { ethers } from 'ethers';

// Private key is injected by platform into .deployer-env.json before deploy runs
const { DEPLOYER_PRIVATE_KEY } = JSON.parse(readFileSync('.deployer-env.json', 'utf8'));
const PRIVATE_KEY  = DEPLOYER_PRIVATE_KEY;
const RPC          = 'https://sepolia.base.org';
const CHAIN_ID     = 84532;
const NETWORK_NAME = 'Base Sepolia';

async function main() {
  console.log(`Deploying to ${NETWORK_NAME}...`);
  const provider = new ethers.JsonRpcProvider(RPC, CHAIN_ID);
  const wallet = new ethers.Wallet(PRIVATE_KEY, provider);

  const abi = JSON.parse(readFileSync('build/GaugeVoting.abi.json', 'utf8'));
  const bytecode = JSON.parse(readFileSync('build/GaugeVoting.bytecode.json', 'utf8'));

  const factory = new ethers.ContractFactory(abi, bytecode, wallet);
  const contract = await factory.deploy();
  await contract.waitForDeployment();

  const contractAddress = await contract.getAddress();
  console.log(`Contract deployed at: ${contractAddress}`);

  const deploymentInfo = {
    contractAddress,
    network: NETWORK_NAME,
    chainId: CHAIN_ID,
    deployedAt: new Date().toISOString()
  };

  writeFileSync('deployment-info.json', JSON.stringify(deploymentInfo, null, 2));
  console.log('Deployment info saved to deployment-info.json');
}

main().catch(console.error);
