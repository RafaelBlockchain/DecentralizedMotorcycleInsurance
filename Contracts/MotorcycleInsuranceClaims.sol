// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleRegistry.sol";
import "./MotorcycleInsuranceManager.sol";

contract MotorcycleInsuranceClaims {
    address public insurer;
    uint256 public claimDelay = 15 days; // 15 days delay for claims

    MotorcycleRegistry public registry;
    MotorcycleInsuranceManager public insuranceManager;

    enum ClaimType { PartialDamage, TotalDamage, Vandalism, Theft }

    struct Claim {
        string claimDescription;
        ClaimType claimType;
        bool claimActive;
        bool claimVerified;
        uint256 claimAmount;
        uint256 claimCount; // Número de reclamaciones aprobadas
        string[] claimPhotos; // Fotos de prueba
        string[] claimReports; // Reportes oficiales
        string[] claimInvoices; // Facturas relacionadas con el siniestro
    }

    mapping(address => Claim) public claims;

    constructor(address _registryAddress, address _insuranceManagerAddress) {
        insurer = msg.sender;
        registry = MotorcycleRegistry(_registryAddress);
        insuranceManager = MotorcycleInsuranceManager(_insuranceManagerAddress);
    }

    // Función para presentar un siniestro
    function fileClaim(
        address _insured,
        string calldata _claimDescription,
        ClaimType _claimType,
        string[] calldata _claimPhotos,
        string[] calldata _claimReports,
        string[] calldata _claimInvoices
    ) external {
        // Obtener la póliza del asegurado
        MotorcycleInsuranceManager.Policy memory policy = insuranceManager.getPolicy(_insured);
        
        // Verificar que exista una póliza activa
        require(policy.startDate > 0, "No active policy");
        require(block.timestamp >= policy.startDate + claimDelay, "Claim can only be filed after 15 days");

        // Verificar que el conductor sea el propietario registrado
        address registeredOwner = registry.getMotorcycleOwner(_insured);
        require(msg.sender == registeredOwner, "Only the owner can file a claim");

        require(policy.isActive, "Policy is canceled due to multiple claims");

        claims[_insured].claimDescription = _claimDescription;
        claims[_insured].claimType = _claimType;
        claims[_insured].claimActive = true;

        // Copiar los arrays manualmente en funciones separadas
        claims[_insured].claimPhotos = copyArray(_claimPhotos);
        claims[_insured].claimReports = copyArray(_claimReports);
        claims[_insured].claimInvoices = copyArray(_claimInvoices);

        // Calcular el monto del siniestro según el tipo
        uint256 claimAmount = calculateClaimAmount(_insured, _claimType);
        claims[_insured].claimAmount = claimAmount;
    }

    // Función para copiar un array de strings de calldata a storage
    function copyArray(string[] calldata _sourceArray) internal pure returns (string[] memory) {
        uint256 length = _sourceArray.length;
        string[] memory newArray = new string[](length);
        for (uint i = 0; i < length; i++) {
            newArray[i] = _sourceArray[i];
        }
        return newArray;
    }

    // Función para calcular el monto máximo del siniestro basado en el tipo
    function calculateClaimAmount(address _insured, ClaimType _claimType) internal view returns (uint256) {
        uint256 estimatedPrice = registry.getMotorcyclePrice(_insured);
        uint256 claimAmount;

        if (_claimType == ClaimType.PartialDamage) {
            claimAmount = (estimatedPrice * 20) / 100; // Máximo 20% del valor de la póliza
        } else if (_claimType == ClaimType.TotalDamage) {
            claimAmount = estimatedPrice; // Máximo 100% del valor de la póliza
        } else if (_claimType == ClaimType.Vandalism) {
            claimAmount = (estimatedPrice * 20) / 100; // Máximo 20% del valor de la póliza
        } else if (_claimType == ClaimType.Theft) {
            claimAmount = estimatedPrice; // En caso de robo, se paga el valor completo de la motocicleta
        }

        return claimAmount;
    }

    // Función para aprobar un siniestro
    function approveClaim(address _insured) external {
        require(msg.sender == insurer, "Only the insurer can approve claims");
        require(claims[_insured].claimActive, "No active claim");
        require(!claims[_insured].claimVerified, "Claim already verified");

        // Verificar pruebas oficiales
        bool claimVerified = verifyClaim(_insured);
        require(claimVerified, "Claim not verified");

        claims[_insured].claimVerified = true;

        // Pagar el monto de la cobertura al asegurado
        payable(_insured).transfer(claims[_insured].claimAmount);

        // Incrementar el contador de reclamaciones
        claims[_insured].claimCount++;

        // Si se alcanzan 3 reclamaciones, cancelar la póliza
        insuranceManager.cancelPolicy(_insured); // Llamada a la función para cancelar la póliza
    }

    // Función para verificar el siniestro
    function verifyClaim(address) internal pure returns (bool) {
        return true; // Placeholder
    }
}
