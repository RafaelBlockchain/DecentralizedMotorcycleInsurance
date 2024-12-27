// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleInsuranceManager.sol";
import "./MotorcycleInsurancePlatform.sol";

contract MotorcycleInsuranceMarketplace {
    MotorcycleInsurancePlatform public platform;
    MotorcycleInsuranceManager public insuranceManager;

    // Evento para registrar la compra de pólizas
    event PolicyBought(address indexed buyer, address indexed insured, uint256 price);

    constructor(address _platformAddress, address _insuranceManagerAddress) {
        platform = MotorcycleInsurancePlatform(_platformAddress);
        insuranceManager = MotorcycleInsuranceManager(_insuranceManagerAddress);
    }

    // Función para comprar una póliza
    function buyPolicy(address _insured) external payable {
        require(msg.value > 0, "You must pay for the policy");

        // Interactuar con MotorcycleInsuranceManager para crear la póliza
        insuranceManager.payPremium{value: msg.value}();

        // Emitir el evento de compra
        emit PolicyBought(msg.sender, _insured, msg.value);
    }

    // Función para revisar el estado de las pólizas en el mercado
    function getPolicyDetails(address _insured) external view returns (uint256, bool) {
        return (insuranceManager.getPolicy(_insured).monthlyPremium, insuranceManager.getPolicy(_insured).isActive);
    }
}
