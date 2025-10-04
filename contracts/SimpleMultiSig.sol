// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
contract SimpleMultiSig {
  uint public required; address[] public owners; mapping(address=>bool) public isOwner;
  struct Tx { address to; uint value; bytes data; bool executed; uint approvals; mapping(address=>bool) voted; }
  Tx[] public transactions;
  constructor(address[] memory _owners, uint _required) {
    require(_owners.length >= _required && _required > 0, "invalid");
    owners = _owners; required = _required; for(uint i=0;i<_owners.length;i++){ isOwner[_owners[i]] = true; }
  }
  function submitTx(address to, uint value, bytes calldata data) external returns(uint txId) { require(isOwner[msg.sender], "not owner"); txId = transactions.length; transactions.push(); Tx storage t = transactions[txId]; t.to = to; t.value = value; t.data = data; t.executed=false; t.approvals=0; }
  function approve(uint txId) external { require(isOwner[msg.sender], "not owner"); Tx storage t = transactions[txId]; require(!t.voted[msg.sender], "voted"); t.voted[msg.sender]=true; t.approvals+=1; if(t.approvals>=required) _execute(txId); }
  function _execute(uint txId) internal { Tx storage t = transactions[txId]; require(!t.executed, "executed"); t.executed=true; (bool ok,) = t.to.call{value: t.value}(t.data); require(ok, "tx failed"); }
  receive() external payable {}
}
