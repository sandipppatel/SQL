-- =============================================
-- Author:		Haresh Kyada
-- Create date: 04-12-2015
-- Description: Insert/update [Usp_GetCorpToCorp_Vendor]
-- Parameters	:	Exec [[Usp_GetCorpToCorp_Vendor]]  
-- =============================================
CREATE PROCEDURE [Usp_GetCorpToCorp_Vendor]
	@OfferAcceptedID INT =0
	,@CorpToCorp INT =0
	,@PurchaseOrder INT =0
AS 
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @VendorID int =0
	
	select @VendorID=VendorID from OfferAcceptedContractTXN with(nolock)
		where OfferAcceptedID=@OfferAcceptedID
		and SubContractTypeID in(@CorpToCorp,@PurchaseOrder)

		if(@VendorID<>0)
			begin
				exec Usp_Get_VendorMaster @VendorID
			end
		
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

