import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'fs';
import solc from 'solc';

const sourceCode = readFileSync('contracts/GaugeVoting.sol', 'utf8');

const input = {
  language: 'Solidity',
  sources: {
    'GaugeVoting.sol': {
      content: sourceCode,
    },
  },
  settings: {
    outputSelection: {
      '*': {
        '*': ['abi', 'evm.bytecode.object'],
      },
    },
  },
};

console.log('Compiling contract...');
const output = JSON.parse(solc.compile(JSON.stringify(input)));

if (output.errors) {
  output.errors.forEach((err) => console.error(err.formattedMessage));
  const hasErrors = output.errors.some((err) => err.severity === 'error');
  if (hasErrors) process.exit(1);
}

const contractName = 'GaugeVoting';
const contract = output.contracts['GaugeVoting.sol'][contractName];

if (!existsSync('build')) {
  mkdirSync('build');
}

writeFileSync(`build/${contractName}.abi.json`, JSON.stringify(contract.abi, null, 2));
writeFileSync(`build/${contractName}.bytecode.json`, JSON.stringify(contract.evm.bytecode.object));

console.log('Compilation successful!');
