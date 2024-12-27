// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

contract MotorcycleRegistry {
    struct Motorcycle {
        address owner;
        uint256 estimatedPrice;
        uint256 registrationDate;
        bool isRegistered;
        bool isActive;
    }

    mapping(address => Motorcycle) public motorcycles;

    // Función para registrar una motocicleta
    function registerMotorcycle(
        address _owner,
        uint256 _estimatedPrice
    ) external {
        motorcycles[_owner] = Motorcycle({
            owner: _owner,
            estimatedPrice: _estimatedPrice,
            registrationDate: block.timestamp,
            isRegistered: true,
            isActive: true
        });
    }

    // Verifica si la motocicleta está registrada y cumple con los requisitos para el seguro
    function isEligibleForInsurance(address _owner) external view returns (bool) {
        Motorcycle memory motorcycle = motorcycles[_owner];
        return motorcycle.isRegistered && motorcycle.isActive && (block.timestamp - motorcycle.registrationDate <= 9 * 365 days);
    }

    // Obtener el valor estimado de la motocicleta
    function getMotorcyclePrice(address _owner) external view returns (uint256) {
        return motorcycles[_owner].estimatedPrice;
    }

    // Obtener el propietario de la motocicleta
    function getMotorcycleOwner(address _owner) external view returns (address) {
        return motorcycles[_owner].owner;
    }
}
