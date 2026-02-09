CREATE PROCEDURE [usp_Get_MarriageStatusTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.MarriageStatusTypeMaster
-- Parameters	: Exec [usp_Get_MarriageStatusTypeMaster] 1
-- =============================================
 -- Parameters for MarriageStatusTypeMaster table
 @MarriageStatusTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				MarriageStatusTypeID, 
  				MarriageStatusTypeText
  		FROM dbo.MarriageStatusTypeMaster WITH(NOLOCK)
  		WHERE MarriageStatusTypeID= @MarriageStatusTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

