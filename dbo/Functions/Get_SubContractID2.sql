CREATE FUNCTION  [dbo].[Get_SubContractID2]
(
    @CTid int
)
RETURNS int
AS
begin
declare   @ContractTypeText varchar(15) , @ReturnDI int
 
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

	Select @ReturnDI = CASE OfferLetterTypeText 
		When 'Confirmation Letter' then 4 When 'Purchase Order' then 5 end
	from OfferLetterType c
	Where c.OfferLetterTypeID = @CTid 
 
END
return @ReturnDI

END

GO

