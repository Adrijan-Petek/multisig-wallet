const hre = require("hardhat");
require("dotenv").config();
async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with", deployer.address);
  const Multi = await hre.ethers.getContractFactory("SimpleMultiSig");
  const multi = await Multi.deploy([deployer.address], 1);
  await multi.waitForDeployment();
  console.log("MultiSig:", await multi.getAddress());
}
main().catch(e => { console.error(e); process.exitCode = 1; });
