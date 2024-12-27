// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleInsurancePlatform.sol";

contract MotorcycleInsurancePlatformAdmin {
    address public admin;
    MotorcycleInsurancePlatform public platform;

    // Para almacenar configuraciones modificables
    uint256 public premiumRate; // Ejemplo de una tasa de prima modificable

    event PremiumRateUpdated(uint256 newPremiumRate);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can execute this");
        _;
    }

    constructor(address _platformAddress) {
        admin = msg.sender;
        platform = MotorcycleInsurancePlatform(_platformAddress);
    }

    // Función para actualizar la tasa de prima
    function updatePremiumRate(uint256 _newRate) external onlyAdmin {
        premiumRate = _newRate;
        emit PremiumRateUpdated(_newRate);
    }

    // Función para retirar fondos del contrato de la plataforma (si es necesario)
    function withdrawPlatformFunds(address _to, uint256 _amount) external onlyAdmin {
        payable(_to).transfer(_amount);
    }

    // Función para obtener información general de la plataforma
    function getPlatformInfo() external view returns (address, uint256) {
        return (address(platform), premiumRate);
    }
}
