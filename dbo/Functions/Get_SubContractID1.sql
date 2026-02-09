CREATE FUNCTION  [dbo].[Get_SubContractID1]
(
    @CTid int
)
RETURNS int
AS
begin
declare   @ContractTypeText varchar(15) , @ReturnDI int
--Set @CTid = 4

if @CTid = 5
BEgin 
	set @ReturnDI = 1
END
Else if @CTid = 3
BEgin 
	set @ReturnDI = 2
END
Else
Begin
	Select @ReturnDI = CASE ContractTypeText 
		When 'Employment-Agreement' then 1 When 'W2' then 1 When 'Corp-to-Corp' then 2 when 'W2-ExhibitA' then 3 end
	 from ContractTypeMaster c
	inner join ContractMaster cm on c.ContractTypeID = cm.ContractTypeID
	Where c.ContractTypeID = @CTid 

END	
 
return @ReturnDI

END

GO

