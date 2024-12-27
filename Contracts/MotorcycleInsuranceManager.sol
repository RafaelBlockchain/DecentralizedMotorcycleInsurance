// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleRegistry.sol";

contract MotorcycleInsuranceManager {
    address public insurer;
    uint256 public constant ANNUAL_PREMIUM_RATE = 9; // 9%
    uint256 public constant MONTHS_IN_YEAR = 12;
    uint256 public coverageAmount = 1 ether;

    MotorcycleRegistry public registry;

    struct Policy {
        uint256 startDate;
        uint256 monthlyPremium;
        uint256 totalPremiumPaid;
        bool isActive; // Estado de la póliza (activa o cancelada)
    }

    mapping(address => Policy) public policies;

    constructor(address _registryAddress) {
        insurer = msg.sender;
        registry = MotorcycleRegistry(_registryAddress);
    }

    function getPolicy(address _insured) public view returns (Policy memory) {
    return policies[_insured];
}
 
 function cancelPolicy(address _insured) external {
    require(msg.sender == insurer, "Only the insurer can cancel the policy");
    require(policies[_insured].isActive, "Policy is already inactive");

    policies[_insured].isActive = false;
}

    // Función para pagar la prima del seguro
    function payPremium() external payable {
        require(registry.isEligibleForInsurance(msg.sender), "Motorcycle does not meet all requirements");
        uint256 estimatedPrice = registry.getMotorcyclePrice(msg.sender);
        uint256 annualPremium = (estimatedPrice * ANNUAL_PREMIUM_RATE) / 100;
        uint256 monthlyPremium = annualPremium / MONTHS_IN_YEAR;

        // Guardar el pago mensual
        policies[msg.sender].monthlyPremium = monthlyPremium;
        policies[msg.sender].totalPremiumPaid += msg.value;

        require(msg.value == monthlyPremium, "Payment must match the monthly premium");

        // Si es el primer pago, registrar la fecha de inicio
        if (policies[msg.sender].startDate == 0) {
            policies[msg.sender].startDate = block.timestamp;
            policies[msg.sender].isActive = true; // Activar la póliza al momento del primer pago
        }
    }

    function withdrawFunds() external {
        require(msg.sender == insurer, "Only the insurer can withdraw");
        payable(insurer).transfer(address(this).balance);
    }

    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
