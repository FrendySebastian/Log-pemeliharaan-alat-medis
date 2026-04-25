// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract MedicalEquipmentLog {
    
    // Entitas yang melakukan *deploy* contract (misalnya: Dinas Kesehatan / Rumah Sakit)
    address public admin;

    // Struktur data untuk Alat Medis
    struct Equipment {
        uint256 id;
        string name;            // Contoh: "X-Ray Mesin A", "Ventilator B"
        uint256 lastService;    // Waktu servis terakhir (dalam Unix Timestamp)
        uint256 nextService;    // Tenggat waktu servis berikutnya (dalam Unix Timestamp)
        bool isRegistered;
    }

    // Pemetaan ID alat medis ke detail datanya
    mapping(uint256 => Equipment) public equipments;

    // Event untuk transparansi dan kemudahan pelacakan riwayat di blockchain
    event EquipmentAdded(uint256 id, string name, uint256 nextService);
    event MaintenancePerformed(uint256 id, uint256 serviceDate, uint256 nextService);

    // Modifier: Hanya Admin/Pihak berwenang yang bisa mengubah data
    modifier onlyAdmin() {
        require(msg.sender == admin, "Hanya Admin yang dapat melakukan aksi ini");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    // Fungsi untuk mendaftarkan alat medis baru
    function addEquipment(uint256 _id, string memory _name, uint256 _daysToNextService) public onlyAdmin {
        require(!equipments[_id].isRegistered, "Alat medis dengan ID ini sudah terdaftar");
        
        uint256 nextServiceTime = block.timestamp + (_daysToNextService * 1 days);
        
        equipments[_id] = Equipment({
            id: _id,
            name: _name,
            lastService: block.timestamp,
            nextService: nextServiceTime,
            isRegistered: true
        });

        emit EquipmentAdded(_id, _name, nextServiceTime);
    }

    // Fungsi untuk mencatat bahwa servis telah dilakukan
    function updateMaintenance(uint256 _id, uint256 _daysToNextService) public onlyAdmin {
        require(equipments[_id].isRegistered, "Alat medis tidak ditemukan");

        equipments[_id].lastService = block.timestamp;
        equipments[_id].nextService = block.timestamp + (_daysToNextService * 1 days);

        emit MaintenancePerformed(_id, block.timestamp, equipments[_id].nextService);
    }

    // Fungsi otomatisasi untuk mengecek status alat: "Aman" atau "Perlu Perhatian"
    function checkStatus(uint256 _id) public view returns (string memory) {
        require(equipments[_id].isRegistered, "Alat medis tidak ditemukan");

        // Jika waktu saat ini sudah melewati jadwal servis berikutnya
        if (block.timestamp > equipments[_id].nextService) {
            return "Perlu Perhatian: Jadwal Servis Terlewat!";
        } else {
            return "Aman: Alat Layak Digunakan";
        }
    }
}