// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleInsuranceManager.sol";

contract MotorcycleInsuranceIncentives {
    MotorcycleInsuranceManager public insuranceManager;

    // Mapeo de asegurados que refieren nuevos clientes y sus recompensas
    mapping(address => uint256) public rewards;

    // Evento para registrar el incentivo otorgado
    event IncentiveRewarded(address indexed referrer, uint256 incentiveAmount);

    // Constructor
    constructor(address _insuranceManagerAddress) {
        insuranceManager = MotorcycleInsuranceManager(_insuranceManagerAddress);
    }

    // Función para calcular y otorgar el incentivo al asegurado que refirió a un nuevo asegurado
    function rewardReferral(address _newInsured) external {
        // Obtenemos los detalles de la póliza del nuevo asegurado
        MotorcycleInsuranceManager.Policy memory policy = insuranceManager.getPolicy(_newInsured);

        // Verificamos que la póliza esté activa
        require(policy.isActive, "The policy is not active");

        // Obtenemos el monto de la prima mensual de la póliza
        uint256 policyAmount = policy.monthlyPremium;

        // Verificamos que el monto de la póliza sea mayor que 0
        require(policyAmount > 0, "Invalid policy amount");

        // Calculamos el incentivo como el 11% de la prima mensual
        uint256 incentiveAmount = (policyAmount * 11) / 100;

        // Actualizamos el saldo de recompensas para el asegurado que refirió
        rewards[msg.sender] += incentiveAmount;

        // Emitimos el evento de recompensa
        emit IncentiveRewarded(msg.sender, incentiveAmount);
    }

    // Función para obtener el saldo de recompensas de un asegurado
    function getRewardBalance(address _referrer) external view returns (uint256) {
        return rewards[_referrer];
    }

    // Función para retirar las recompensas acumuladas
    function withdrawRewards() external {
        uint256 amount = rewards[msg.sender];
        require(amount > 0, "No rewards to withdraw");

        // Restamos el monto del saldo de recompensas
        rewards[msg.sender] = 0;

        // Transferimos el monto de recompensas al asegurado
        payable(msg.sender).transfer(amount);
    }
}
