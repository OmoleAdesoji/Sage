const { ethers } = require("hardhat");
const fs = require("fs");

async function main() {
  const [deployer] = await ethers.getSigners();
  const network = await ethers.provider.getNetwork();
  const isTestnet = Number(network.chainId) === 5003;

  console.log("\n🌿 Deploying Sage — AI Personal Financial Advisor");
  console.log("Network:", isTestnet ? "Mantle Sepolia Testnet" : "Mantle Mainnet");
  console.log("Deployer:", deployer.address);
  console.log("Balance:", ethers.formatEther(await ethers.provider.getBalance(deployer.address)), "MNT\n");

  const Sage = await ethers.getContractFactory("Sage");
  const contract = await Sage.deploy();
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  const explorer = isTestnet
    ? `https://sepolia.mantlescan.xyz/address/${address}`
    : `https://mantlescan.xyz/address/${address}`;

  console.log("✅ Sage deployed to:", address);
  console.log("Explorer:", explorer);
  console.log("\n— Next steps ——————————————————————————");
  console.log(`1. Verify:  npx hardhat verify --network ${isTestnet ? "mantleTestnet" : "mantleMainnet"} ${address}`);
  console.log(`2. Update CONTRACT_ADDR in frontend/index.html with: ${address}`);
  console.log(`3. Add your CLAUDE_API_KEY in frontend/index.html`);
  console.log(`4. Push frontend to GitHub → enable GitHub Pages`);

  fs.mkdirSync("./deployments", { recursive: true });
  fs.writeFileSync(`./deployments/${isTestnet ? "testnet" : "mainnet"}.json`,
    JSON.stringify({ contract: "Sage", address, chainId: Number(network.chainId), deployer: deployer.address, deployedAt: new Date().toISOString(), explorer }, null, 2));
}

main().catch(e => { console.error(e); process.exit(1); });
