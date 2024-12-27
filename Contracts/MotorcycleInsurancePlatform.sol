// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MotorcycleRegistry.sol";
import "./MotorcycleInsuranceManager.sol";
import "./MotorcycleInsuranceClaims.sol";

contract MotorcycleInsurancePlatform {
    address public platformOwner;
    MotorcycleRegistry public registry;
    MotorcycleInsuranceManager public insuranceManager;
    MotorcycleInsuranceClaims public insuranceClaims;

    event MotorcycleRegistered(address indexed owner, uint256 estimatedPrice);
    event PolicyCreated(address indexed insured, uint256 monthlyPremium);
    event ClaimFiled(address indexed insured, uint256 claimAmount);
    event ClaimApproved(address indexed insured, uint256 claimAmount);

    constructor(
        address _registryAddress,
        address _insuranceManagerAddress,
        address _insuranceClaimsAddress
    ) {
        platformOwner = msg.sender;
        registry = MotorcycleRegistry(_registryAddress);
        insuranceManager = MotorcycleInsuranceManager(_insuranceManagerAddress);
        insuranceClaims = MotorcycleInsuranceClaims(_insuranceClaimsAddress);
    }

    // Función para registrar una motocicleta
    function registerMotorcycle(uint256 _estimatedPrice) external {
        registry.registerMotorcycle(msg.sender, _estimatedPrice);
        emit MotorcycleRegistered(msg.sender, _estimatedPrice);
    }

    // Función para crear una póliza de seguro
    function createInsurancePolicy() external payable {
        // Verifica que la motocicleta esté registrada y sea elegible
        require(registry.isEligibleForInsurance(msg.sender), "Motorcycle does not meet the requirements");

        uint256 estimatedPrice = registry.getMotorcyclePrice(msg.sender);
        uint256 annualPremium = (estimatedPrice * 9) / 100; // 9% anual
        uint256 monthlyPremium = annualPremium / 12;

        // Pagar la prima del seguro
        insuranceManager.payPremium{value: monthlyPremium}();

        emit PolicyCreated(msg.sender, monthlyPremium);
    }

    // Función para presentar una reclamación
    function fileClaim(
        string calldata _claimDescription,
        MotorcycleInsuranceClaims.ClaimType _claimType,
        string[] calldata _claimPhotos,
        string[] calldata _claimReports,
        string[] calldata _claimInvoices
    ) external {
        insuranceClaims.fileClaim(
            msg.sender,
            _claimDescription,
            _claimType,
            _claimPhotos,
            _claimReports,
            _claimInvoices
        );

        // Calcular el monto de la reclamación directamente
        uint256 claimAmount = calculateClaimAmount(msg.sender, _claimType);
        emit ClaimFiled(msg.sender, claimAmount);
    }

    // Función para calcular el monto de la reclamación basado en el tipo
    function calculateClaimAmount(address _insured, MotorcycleInsuranceClaims.ClaimType _claimType) internal view returns (uint256) {
        uint256 estimatedPrice = registry.getMotorcyclePrice(_insured);
        uint256 claimAmount;

        if (_claimType == MotorcycleInsuranceClaims.ClaimType.PartialDamage) {
            claimAmount = (estimatedPrice * 20) / 100; // Máximo 20% del valor de la póliza
        } else if (_claimType == MotorcycleInsuranceClaims.ClaimType.TotalDamage) {
            claimAmount = estimatedPrice; // Máximo 100% del valor de la póliza
        } else if (_claimType == MotorcycleInsuranceClaims.ClaimType.Vandalism) {
            claimAmount = (estimatedPrice * 20) / 100; // Máximo 20% del valor de la póliza
        } else if (_claimType == MotorcycleInsuranceClaims.ClaimType.Theft) {
            claimAmount = estimatedPrice; // En caso de robo, se paga el valor completo de la motocicleta
        }

        return claimAmount;
    }

    // Función para aprobar una reclamación
    function approveClaim(address _insured) external {
        insuranceClaims.approveClaim(_insured);
        uint256 claimAmount = calculateClaimAmount(_insured, MotorcycleInsuranceClaims.ClaimType.TotalDamage); // Aquí se asume que la reclamación es de tipo "TotalDamage"
        emit ClaimApproved(_insured, claimAmount);
    }

    // Función para obtener el balance del contrato
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }

    // Función para retirar fondos del contrato (solo para el propietario de la plataforma)
    function withdrawFunds() external {
        require(msg.sender == platformOwner, "Only the platform owner can withdraw");
        payable(platformOwner).transfer(address(this).balance);
    }
}
