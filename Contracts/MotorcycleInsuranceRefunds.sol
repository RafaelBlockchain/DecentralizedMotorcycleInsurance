// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleInsuranceManager.sol";
import "./MotorcycleInsuranceMarketplace.sol";

contract MotorcycleInsuranceRefunds {
    MotorcycleInsuranceMarketplace public marketplace;
    MotorcycleInsuranceManager public insuranceManager;

    mapping(address => uint256) public paymentsMade;

    // Eventos
    event PolicyCanceled(address indexed insured, uint256 refundAmount);
    event AdditionalPaymentMade(address indexed insured, uint256 additionalAmount);

    // Constructor
    constructor(address _marketplaceAddress, address _insuranceManagerAddress) {
        marketplace = MotorcycleInsuranceMarketplace(_marketplaceAddress);
        insuranceManager = MotorcycleInsuranceManager(_insuranceManagerAddress);
    }

    // Función para cancelar la póliza y reembolsar al asegurado, solo si la póliza no fue activada
    function cancelPolicy(address _insured) external {
        // Consultar el estado de la póliza
        (, bool isActive) = marketplace.getPolicyDetails(_insured);

        // Verificar si la póliza no está activa
        require(!isActive, "Policy is already active, cannot cancel");

        // Reembolsar el pago completo solo si la póliza no fue activada
        uint256 refundAmount = paymentsMade[_insured];
        require(refundAmount > 0, "No payment found for the insured");

        // Anular la póliza en el insuranceManager
        insuranceManager.cancelPolicy(_insured);

        // Transferir el monto de reembolso
        payable(_insured).transfer(refundAmount);

        // Emitir evento de cancelación y reembolso
        emit PolicyCanceled(_insured, refundAmount);
    }

    // Función para hacer pagos adicionales si la póliza lo requiere
    function makeAdditionalPayment(address _insured) external payable {
        require(msg.value > 0, "Additional payment must be greater than 0");

        // Registrar el pago adicional
        paymentsMade[_insured] += msg.value;

        // Transferir el pago al contrato de MotorcycleInsuranceManager
        insuranceManager.payPremium{value: msg.value}();

        // Emitir evento
        emit AdditionalPaymentMade(_insured, msg.value);
    }

    // Función para obtener los pagos realizados por un asegurado
    function getPaymentsMade(address _insured) external view returns (uint256) {
        return paymentsMade[_insured];
    }
}
