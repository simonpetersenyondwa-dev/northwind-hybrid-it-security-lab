New-VMSwitch -Name 'LabNat' -SwitchType Internal
New-NetIPAddress 192.168.50.1 -PrefixLength 24 -InterfaceAlias 'vEthernet (LabNAT)'
New-NetNat -Name 'LabNAT' -InternalIPInterfaceAddressPrefix 192.168.50.0/24

function New-LabVM($Name,$Iso,$MaxGB,$TPM) {
 $vhd = "C:\Lab\VMs\$Name.vhdx"
#Create virtual Machines
 New-VM -Name $Name -Generation 2 -MemoryStartupBytes 2GB  -NewVHDPath $vhd -NewVHDSizeBytes 60GB -SwitchName 'LabNAT' | Out-Null
#Configure processor and memory
 Set-VM -Name $Name -ProcessorCount 2 -DynamicMemory -MemoryMinimumBytes 1GB -MemoryMaximumBytes ($MaxGB * 1GB)

#Attach ISO
 Add-VMDvdDrive -VMName $Name -Path $Iso
#Configure boot device
 Set-VMFirmware -VMName $Name -FirstBootDevice (Get-VMDvdDrive -VMName $Name)
 
 #Enable TPM if required
 if($TPM) { 
   Set-VMKeyProtector -VMName $Name -NewLocalKeyProtector
   Enable-VMTPM -VMName $Name
}
#configure guest services 
   Enable-VMIntegrationService -VMName $Name -Name 'Guest service Interface'
}


$srv='C:\Lab\ISO\server.iso'
$w11='C:\Lab\ISO\win11.iso'

New-LabVM DCOI $srv 3 $false
New-LabVM SYNC01 $srv 4 $false
New-LabVM PC-HR01 $wII 4 $true
New-LabVM PC-FIN01 $wII 4 $true
New-LabVM LT-REMOTE01 $wll 4 $true
