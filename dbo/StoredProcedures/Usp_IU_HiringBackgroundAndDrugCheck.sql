CREATE PROCEDURE [Usp_IU_HiringBackgroundAndDrugCheck]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 14-11-2015
-- Description: Insert/update Usp_IU_HiringBackgroundAndDrugCheck
-- Parameters	:	Exec [Usp_IU_HiringBackgroundAndDrugCheck] @OfferAcceptedID=1159
-- =============================================
	@OfferAcceptedID INT =0	
	,@UserID int =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF (@OfferAcceptedID<>0 and @UserID<>0)
			BEGIN
				UPDATE HiringBackgroundAndDrugCheck SET SendMailByUser=@UserID,SendMailDate=GETDATE()							
					WHERE OfferAcceptedID=@OfferAcceptedID 
			END
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

