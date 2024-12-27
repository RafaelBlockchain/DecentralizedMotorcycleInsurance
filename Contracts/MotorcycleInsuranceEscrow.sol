// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleInsuranceManager.sol";

contract MotorcycleInsuranceEscrow {
    address public insurer;
    address public platformAdmin;
    MotorcycleInsuranceManager public insuranceManager;

    mapping(address => uint256) public deposits;

    modifier onlyInsurer() {
        require(msg.sender == insurer, "Only insurer can execute this");
        _;
    }

    modifier onlyPlatformAdmin() {
        require(msg.sender == platformAdmin, "Only platform admin can execute this");
        _;
    }

    event DepositMade(address indexed insured, uint256 amount);
    event PaymentReleased(address indexed insured, uint256 amount);
    event DepositRefunded(address indexed insured, uint256 amount);

    constructor(address _insuranceManager, address _platformAdmin) {
        insurer = msg.sender;
        platformAdmin = _platformAdmin;
        insuranceManager = MotorcycleInsuranceManager(_insuranceManager);
    }

    // Función para hacer un depósito en el escrow
    function makeDeposit(address _insured) external payable {
        require(msg.value > 0, "Deposit must be greater than 0");
        deposits[_insured] += msg.value;
        emit DepositMade(_insured, msg.value);
    }

    // Función para liberar el pago si la póliza se activa
    function releasePayment(address _insured) external onlyInsurer {
        require(deposits[_insured] > 0, "No deposit found");
        uint256 depositAmount = deposits[_insured];
        deposits[_insured] = 0;
        payable(insurer).transfer(depositAmount);
        emit PaymentReleased(_insured, depositAmount);
    }

    // Función para reembolsar el depósito si la póliza no se activa
    function refundDeposit(address _insured) external onlyPlatformAdmin {
        require(deposits[_insured] > 0, "No deposit found");
        uint256 depositAmount = deposits[_insured];
        deposits[_insured] = 0;
        payable(_insured).transfer(depositAmount);
        emit DepositRefunded(_insured, depositAmount);
    }
}
